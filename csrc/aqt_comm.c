/*
AQT common
*/

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <stdarg.h>
#include <time.h>
#include <ctype.h>
#include "aqt2.h"

int LOGprint(FILE *fp_log, char ltype, const char *func, int line_no, const char *fmt, ...)
{
  va_list ap;
  int sz = 0;
  struct timespec tv;
  struct tm tm1;
  char date_info[256];
  char src_info[256];
  char prt_info[1024];

  clock_gettime(CLOCK_REALTIME, &tv);
  localtime_r(&tv.tv_sec, &tm1);

  va_start(ap, fmt);

  snprintf(date_info, sizeof(date_info) - 1, "[%c] %04d%02d%02d:%02d%02d%02d%06ld",
           ltype, 1900 + tm1.tm_year, tm1.tm_mon + 1, tm1.tm_mday,
           tm1.tm_hour, tm1.tm_min, tm1.tm_sec, tv.tv_nsec / 1000);

  snprintf(src_info, sizeof(src_info) - 1, "%s (%d)", func, line_no);
  vsprintf(prt_info, fmt, ap);
  sz += fprintf(fp_log, "%s:%-25.25s: %s\n", date_info, src_info, prt_info);
  va_end(ap);
  fflush(fp_log);

  return sz;
}

struct timespec *getStrdate(char *str, const int len)
{
  static struct timespec tv;
  struct tm tm1; 
  char cTmp[21] = {
      0,
  };
  clock_gettime(CLOCK_REALTIME, &tv);
  localtime_r(&tv.tv_sec, &tm1);
  snprintf(cTmp, 21, "%04d%02d%02d%02d%02d%02d%06ld",
           1900 + tm1.tm_year, tm1.tm_mon + 1, tm1.tm_mday,
           tm1.tm_hour, tm1.tm_min, tm1.tm_sec, tv.tv_nsec / 1000);
  memcpy(str, cTmp, len > 21 ? 21 : len);
  return (&tv);
}

int is_number(const char *str) {
    // NULL 또는 빈 문자열 체크
    if (str == NULL || strlen(str) == 0) {
        return 0;
    }

    int has_digit = 0; // 숫자 등장 여부
    int has_dot = 0;   // 소수점 등장 여부
    int i = 0;
    int len = strlen(str);

    // 1. 부호 처리 (+ 또는 -)
    if (str[0] == '+' || str[0] == '-') {
        i = 1;
    }

    // 부호만 있는 경우 처리 (예: "+", "-")
    if (i >= len) {
        return 0;
    }

    // 2. 문자열 순회하며 검증
    for (; i < len; i++) {
        if (str[i] == '.') {
            // 소수점이 두 번 이상出现하면 false
            if (has_dot) {
                return 0;
            }
            has_dot = 1;
        } else if (isdigit((unsigned char)str[i])) {
            has_digit = 1;
        } else {
            // 숫자, 소수점, 부호가 아닌 다른 문자가 있으면 false
            return 0;
        }
    }

    // 최소한 하나의 숫자가 포함되어야 함 (예: "." 만 있는 경우 방지)
    return has_digit;
}

__attribute__((constructor))
void getaqtenv() {
  char *value = getenv("AQTDBIP") ;
	if (value != NULL) strcpy(DBHOST,value) ;
	value = getenv("AQTDBPORT") ;
	if (value != NULL) DBPORT = atoi(value) ;
	value = getenv("AQTDBNAME") ;
	if (value != NULL) strcpy(DBNAME,value) ;
	value = getenv("AQTDBUSER") ;
	if (value != NULL) strcpy(DBUSER,value) ;
	value = getenv("AQTDBPASS") ;
	if (value != NULL) strcpy(DBPASS,value) ;
  
	value = getenv("AQTDBSOCK") ;
	if (value != NULL) strcpy(DBSOCKET,value) ;

    value = getenv("TP_LABEL") ;
	if (value != NULL) strcpy(TP_LABEL,value) ;
    value = getenv("DTP_GB") ;
	if (value != NULL) strcpy(DTP_GB,value) ;
  
	LOGINFO("get aqtenv !![%s][%d][%s], TP_LABEL[%s]\n",DBHOST,DBPORT,DBSOCKET, TP_LABEL) ;
}
