#sed -i 's/\r$//' logMergeVserverFinal.sh 윈도우 포맷 /r 제거
# =================================================================
# 1. 환경 설정 (사용자 환경에 맞게 수정하세요)
# =================================================================
DB_USER="aqtusr" #aqtusr
DB_PASS="Dawinit1!"
DB_NAME="aqtvdb"
DB_HOST="127.0.0.1"
DB_PORT="3306"

# 데이터 파일 및 테이블 정보
DATA_DIR="/TranLog_Test/20261122/out/" # CSV 파일이 있는 디렉토리
FILE_NAME="target_data_vsvr.csv" # 읽어올 파일명
FILE_PATH="${DATA_DIR}/${FILE_NAME}"
TABLE_NAME="tvsvrdata_t" # 대상 테이블명

# 로그 파일 설정
LOG_FILE="${DATA_DIR}/load_data_$(date +%Y%m%d).log"
# LOG_FILE="${DATA_DIR}/load_data_vsvr$(date +%Y%m%d).log"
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

# =================================================================
# 3. MariaDB LOAD DATA 실행
# =================================================================
# --local-infile 옵션은 클라이언트 환경에 따라 필요할 수 있습니다.
mysql --local-infile=1 -vvv -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1

# 테이블 TRUNCATE
TRUNCATE TABLE tvsvrdata_t;

LOAD DATA LOCAL INFILE '${FILE_PATH}'
INTO TABLE ${TABLE_NAME}
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '!~@~#\n'
(tlm_chs_no, glbl_id, intf_id, log_type, sdata, rdata)
SET id = NULL; -- DB auto_increment 사용

update tvsvrdata_t
set sdata = replace(sdata ,char(10),'')
   ,rdata = replace(rdata ,char(10),'');

INSERT INTO aqtdb.tloaddata_ofep (
  tcode
, org_glbl_id
, glbl_id
, intf_id
, sdata
, rdata
, stime
, rtime
, proto
, method
, uri
, log_type
, tran_cd
, slen
, rlen)
SELECT (case when rsp_sys_cd = 'CBS' or rsp_sys_cd = 'SMP' or rsp_sys_cd = 'SMA' or rsp_sys_cd = 'CBM' 
               then concat('Q', log_type, 'C', if(proto = 1, '1','0'), '0')
             else  concat('Q', log_type, 'N',  '00')
             end)as tcode
, org_glbl_id
, glbl_id
, intf_id
, CONVERT(CAST(sdata AS CHAR CHARACTER SET utf8mb4) USING euckr)
, CONVERT(CAST(rdata AS CHAR CHARACTER SET utf8mb4) USING euckr)
, stime
, rtime
, proto
, method
, uri
, log_type
, tran_cd
, slen
, rlen 
FROM(
SELECT DISTINCT
    a.glbl_id as org_glbl_id,
    a.glbl_id,
    a.intf_id,
    a.sdata,
    a.rdata,
    CURDATE() as stime,
    CURDATE() as rtime,
    0 proto,
    '' method,
    a.intf_id as uri,
    a.log_type,
    a.intf_id as tran_cd,
    c.rsp_sys_cd,
     length(a.sdata) as slen,
     length(a.rdata) as rlen
    FROM aqtvdb.tvsvrdata_t a
    JOIN aqtdb.tinterfaceinfo c  ON a.intf_id = c.intf_id
    where c.business_code = 'EFHB'
    -- and a.cdate > CURDATE()
) AS tmp;

INSERT INTO aqtdb.tloaddata_ofep (
  tcode
, org_glbl_id
, glbl_id
, intf_id
, sdata
, rdata
, stime
, rtime
, proto
, method
, uri
, log_type
, tran_cd
, slen
, rlen)
SELECT (case when rsp_sys_cd = 'CBS' or rsp_sys_cd = 'SMP' or rsp_sys_cd = 'SMA' or rsp_sys_cd = 'CBM' 
               then concat('S', log_type, 'C', if(proto = 1, '1','0'), '0')
             else  concat('S', log_type, 'N',  '00')
             end)as tcode
