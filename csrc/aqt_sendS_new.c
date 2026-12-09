/*
AQT MQ SEND : key값만 전달하는 역활 
*/

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <signal.h>
#include <libgen.h>
#include <error.h>
#include <errno.h>
#include <mysql.h>
#include <stdarg.h>
#include <ctype.h>
#include <endian.h>
#include <stdint.h>
#include <time.h>
#include <arpa/inet.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <sys/ipc.h>
#include <sys/msg.h>
#include <netinet/tcp.h>

#include "aqt2.h"

static struct sigaction act;

static int _iDB = 1;
static int _tmgb = 1;
static int _mtype = 2;
static int msgid = -1;

static unsigned int _jobid = 0;
static unsigned int _iTotCnt = 0;

static unsigned int _procnum = 3;

#define BUFFER_SIZE 16
static  unsigned int PORT = 5982 ;

static char _conn_label[VNAME_SZ];

static void Usage(void);
static void Closed(void);
static void _Signal_Handler(int sig);
static int _Init(int, char **);
static msgqnum_t get_qnum();
static int server_fd , new_socket = 0;

void Usage(void)
{
  printf(
      "\n Usage : " __FILE__ " [-t 대상서버] [-m 1 | 2] [-p proc수] [-d] [PORTNO : 기본값 5982] \n"
      "\t -t : 환경파일에 정의한 섹션\n"
      "\t -m : 1 or 2  \n"
      "\t -d : DB 기록안함\n" );
}

void _Signal_Handler(int sig)
{
  if (sig == SIGCHLD)
  {
    int state;
    waitpid(-1, &state, WNOHANG);
    return;
  }

  LOGINFO("SIGNAL(%d) [%s] Read:(%d) ", sig, _conn_label, _iTotCnt);
  Closed();
  exit(1);
}

static void fork_proc(int c)
{

  char cexec[50],ctmp[50], *carr[7] = {NULL};
  int ix = 3;
  sprintf(ctmp, "-q%d", msgkey) ;
  carr[1] = strdup(ctmp);
  sprintf(ctmp,"-t%s", _conn_label);
  carr[2] = strdup(ctmp);
  if (!_iDB) {
    sprintf(ctmp,"-d");
    carr[ix++] = strdup(ctmp) ;
  }

  if (_jobid) {
    sprintf(ctmp,"-j%d",_jobid);
    carr[ix++] = strdup(ctmp) ;
  }

  if (_tmgb == 2)
  {
    strcpy(cexec, "./aqt_sendM2");
  }
  else
  {
    strcpy(cexec, "./aqt_sendM");
  }
  carr[0] = strdup(cexec) ;
  LOGINFO("%s %s %s %s ", cexec, carr[0],carr[1],carr[2]);

  for (int i = 0; i < c; i++)
  {
    if (fork() == 0)
    {
      execv(cexec, carr);
    }
  }
  for (int i = 0;i<7;i++) if(carr[i]) free(carr[i]) ;

}

static int _Init(int argc, char *argv[])
{
  int opt;

  strcpy(_conn_label, TP_LABEL) ;
  while ((opt = getopt(argc, argv, "dt:p:m:j:")) != -1)
  {
    switch (opt)
    {
    case 't':
      strcpy(_conn_label, optarg);
      break;
    case 'm':
      _tmgb = atoi(optarg);
      if (_tmgb == 0) {
        LOGERROR("-m 1 또는 2") ;
        return(1) ;
      }
      break;
    case 'p':
      _procnum = atoi(optarg);
      break;
    case 'j':
      if (!is_number(optarg)) {
        LOGERROR("-j 숫자만 가능함");
        return(1);
      }
      _jobid = atoi(optarg);
      break;
    case 'd':
      _iDB = 0;
      break;
    case '?':
      LOGERROR("%c Invalid option.", optopt);
    default:
      Usage();
      return (-1);
    }
  }
  if (optind < argc) {
    int p = atoi(argv[optind]);
    if (p) PORT = p ;
  }
  msgkey = getpid() ;

  act.sa_handler = _Signal_Handler;
  sigemptyset(&act.sa_mask);
  act.sa_flags = 0;

  sigaction(SIGINT, &act, 0);
  sigaction(SIGBUS, &act, 0);
  sigaction(SIGQUIT, &act, 0);
  sigaction(SIGTERM, &act, 0);
  sigaction(SIGCHLD, &act, 0);

  LOGINFO("*******<<  START READ TEST >>*************");
  LOGINFO("**  TEST LABEL [%s]", _conn_label);
  LOGINFO("******************************************");

  return (0);
}

