# =================================================================
# 1. 환경 설정 (사용자 환경에 맞게 수정하세요)
# =================================================================
# sh /TranLog_Test/20260928/out/jsj_test/exec/logOFEP.sh 3 
DB_USER="aqtusr" #aqtusr
DB_PASS="Dawinit1!"
DB_NAME="aqtdb"
DB_HOST="127.0.0.1"
DB_PORT="3306"

# 데이터 파일 및 테이블 정보
DATA_DIR="/TranLog_Test/20261122/out" # CSV 파일이 있는 디렉토리
FILE_NAME="target_data_OFEP3.csv" # 읽어올 파일명
FILE_PATH="${DATA_DIR}/${FILE_NAME}"
TABLE_NAME="tloaddata_ofep" # 대상 테이블명

# 로그 파일 설정
LOG_FILE="${DATA_DIR}/load_data_$(date +%Y%m%d).log"
# 임시 파일 설정 (MySQL 결과 메시지 파싱용)
RESULT_TMP="${DATA_DIR}/mysql_res_$$.tmp"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 데이터 적재 시작: ${FILE_NAME}" >> "$LOG_FILE"

# CSV 파일 라인 수(예상 등록 건수) 확인
TOTAL_LINES=$(wc -l < "$FILE_PATH")
echo "[$(date '+%Y-%m-%d %H:%M:%S')] CSV 파일 총 라인 수(예상 등록 건수): ${TOTAL_LINES}" >> "$LOG_FILE"

# =================================================================
# 2. 데이터 파일 존재 여부 체크
# =================================================================
if [ ! -f "$FILE_PATH" ]; then
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 에러: 파일이 존재하지 않습니다. (${FILE_PATH})" >> "$LOG_FILE"
exit 1
fi

chasu="${1:-0}";
# =================================================================
# 3. MariaDB LOAD DATA 실행
# =================================================================
# --local-infile 옵션은 클라이언트 환경에 따라 필요할 수 있습니다.
# mariadb --local-infile=1 -vvv  "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1
mariadb --local-infile=1 -vvv -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1
LOAD DATA LOCAL INFILE '${FILE_PATH}'
INTO TABLE ${TABLE_NAME}
FIELDS TERMINATED BY '*~@^*'
ENCLOSED BY '"'
ESCAPED BY ''
LINES TERMINATED BY '!~@~#\n'
(@tcode, @o_stime, @stime, @rtime, @elapsed, @svctime, @srcip, @srcport, @dstip, @dstport, @proto, @method, @uri, @seqno, @ackno, @rcode, @sflag, @rhead, @errinfo, @params, @headers, @slen, @rlen, @sdata, @rdata, @cdate, @org_glbl_id, @glbl_id, @intf_id, @rsp_sys_cd, @log_type, @tran_cd)
SET tcode =   (case when @rsp_sys_cd = 'CBS' or @rsp_sys_cd = 'SMP' or @rsp_sys_cd = 'SMA' or @rsp_sys_cd = 'CBM' then concat(if(@proto = 1 ,'P','O'), @log_type, 'C', 0, $chasu)
              else  concat(if(@proto = 1 ,'P','O'), @log_type, 'N', 0, $chasu)
              end),
    o_stime = @o_stime, 
    stime =   case when @stime = '' or @stime is null then STR_TO_DATE(@rtime,'%Y%m%d%H%i%S%f') else STR_TO_DATE(@stime,'%Y%m%d%H%i%S%f') end, 
    rtime =   case when @rtime = '' or @rtime is null then STR_TO_DATE(@stime,'%Y%m%d%H%i%S%f') else  IF(@stime > @rtime, STR_TO_DATE(@stime,'%Y%m%d%H%i%S%f'), STR_TO_DATE(@rtime,'%Y%m%d%H%i%S%f'))  end, 
    srcip =   @srcip, 
    srcport =   @srcport, 
    dstip =   @dstip, 
    dstport =   @dstport, 
    proto =   (case when @rsp_sys_cd = 'CBS' or @rsp_sys_cd = 'SMP' or @rsp_sys_cd = 'SMA' or @rsp_sys_cd = 'CBM' then 3 else @proto end),
    method =   @method, 
    uri =   (case when @rsp_sys_cd = 'CBS' or @rsp_sys_cd = 'SMP' or @rsp_sys_cd = 'SMA' or @rsp_sys_cd = 'CBM' or @proto = '0' then @tran_cd else @uri end),
    seqno =   @seqno, 
    ackno =   @ackno, 
    rcode =   @rcode, 
    sflag =   @sflag, 
    rhead =   @rhead, 
    errinfo =   @errinfo, 
    params =   @params, 
    headers =   @headers, 
    slen =   length(@sdata), 
    rlen =   length(@rdata), 
    sdata =   @sdata, 
    rdata =   @rdata, 
    org_glbl_id =   case when @org_glbl_id is null or @org_glbl_id = '' then @glbl_id else @org_glbl_id end, 
    glbl_id =       case when @glbl_id is null or @glbl_id = '' then @org_glbl_id else @glbl_id end , 
    intf_id =   @intf_id, 
    rsp_sys_cd =   @rsp_sys_cd, 
    log_type =   @log_type, 
    tran_cd =  @tran_cd
