/*
AQT recv mq & tpcall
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
static int _jobid = 0;

static short _iDB = 1;
static MYSQL *conn = NULL;

static unsigned int _iTotCnt = 0;
static unsigned int _iFailCnt = 0;
static unsigned int _iUpdCnt = 0;

static TPSTART_T *_tpinfo = NULL;
static char *tux_sndbuf = NULL;
static char *tux_rcvbuf = NULL;

#define MAXCTX 4
typedef struct
{
  char name[50];
  int ctx;
} _ctx_t;

static _ctx_t ctxs[MAXCTX] = {0};
static int icLen = 0;
static int ci = 0;
static char sv_label[50] = "";

static char oltp_name[L_TR_CODE + 1];
static char _conn_label[100];
static unsigned long pkey, cmpid;
static int _mtype = 2;

static void Closed(void);
static void _Signal_Handler(int sig);
static int connectDB();
static void closeDB();
static int _Init(int, char **);
static int update_db(char *, long rlen, char *stime, char *rtime, double gap);
static int update_db_fail( char *stime, char *rtime, char *, double gap);

static int init_context();
static int find_context(char *);
static int reconn_tmax(char *, int );

void _Signal_Handler(int sig)
{
  sigfillset(&act.sa_mask);
  LOGINFO("SIGNAL(%d) [%s] read[%d] OK[%d] Fail[%d]", sig, _conn_label, _iTotCnt, _iUpdCnt, _iFailCnt);
  Closed();
  exit(1);
}

int _Init(int argc, char *argv[])
{
  int opt;

  strcpy(_conn_label, TP_LABEL);

  while ((opt = getopt(argc, argv, "dj:t:q:")) != -1)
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
      LOGINFO("\tUsage : [-d] [-t 접속명] -q 메세지키 ");
    }
  }

  act.sa_handler = _Signal_Handler;
  sigemptyset(&act.sa_mask);
  act.sa_flags = 0;
  sigaction(SIGINT, &act, 0);
  sigaction(SIGBUS, &act, 0);
  sigaction(SIGQUIT, &act, 0);
  sigaction(SIGTERM, &act, 0);

  LOGINFO("** Ready TPCALL msgkey[%d] target[%s]", msgkey,_conn_label);

  return (0);
}

int connectDB()
{
  conn = mysql_init(NULL);
  if (conn == NULL)
  {
    LOGERROR("mysql init error");
    return (-1);
  }
  my_bool reconnect = 1; /* enable reconnect */
  mysql_optionsv(conn, MYSQL_OPT_RECONNECT, (void *)&reconnect);

  if ((mysql_real_connect(conn, DBHOST, DBUSER, DBPASS, DBNAME, DBPORT, DBSOCKET, 0)) == NULL)
  {
    LOGERROR("DB connect error : %s", mysql_error(conn));
    return (-1);
  }

  mysql_autocommit(conn, 0);

  return (0);
}

void closeDB()
{
  if (conn)
    mysql_close(conn);
  conn = NULL;
}

