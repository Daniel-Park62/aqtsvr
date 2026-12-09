/*
AQT recv mq
multi context
*/

#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <signal.h>
#include <libgen.h>
#ifdef __TMAX__
#include <usrinc/atmi.h>
#include <usrinc/tmaxapi.h>
#else
#include <atmi.h>
#endif
#include <error.h>
#include <errno.h>
#include <mysql.h>
#include <stdarg.h>
#include <ctype.h>
#include <endian.h>
#include <stdint.h>
#include <arpa/inet.h>

#include <sys/types.h>
#include <sys/ipc.h>
#include <sys/msg.h>

#include "aqt2.h"

static struct sigaction act;

static int msgid = -1;

static int _iDB = 1;
static int _jobid = 0;

#define MAXCTX 2
typedef struct
{
	char name[50];
	int ctx;
	MYSQL *conn;
	pthread_t p_th ;
	char *tux_rcvbuf ;
} _ctx_t;

static _ctx_t ctxs[MAXCTX] = {0};
static int icLen = 0;

static unsigned int _iTotCnt = 0;
static unsigned int _iFailCnt = 0;
static unsigned int _iErrCnt = 0;
static unsigned int _iUpdCnt = 0;

static char *tux_sndbuf = NULL;

static char _conn_label[VNAME_SZ];
static char svcname[20];
static unsigned long pkey = 0, cmpid = 0;

static int _mtype = 2;

static void Closed(void);
static void _Signal_Handler(int sig);
static int connectDB(void);
static void closeDB(void);
static int _Init(int, char *[]);
static int update_db(int, long, char *, char *, double);
static int update_db_fail(int,  char *, char *, char *, double);

static int init_context(void);
static void *svc_call(void *);

void _Signal_Handler(int sig)
{
	sigfillset(&act.sa_mask);
	LOGINFO("SIGNAL(%d) -> [%s] Read:(%d) Ok:(%d) Fail:(%d)", sig, _conn_label, _iTotCnt, _iUpdCnt, _iFailCnt);
	Closed();
	exit(1);
}

int _Init(int argc, char *argv[])
{
	int opt;
	memset(_conn_label, 0, sizeof(_conn_label));

	while ((opt = getopt(argc, argv, "hdj:t:q:")) != -1)
	{
		switch (opt)
		{
		case 't':
			strcpy(_conn_label, optarg);
			break;
		case 'd':
			_iDB = 0;
			break;
		case 'j':
			if (!is_number(optarg)) {
				LOGERROR("-j 숫자만 가능함");
				return(1);
			}
			_jobid = atoi(optarg);
			break;
		case 'q':
			msgkey = atol(optarg);
			break;
		case '?':
			LOGINFO("%c invalid option !", optopt);
			return (1);
		default:
			return (-1);
		}
	}

	act.sa_handler = _Signal_Handler;
	sigemptyset(&act.sa_mask);
	act.sa_flags = 0;
	sigaction(SIGINT, &act, 0);
	sigaction(SIGBUS, &act, 0);
	sigaction(SIGQUIT, &act, 0);
	sigaction(SIGTERM, &act, 0);

	LOGINFO("******<< START TPCALL [%s][%d] >>********", _conn_label, msgkey);

	return (0);
}

int connectDB()
{
	if (icLen == 0)
		return (1);
	for (int i = 0; i < icLen; i++)
	{
		ctxs[i].conn = mysql_init(NULL);

		if (ctxs[i].conn == NULL)
		{
			LOGERROR("mysql init error");
			return (-1);
		}

		if ((mysql_real_connect(ctxs[i].conn, DBHOST, DBUSER, DBPASS, DBNAME, DBPORT, DBSOCKET, 0)) == NULL)
		{
			LOGERROR("DB connect error : %s", mysql_error(ctxs[i].conn));
			return (-1);
		}

		mysql_autocommit(ctxs[i].conn, 0);
	}

	return (0);
}

void closeDB()
{
	for (int i = 0; i < icLen; i++)
	{
		if (ctxs[i].conn) mysql_close(ctxs[i].conn);
		ctxs[i].conn = NULL;
	}
}