;

-- 2. 시간 및 경과시간 기본값 설정
-- stime, rtime이 NULL인 경우 현재 시각으로 설정
update aqtdb.tloaddata_ofep 
   set stime = sysdate(),
       rtime = sysdate()
 where  1=1
   and (stime   is null or  rtime is null )
   and cdate > CURDATE();

-- elapsed가 1일(86400초) 이상인 경우 장기 미응답으로 간주하여 rtime과 elapsed 고정
update aqtdb.tloaddata_ofep 
set rtime = DATE_ADD(stime, INTERVAL 9999 SECOND) 
   ,elapsed = 9999
   where 1=1
 and TRUNCATE(elapsed/60/60/24, 0) > 0
 and cdate > CURDATE()
 ;

-- 3. URI 기본값 설정 (HTTP 프로토콜인 경우)
update aqtdb.tloaddata_ofep 
set uri = '/'
where 1=1
and proto = 1 
and trim(uri) = ''
and cdate > CURDATE();

-- 4. JSON 헤더 데이터 추출 (EUC-KR 인코딩 변환 후)
-- org_glbl_id, glbl_id, tran_cd 추출 (값이 비어있는 경우만)
update aqtdb.tloaddata_ofep
 set org_glbl_id = JSON_VALUE(REPLACE(CONVERT(sdata USING euckr), CHAR(10), ''), '$.STD_Message.SH_HEDR.ORG_GLBL_ID') ,
     glbl_id = JSON_VALUE(REPLACE(CONVERT(sdata USING euckr), CHAR(10), ''), '$.STD_Message.SH_HEDR.GLBL_ID') ,
     tran_cd = JSON_VALUE(REPLACE(CONVERT(sdata USING euckr), CHAR(10), ''), '$.STD_Message.TH_HEDR.TRN_CD')
     where  (org_glbl_id = '' or glbl_id ='') 
and 1=1
and cdate > CURDATE();

-- 5. 요청/응답 구분코드 (REQ_RSP_DSCD) 표준화
-- 5-1. 비HTTP 프로토콜 (바이너리 오프셋 수정)
-- 요청응답구분코드	REQ_RSP_DSCD offset: 204
UPDATE aqtdb.tloaddata_ofep
SET sdata = if(length(sdata)> 205 , CONCAT(SUBSTR(sdata, 1, 204), 'S', SUBSTR(sdata, 206)) , sdata),
    rdata = if(length(rdata)> 205 , CONCAT(SUBSTR(rdata, 1, 204), 'S', SUBSTR(rdata, 206)) , rdata)