int main(int argc, char *argv[])
{
  char errinfo[121];
  char c_sttime[21];
  char c_ettime[21];
  int tret;
  long rlen;

  struct timespec stv, etv;

  if (_Init(argc, argv))
    exit(1);

  if (connectDB())
    exit(1);

  if ((icLen = init_context()) <= 0)
  {
    Closed();
    exit(1);
  }

  MSGREC msg;
  // LOGINFO("%ld<-mkey", msgkey) ;
  if ((msgid = msgget(msgkey, IPC_CREAT | 0666)) == -1)
  {
    LOGINFO("msgget failed");
    Closed();
    exit(1);
  }

  char query[2048] = {
      0,
  };
  MYSQL_RES *result;
  MYSQL_ROW row;

  while (1)
  {
    if (msgrcv(msgid, &msg, sizeof(msg.data), _mtype, 0) == -1)
    {
      LOGINFO("msgrcv failed");
      break;
    }
    mysql_ping(conn);
    _iTotCnt++;

    snprintf(query, sizeof(query), "SELECT pkey, tpsvc, slen, sdata, thost, cmpid "
                                   " FROM ttcppacket t LEFT JOIN vtcase m ON (t.tcode = m.tcode)  "
                                   " WHERE pkey = %ld ",
             msg.data.pkey);

    if (mysql_real_query(conn, query, strlen(query)))
    {
      LOGERROR("mysql error : %s", mysql_error(conn));
    }

    result = mysql_store_result(conn);

    if (result == NULL)
    {
      LOGERROR("mysql error : %s", mysql_error(conn));
    }
    if (mysql_num_rows(result) <= 0)
      continue;

    row = mysql_fetch_row(result);

    mysql_free_result(result);

    //    LOGINFO("%d : (%ld)(%d)", getpid(), msg.data.pkey) ;
    //	continue ;

    double dgap = 1.1;
    long slen = 0;
    pkey = msg.data.pkey;
    memset(c_sttime, 0, sizeof(c_sttime));
    memset(c_ettime, 0, sizeof(c_ettime));
    slen = atoi(row[2]);
    cmpid = atol(row[5]);

    memset(oltp_name, 0, sizeof(oltp_name));
    strncpy(oltp_name, row[1], sizeof(oltp_name)-1);

    rlen = 0;

    stv = *getStrdate(c_sttime, 20);
    /*
        if (( tret = tpsetctxt(ctx1,0)) < 0) {
          LOGERROR("tpsetctxt Error : (%d)-[%s]", tperrno, tpstrerror(tperrno));
          break ;
        }

      chg_buff((TR_REC *)tux_sndbuf, (TR_REC *)row[3], slen) ;
     */

    strcpy(tux_sndbuf, row[3]);
    memcpy(tux_sndbuf+205,c_sttime,17 );
    slen = strlen((char *)tux_sndbuf);
    if (strcmp(sv_label, row[4])){
      strcpy(sv_label, row[4]);
      // LOGINFO("[%s]접속",sv_label);
      ci = find_context(sv_label);
      if (ci == -1 ) {
        // if ( reconn_tmax(sv_label,icLen) == 0 ) {
        //    ci = icLen++ ;
        // } else {
          LOGERROR("TMAX 접속불가[%s],id[%ld],svcnm[%s]", sv_label,pkey,oltp_name);
          continue ;
        // }
      }
    }
    // strcpy(sv_label, row[4]);

    rlen = 0;
    memset(tux_rcvbuf, 0, 1500);
    tux_sndbuf[138] = DTP_GB[0];
    do {
      if (*(tux_sndbuf + 203) == 'X')
        tret = tpacall(oltp_name, (char *)tux_sndbuf, slen, TPNOREPLY);
      else
        tret = tpcall(oltp_name, (char *)tux_sndbuf, slen, (char **)&tux_rcvbuf, (long *)&rlen, TPNOFLAGS);
      if (tret < 0) {
        if (tperrno == TPESVCERR || tperrno == TPETIME || tperrno == TPECLOSE) {
          if (reconn_tmax(sv_label,ci) == 0) continue ;
        }
      }
    } while(0);
    // LOGINFO("main (%ld)[%-.80s]", rlen, tux_rcvbuf);
    etv = *getStrdate(c_ettime, 20);
    dgap = (double)(etv.tv_nsec - stv.tv_nsec) / 1e9 + (etv.tv_sec - stv.tv_sec);
    if (tret < 0)
    {
      memset(errinfo, 0, sizeof(errinfo));
      snprintf(errinfo, sizeof(errinfo) - 1, "(%d)%s", tperrno, tpstrerror(tperrno));
      if (rlen < 9)
      {
        LOGERROR("tpcall fail %d (id:%ld)(slen:%ld) %s %s", _iTotCnt, pkey, slen, oltp_name, errinfo);
      }

      if (_iDB)
        update_db_fail( c_sttime, c_ettime, errinfo, dgap);
    }
    else
    {
      if (_iDB)
        update_db((char *)tux_rcvbuf, rlen, c_sttime, c_ettime, dgap);
    }

  } // while loop end

  LOGINFO("LOOP END");

  Closed();
  exit(0);
}

static int find_context(char *label)
{
  for (int i = 0; i < icLen; i++)
  {
    if (!strcmp(label, ctxs[i].name))
    {
      tpsetctxt(ctxs[i].ctx, TPNOFLAGS);
      return(i);
    }
  }
  return(-1);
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

  if ((tux_rcvbuf = (char *)tpalloc("CARRAY", NULL, MAXLN2M)) == NULL)
  {
    LOGERROR("rcvbuf alloc failed[%s]", tpstrerror(tperrno));
    Closed();
    return (-1);
  }

  _tpinfo = (TPSTART_T *)tpalloc("TPSTART", NULL, 0);
  if (_tpinfo == NULL)
  {
    LOGERROR("TP ALLOC error : %s", tpstrerror(tperrno));
    return (-1);
  }

  _tpinfo->flags = TPMULTICONTEXTS;

  char *token = strtok(labels, ",");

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
    else
    {
      i++;
      strcpy(ctxs[i].name, token);
      strcpy(sv_label, token);
      ci = i;
      ctxs[i].ctx = id;
    }
    token = strtok(NULL, ",");
  }

  if (i < 0)
    LOGERROR("접속할 대상이 없습니다. (TP_LABEL 확인, 서버상태확인)");

  return (i + 1);
}
static int reconn_tmax(char *rlabel, int i)
{
  int id;
  tpend();
  if (tmaxreadenv(TP_ENV_FILE, rlabel) < 0) {
    LOGERROR("reconn readenv Error : (%s:%s) (%d)-(%s)", TP_ENV_FILE, rlabel, tperrno, tpstrerror(tperrno));
    return 1;
  }
  for (int l=0; l<2; l++) {
    if (tpstart(_tpinfo) < 0)
      LOGERROR("reconn tpstart Error : (%s) (%d)-(%s)", rlabel, tperrno, tpstrerror(tperrno));
    else if (tpgetctxt(&id, TPNOFLAGS) < 0)
      LOGERROR("reconn tpgetctxt Error : (%s) (%d)-(%s)", rlabel, tperrno, tpstrerror(tperrno));
    else {
      ctxs[i].ctx = id;
      return 0;
    }
    sleep(1);
  }
  return 1;
}