int main(int argc, char *argv[])
{
  MSGREC msg;

  if (_Init(argc, argv) != 0)
  {
    Usage();
    return (-1);
  }

  if ((msgid = msgget(msgkey, IPC_CREAT | 0666)) == -1)
  {
    LOGERROR("msgget failed");
    return (-1);
  }

  fork_proc(_procnum);
  LOGINFO("** Start process**") ;
  
    struct sockaddr_in address;
    int opt = 1;
    socklen_t addrlen = sizeof(address);
    char buffer[BUFFER_SIZE+1] ;

    // 1. 소켓 생성
    if ((server_fd = socket(AF_INET, SOCK_STREAM, 0)) == 0) {
        perror("socket failed");
        raise(SIGINT);
    }

    // 2. 포트 재사용 설정
    if (setsockopt(server_fd, SOL_SOCKET, SO_REUSEADDR | SO_REUSEPORT, &opt, sizeof(opt))) {
        perror("setsockopt");
        raise(SIGINT);
    }

    address.sin_family = AF_INET;
    address.sin_addr.s_addr = INADDR_ANY;
    address.sin_port = htons(PORT);

    // 3. 바인딩 및 리스닝
    if (bind(server_fd, (struct sockaddr *)&address, sizeof(address)) < 0) {
        perror("bind failed");
        raise(SIGINT);
    }
    if (listen(server_fd, 3) < 0) {
        perror("listen");
        raise(SIGINT);
    }

    LOGINFO("Waiting for connection on port %d...", PORT);

    if ((new_socket = accept(server_fd, (struct sockaddr *)&address, &addrlen)) < 0) {
        perror("accept");
        close(server_fd);
        raise(SIGINT);
    }
    LOGINFO("Client connected.");
    
    setsockopt(new_socket, IPPROTO_TCP, TCP_NODELAY, (void *)&opt, sizeof(opt)) ;

    memset(buffer,0,sizeof(buffer)) ;
    snprintf(buffer,10,"%-5u", BUFFER_SIZE);
    send(new_socket,buffer,strlen(buffer),0);
    while(1) {
      int bytes_read = 0;
      memset(buffer,0,sizeof(buffer)) ;

      while ((BUFFER_SIZE - bytes_read ) > 0) {
        int rlen = recv(new_socket, buffer + bytes_read , BUFFER_SIZE - bytes_read, 0) ;
        if (rlen == 0) goto TEND ;
        if (rlen < 0) break ;
        bytes_read += rlen ;
      }
      unsigned long pkey = atol(buffer);
      msg.msg_type = _mtype;
      msg.data.pkey = pkey;
      if ((_iTotCnt / 1000) * 1000 == _iTotCnt ) LOGINFO("[%s] %ld 건 전송중",_conn_label, _iTotCnt);
      if (msgsnd(msgid, &msg, sizeof(msg.data), 0) == -1)
      {
        LOGERROR("msgsnd failed");
        break;
      }
      _iTotCnt++ ;
    }

    TEND:
    close(server_fd);
    
    LOGINFO("[%s] LOOP END : %ld 건 전송",_conn_label, _iTotCnt);
    
    Closed();
    close(new_socket);
  exit(0);
}

static msgqnum_t get_qnum() {
  struct msqid_ds msgstat ;
  if (-1 == msgctl(msgid,IPC_STAT, &msgstat)) return 0 ;
  return msgstat.msg_qnum ;
}

static void Closed()
{
  if (msgid >= 0)
  {
    msgqnum_t qnum ;
    do
    {
      qnum = get_qnum();
      if (qnum == 0 )  break;
      usleep(500);
    } while (1);
    msgctl(msgid, IPC_RMID, 0);
  }
  if (new_socket) send(new_socket,"Ended",5,0);
  LOGINFO("*** END PROG ***");

}