WHERE 1=1
  AND TRIM(rdata) <> '@@'
  AND (SUBSTR(sdata, 205, 1) <> 'S' OR SUBSTR(rdata, 205, 1) <> 'R')
  AND proto != 1
  and cdate > CURDATE();

-- 5-2. HTTP 프로토콜 (JSON 필드 수정)
UPDATE aqtdb.tloaddata_ofep
set sdata = JSON_SET(sdata, '$.STD_Message.SH_HEDR.REQ_RSP_DSCD','S'),
    rdata = JSON_SET(rdata, '$.STD_Message.SH_HEDR.REQ_RSP_DSCD','R')
WHERE 1=1
  and (JSON_VALUE(sdata,'$.STD_Message.SH_HEDR.REQ_RSP_DSCD') != 'S' or JSON_VALUE(rdata,'$.STD_Message.SH_HEDR.REQ_RSP_DSCD') != 'R')
  AND proto = 1
  and cdate > CURDATE();

-- 6. 환경정보구분코드 (ENV_INF_DSCD) 표준화
-- 6-1. 비HTTP 프로토콜 (바이너리 오프셋 수정)
-- 환경정보구분코드	ENV_INF_DSCD offset: 138
update aqtdb.tloaddata_ofep
set sdata = if(length(sdata) > 138,  concat(substr(sdata, 1, 138), 'T', substr(sdata, 140)), sdata)
where 1=1
  AND TRIM(rdata) <> '@@'
  and substr(sdata, 139, 1) != 'T'
  AND proto != 1
  and cdate > CURDATE();

-- 6-2. HTTP 프로토콜 (JSON 필드 수정)
UPDATE aqtdb.tloaddata_ofep
set sdata = JSON_SET(sdata, '$.STD_Message.SH_HEDR.ENV_INF_DSCD','T')
WHERE 1=1
   and JSON_VALUE(sdata,'$.STD_Message.SH_HEDR.ENV_INF_DSCD') != 'T'
  AND proto = 1
  and cdate > CURDATE();

-- 9. URI 미설정 비HTTP 프로토콜 intf_id로 매핑
update aqtdb.tloaddata_ofep
set uri = intf_id  
where proto != 1
 and 1=1
 and cdate > CURDATE();

-- 10. TCODE 수정 (3차: 최종 재분류 - business_code 및 proto 기준 전체 재구성)
-- TCODE 가 F,N,O,P 인것들 재분류,proto 가 http면 tcode 4번째 자리 1
 update tloaddata_ofep a
  left join tinterfaceinfo b on a.intf_id = b.intf_id
  set tcode = concat(case when b.business_code = 'EFHB' then 'Q' -- 전자금융공동망
  							when b.business_code = 'OPBK' or b.business_code = 'WCER' or b.business_code = 'PACK' then 'S' -- OPBK(오픈뱅킹), WCER(WON인증), PACK(신용꾸러미)
  							else 'R' end 
                ,substr(tcode,2,1),IF(b.rsp_sys_cd IN ('SMP', 'SMA', 'CBS', 'CBM'), 'C', IF(SUBSTR(a.intf_id, 1, 3) = 'EXT', 'C', 'N')),if(proto = 1, '1','0'),substr(tcode,5))
  where 1=1  
  and cdate > CURDATE();

-- 8. TCODE 수정 (2차: stime 기준 5번째 자리 변경 - 차수 설정)
 
update aqtdb.tloaddata_ofep
 set tcode = concat(substr(tcode,1,4),if(stime < '2026-07-01 00:00:00','1','2'))
 WHERE 1=1
 and substr(tcode,5,1) = '0'
 and cdate > CURDATE();

/*
-- tloaddata 등록
 insert into aqtdb.tloaddata(
   tcode
 , stime, rtime
 , srcip, srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , stime, rtime
  -- , elapsed
  , srcip, srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  -- , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from aqtdb.tloaddata_ofep
  where cdate > CURDATE()
;
*/
SHOW WARNINGS;

EOF