int main(int argc, char *argv[])
{
	
	MYSQL_RES *result;
	MYSQL_ROW row;
	char query[2048] = {
		0,
	};

	if (_Init(argc, argv) != 0)
	{
		return (-1);
	}

	if ((icLen = init_context()) <= 0)
	{
		Closed();
		exit(1);
	}

	if (connectDB()) {
		closeDB();
		exit(1);
	}

	MSGREC msg;

	if ((msgid = msgget(msgkey, IPC_CREAT | 0666)) == -1)
	{
		LOGERROR("msgget failed[%s]", strerror(errno));
		Closed();
		return (-1);
	}

#if 0	
	pthread_attr_t attr;
	int s = pthread_attr_init(&attr);
	if (s != 0)
		LOGERROR("pthread_attr_init");

	if (pthread_attr_setstacksize(&attr, 1024 * 1024 * 8))
		LOGERROR("pthread_attr_setstacksize");
#endif

	while (1)
	{
		if (msgrcv(msgid, &msg, sizeof(msg.data), _mtype, 0) == -1)
		{
			LOGERROR("msgget failed[%s]", strerror(errno));
			break;
		}

		_iTotCnt++;
		mysql_ping(ctxs[0].conn) ;
    	snprintf(query,sizeof(query), "SELECT pkey, tpsvc, sdata ,cmpid"
                   " FROM ttcppacket "
                   " WHERE pkey = %ld ",
            msg.data.pkey);

		if (mysql_real_query(ctxs[0].conn, query, strlen(query)))
		{
			LOGERROR("query error : %s", mysql_error(ctxs[0].conn));
			continue;
		}

		result = mysql_store_result(ctxs[0].conn);

		if (mysql_num_rows(result) <= 0)
			continue;

		row = mysql_fetch_row(result);

		mysql_free_result(result);

		pkey = msg.data.pkey;
		memset(svcname, 0, sizeof(svcname));
		snprintf(svcname, sizeof(svcname), "%s", row[1]);

		strcpy(tux_sndbuf, row[2]);
		cmpid = atol(row[3]);

		for (int i=0; i<icLen; i++) {

			if (pthread_create(&ctxs[i].p_th, NULL, svc_call, &i))
			{
				LOGERROR("thread(%d) create error : %s", i, strerror(errno));
				continue;
			}
			
		}
		for (int i=0; i<icLen; i++) pthread_join(ctxs[i].p_th, NULL);

	} // while loop end

	// pthread_attr_destroy(&attr);
	LOGINFO("LOOP END");
	Closed();
	exit(0);
}

static void *svc_call(void *arg)
{
	long slen, rlen = 0 ;
	int tret;
	int ix = *((int*)arg) ;
	struct timespec stv, etv;
  	char c_sttime[21];
  	char c_ettime[21];
	char errinfo[150];
	double dgap = 1.1;
	memset(ctxs[ix].tux_rcvbuf,0,1500) ;
	tpsetctxt(ctxs[ix].ctx, TPNOFLAGS);
	slen = strlen(tux_sndbuf);
	stv = *getStrdate(c_sttime, 20);
	memcpy(tux_sndbuf+205,c_sttime,17 );
    if (*(tux_sndbuf+203) == 'X')
      tret = tpacall(svcname, (char *)tux_sndbuf, slen,  TPNOREPLY);
    else
      tret = tpcall(svcname, (char *)tux_sndbuf, slen, (char **)&ctxs[ix].tux_rcvbuf, (long *)&rlen, TPNOFLAGS);

    etv = *getStrdate(c_ettime, 20);
    dgap = (double)(etv.tv_nsec - stv.tv_nsec) / 1e9 + (etv.tv_sec - stv.tv_sec);
    if (tret < 0)
    {
      memset(errinfo, 0, sizeof(errinfo));
      snprintf(errinfo, sizeof(errinfo) - 1, "(%d)%s", tperrno, tpstrerror(tperrno));
      if (rlen < 9)
      {
        LOGERROR("tpcall fail %d (id:%ld)(slen:%ld) %s %s", _iTotCnt, pkey, slen, svcname, errinfo);
      }

      if (_iDB)
        update_db_fail(ix,  c_sttime, c_ettime, errinfo, dgap);
    }
    else
    {
      if (_iDB)
        update_db(ix, rlen, c_sttime, c_ettime, dgap);
    }
	return NULL;
}

static int init_context()
{
	int i = -1, id;
	char labels[100];
	strcpy(labels, _conn_label);
	LOGINFO("* 접속대상 :[%s]", labels);

	if ((tux_sndbuf = (char *)tpalloc("CARRAY", NULL, MAXLN2M)) == NULL)
	{
		LOGERROR("sendbuf alloc failed[%s]", tpstrerror(tperrno));
		Closed();
		return (-1);
	}

	TPSTART_T *_tpinfo = (TPSTART_T *)tpalloc("TPSTART", NULL, 0);
	if (_tpinfo == NULL)
	{
		LOGERROR("TP ALLOC error : %s", tpstrerror(tperrno));
		return (-1);
	}

	_tpinfo->flags = TPMULTICONTEXTS;

	char *token = strtok(labels, ",");
	char *rcvbuf ;
	while (token != NULL)
	{

		if (tmaxreadenv(TP_ENV_FILE, token) < 0)
		{
			LOGERROR("readenv Error : (%s:%s) (%d)-(%s)", TP_ENV_FILE, token, tperrno, tpstrerror(tperrno));
		}
		else if (tpstart(_tpinfo) < 0)
		{
			LOGERROR("tpstart Error : (%s) (%d)-(%s)", token, tperrno, tpstrerror(tperrno));
		}
		else if (tpgetctxt(&id, TPNOFLAGS) < 0)
		{
			LOGERROR("tpgetctxt Error : (%s) (%d)-(%s)", token, tperrno, tpstrerror(tperrno));
		}
		else if ((rcvbuf = (char *)tpalloc("CARRAY", NULL, MAXLN2M)) == NULL)
		{
			LOGERROR("[%s] rcvbuf alloc failed[%s]",token, tpstrerror(tperrno));
		}
		else
		{
			i++;
			strcpy(ctxs[i].name, token);
			ctxs[i].ctx = id;
			ctxs[i].tux_rcvbuf = rcvbuf ;
			ctxs[i].conn = NULL ;
		}
		token = strtok(NULL, ",");
	}
	tpfree((char*)_tpinfo);

	if (i < 0)
		LOGERROR("접속할 대상이 없습니다. (TP_LABEL 설정필요)");

	return (i + 1);
}