, org_glbl_id
, glbl_id
, intf_id
, CONVERT(CAST(sdata AS CHAR CHARACTER SET utf8mb4) USING euckr)
, CONVERT(CAST(rdata AS CHAR CHARACTER SET utf8mb4) USING euckr)
, stime
, rtime
, proto
, method
, uri
, log_type
, tran_cd
, slen
, rlen 
FROM(
SELECT DISTINCT
    a.glbl_id as org_glbl_id,
    a.glbl_id,
    a.intf_id,
    a.sdata,
    a.rdata,
    CURDATE() as stime,
    CURDATE() as rtime,
    0 proto,
    '' method,
    a.intf_id as uri,
    a.log_type,
    a.intf_id as tran_cd,
    c.rsp_sys_cd,
     length(a.sdata) as slen,
     length(a.rdata) as rlen
    FROM aqtvdb.tvsvrdata_t a
    JOIN aqtdb.tinterfaceinfo c  ON a.intf_id = c.intf_id
    where (c.business_code = 'OPBK' or c.business_code = 'WCER' or c.business_code = 'PACK')
    -- and a.cdate > CURDATE()
) AS tmp;

INSERT INTO aqtdb.tloaddata_ofep (
  tcode
, org_glbl_id
, glbl_id
, intf_id
, sdata
, rdata
, stime
, rtime
, proto
, method
, uri
, log_type
, tran_cd
, slen
, rlen)
SELECT (case when rsp_sys_cd = 'CBS' or rsp_sys_cd = 'SMP' or rsp_sys_cd = 'SMA' or rsp_sys_cd = 'CBM' 
                then concat('R', log_type, 'C', if(proto = 1, '1','0'), '0')
             else  concat('R', log_type, 'N', '00')
             end)as tcode
, org_glbl_id
, glbl_id
, intf_id
, sdata 
, rdata
, stime
, rtime
, proto
, method
, uri
, log_type
, tran_cd
, slen
, rlen 
FROM(
SELECT DISTINCT
    a.glbl_id as org_glbl_id,
    a.glbl_id,
    a.intf_id,
    a.sdata,
    a.rdata,
    CURDATE() as stime,
    CURDATE() as rtime,
    JSON_VALID(sdata) proto,
    '' method,
    a.intf_id as uri,
    a.log_type,
    a.intf_id as tran_cd,
    c.rsp_sys_cd,
     length(a.sdata) as slen,
     length(a.rdata) as rlen
    FROM aqtvdb.tvsvrdata_t a
    JOIN aqtdb.tinterfaceinfo c  ON a.intf_id = c.intf_id
    where (c.business_code != 'OPBK' and c.business_code != 'WCER' and c.business_code != 'PACK' and c.business_code != 'EFHB')
    -- and a.cdate > CURDATE()
) AS tmp;

EOF

# =================================================================
# 4. 실행 결과 확인 및 마무리
# =================================================================
if [ $? -eq 0 ]; then
# ROW_COUNT 결과에서 실제 삽입된 행 수 추출
LOADED_ROWS=$(grep -oP 'loaded_rows\s*\K\d+' "$LOG_FILE" | tail -1)
if [ -n "$LOADED_ROWS" ]; then
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 실제 DB 등록 건수: ${LOADED_ROWS} 건" >> "$LOG_FILE"
else
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 실제 DB 등록 건수: 확인 실패" >> "$LOG_FILE"
fi
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 데이터 적재 완료 성공!" >> "$LOG_FILE"
# 성공 후 필요하다면 백업 디렉토리로 파일 이동
# mv "$FILE_PATH" "${DATA_DIR}/backup/"
else
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 에러: 데이터 적재 중 오류 발생. 로그를 확인하세요." >> "$LOG_FILE"
exit 1
fi

exit 0