void Closed()
{
  // if ( msgid > 0 ) msgctl(msgid, IPC_RMID,NULL) ;
  if (_tpinfo)
    tpfree((char *)_tpinfo);
  if (tux_rcvbuf)
    tpfree((char *)tux_rcvbuf);
  if (tux_sndbuf)
    tpfree((char *)tux_sndbuf);
  for (int i = 0; i < icLen; i++)
  {
    tpsetctxt(ctxs[i].ctx, TPNOFLAGS);
    tpend();
  }

  closeDB();
}

static int update_db(char *rcvdata, long rlen, char *stime, char *rtime, double gap)
{
  unsigned int bsz = MAXLN2M * 1.2;
  char cbuf[bsz] ;
  char cquery[bsz];
  long ilen;

  memset(cquery, 0, sizeof(cquery));
  memset(cbuf, 0, sizeof(cbuf));

  if (rlen > 8)
  {
    ilen = (rlen > MAXLN2M ? MAXLN2M : rlen);
    mysql_real_escape_string(conn, cbuf, rcvdata, ilen);
  } else if (rlen == 0 ) {
    rlen = sprintf(cbuf," @@");
  } else {
    memcpy(cbuf,rcvdata,rlen);
    LOGINFO("(%ld)[%s]",rlen,cbuf);
  }

  ilen = snprintf(cquery, bsz,
                  "UPDATE ttcppacket SET rdata = '%s' "
                  ", stime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
                  ", rtime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
                  ", elapsed=%.6f, rlen=%ld"
                  ", rcode=1, errinfo=null "
                  " WHERE pkey=%ld LIMIT 1",
                  cbuf, stime, rtime, gap, rlen, pkey);

  if (gap > 20.0)
    mysql_ping(conn);

  if (strncmp(sv_label,"ASIS",4))
    if (mysql_real_query(conn, cquery, ilen))
    {
      LOGERROR("UPDATE error (id:%ld) %s", pkey, mysql_error(conn));
    }

  _iUpdCnt++;

  ilen = snprintf(cquery, bsz,
    "INSERT INTO tresult "
    "(pkey, jobid, tlabel,cmpid, stime, rtime, elapsed,  rcode,  rdata, errinfo, rlen) "
    "values (%ld,%d,'%s',%ld,STR_TO_DATE('%s','%%Y%%m%%d%%H%%i%%S%%f'),STR_TO_DATE('%s','%%Y%%m%%d%%H%%i%%S%%f')"
    ", %.6f,1,'%s','',%ld)  on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)"
    ",rcode=1,rdata=values(rdata),errinfo=values(errinfo),rlen=values(rlen),cmpid=values(cmpid),sflag='1'",
    pkey,_jobid,sv_label,cmpid,stime,rtime,gap,cbuf,rlen) ;
  if (mysql_real_query(conn, cquery, ilen))
  {
    LOGERROR("tresult insert (id:%ld)[%s] %s", pkey, sv_label, mysql_error(conn));
  }

  mysql_commit(conn);
  return (0);
}

static int update_db_fail(char *stime, char *rtime, char *errinfo, double gap)
{
  char cquery[5000];
  long ilen ;
  
  memset(cquery, 0, sizeof(cquery));

  _iFailCnt++;

  ilen = snprintf(cquery, 5000,
                  "UPDATE ttcppacket SET "
                  "  stime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
                  ", rtime = STR_TO_DATE('%s', '%%Y%%m%%d%%H%%i%%S%%f')"
                  ", elapsed=%.6f "
                  ", errinfo='%s', rcode= 999 "
                  " WHERE pkey=%ld LIMIT 1",
                  stime, rtime, gap,  errinfo, pkey);
  if (strncmp(sv_label,"ASIS",4))
    if (mysql_real_query(conn, cquery, ilen))
    {
      LOGERROR("DB error (id:%ld) %s", pkey, mysql_error(conn));
      return (1);
    }
  ilen = snprintf(cquery, 5000,
    "INSERT INTO tresult "
    "(pkey, jobid,tlabel,cmpid, stime, rtime, elapsed,  rcode,  errinfo) "
    "values (%ld,%d,'%s',%ld,STR_TO_DATE('%s','%%Y%%m%%d%%H%%i%%S%%f'),STR_TO_DATE('%s','%%Y%%m%%d%%H%%i%%S%%f')"
    ", %.6f,999,'%s')  on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)"
    ",rcode=999,errinfo=values(errinfo),cmpid=values(cmpid),sflag='2'",
    pkey,_jobid,sv_label,cmpid,stime,rtime,gap,errinfo ) ;

  mysql_real_query(conn, cquery, ilen) ;

  mysql_commit(conn);
  return (0);
}