void Closed()
{
	for (int i=0; i<icLen; i++) {
		tpfree(ctxs[i].tux_rcvbuf) ;
		if (tpsetctxt(ctxs[i].ctx, TPNOFLAGS) >= 0) tpend();
		if (ctxs[i].conn) mysql_close(ctxs[i].conn);
		ctxs[i].conn = NULL ;
	}
	if (tux_sndbuf)
		tpfree(tux_sndbuf);
}

static int update_db(int ix, long rlen, char *stime, char *rtime, double gap)
{
	unsigned int bsz = MAXLN2M * 1.2 ;
	char cbuf[bsz];
	char cquery[bsz];
	long ilen;

	mysql_ping(ctxs[ix].conn) ;

	memset(cquery, 0, sizeof(cquery));
	memset(cbuf, 0, sizeof(cbuf));

	if (rlen > 0)
	{
		ilen = (rlen > MAXLN2M ? MAXLN2M : rlen);
		mysql_real_escape_string(ctxs[ix].conn, cbuf, ctxs[ix].tux_rcvbuf, ilen);
	} else {
		rlen = sprintf(cbuf," @@");
	}
	ilen = snprintf(cquery, bsz,
		"INSERT INTO tresult "
		"(pkey,jobid, tlabel, cmpid,stime, rtime, elapsed,  rcode,  rdata, errinfo, rlen) "
		"values (%ld,'%d','%s',%ld, STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f'),STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
		", %.6f,1,'%s', '',%ld) on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)"
		",rcode=1,rdata=values(rdata),errinfo='',rlen=values(rlen),cmpid=values(cmpid),sflag='1'",
		pkey,_jobid,ctxs[ix].name,cmpid,stime,rtime,gap,cbuf, rlen) ;
/* 
	ilen = snprintf(cquery, bsz,
					"UPDATE ttcppacket SET rdata = '%s' "
					", stime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
					", rtime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
					", elapsed=%.6f, rlen=%ld"
					", rcode=1, errinfo=null "
					" WHERE pkey=%ld LIMIT 1",
					cbuf, stime, rtime, gap, rlen, pkey);
 */
	if (mysql_real_query(ctxs[ix].conn, cquery, ilen))
	{
		_iErrCnt++;
		LOGERROR("UPDATE error (id:%ld)%s", pkey, mysql_error(ctxs[ix].conn));
	}
	else
	{
		_iUpdCnt++;
	}
	mysql_commit(ctxs[ix].conn);

	return (0);
}

static int update_db_fail(int ix,  char *stime, char *rtime, char *errinfo, double gap)
{
	char cquery[5000];
	long ilen ;
	mysql_ping(ctxs[ix].conn) ;

	memset(cquery, 0, sizeof(cquery));

	_iFailCnt++;


	ilen = snprintf(cquery, 5000,
		"INSERT INTO tresult "
		"(pkey, jobid, tlabel, cmpid, stime, rtime, elapsed,  rcode,  rdata, errinfo, rlen) "
		"values (%ld,%d,'%s',%ld,STR_TO_DATE('%s','%%Y%%m%%d%%H%%i%%S%%f'),STR_TO_DATE('%s','%%Y%%m%%d%%H%%i%%S%%f')"
		", %.6f,999,'','%s',0)  on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)"
		",rcode=999,rdata='',errinfo=values(errinfo),rlen=0,cmpid=values(cmpid),sflag='2'",
		pkey,_jobid,ctxs[ix].name,cmpid,stime,rtime,gap,errinfo) ;
		
	if (mysql_real_query(ctxs[ix].conn, cquery, ilen))
	{
		_iErrCnt++;
		LOGERROR("UPDATE error (id:%ld) %s", pkey,mysql_error(ctxs[ix].conn));
	}
	else
	{
		_iUpdCnt++;
	}
/*
 	ilen = snprintf(cquery, 5000,
					"UPDATE ttcppacket SET rdata = '%s' "
					", stime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
					", rtime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
					", elapsed=%.6f, rlen=%ld"
					", rcode=999, errinfo='%s' "
					" WHERE pkey=%ld LIMIT 1",
					cbuf, stime, rtime, gap, rlen, errinfo, pkey);
*/

	mysql_commit(ctxs[ix].conn);

	return (0);
}
