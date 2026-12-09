# 윈도우 포맷 /r 제거
# sed -i 's/\r$//' logMergeVserverFinal.sh 
# =================================================================
# 1. 환경 설정 (사용자 환경에 맞게 수정하세요)
# =================================================================
DB_USER="aqtusr" #aqtusr
DB_PASS="Dawinit1!"
DB_NAME="aqtvdb"
DB_HOST="127.0.0.1"
DB_PORT="3306"

# 데이터 파일 및 테이블 정보
DATA_DIR="/TranLog_Test/20261122/out" # result 파일이 있는 디렉토리
FILE_NAME="test_tfep" # 결과 파일명
FILE_PATH="${DATA_DIR}/${FILE_NAME}"
TABLE_NAME="jmdata_tf" # 대상 테이블명

# 로그 파일 설정
LOG_FILE="${DATA_DIR}/test_$(date +%Y%m%d).log"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 데이터 적재 시작: ${FILE_NAME}" >> "$LOG_FILE"

# 파일 라인 수(예상 등록 건수) 확인
TOTAL_LINES=$(wc -l < "$FILE_PATH")
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 파일 총 라인 수(예상 등록 건수): ${TOTAL_LINES}" >> "$LOG_FILE"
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
# /user/aqtadm/mariadb11/bin/mariadb --local-infile=1 -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1
mariadb --local-infile=1 -vvv -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1

LOAD DATA LOCAL INFILE '${FILE_PATH}'
replace
INTO TABLE ${TABLE_NAME} columns TERMINATED BY '*~@^*'
ESCAPED BY ''
LINES TERMINATED BY '~~\n' (  @fname
                            , @com_1
                            , @com_2
                            , @com_3
                            , @com_4
                            , @com_5
                            , @com_6
                            , @com_7
                            , @com_8
                            , @com_9
                            , @ALL_TLM_LEN
                            , @ORG_GLBL_ID
                            , @GLBL_ID
                            , @GLBL_ID_PRG_SRNO
                            , @CLNT_IPAD
                            , @TMS_SYS_CD
                            , @INTF_ID
                            , @TLM_REQ_DTM
                            , @RSP_SYS_CD
                            , @TLM_RSP_DTM
                            , @TRN_CD
                            , @SRVC_ID
                            , @raw_payload)
  SET   fname             = @fname
      , com_1             = @com_1
      , com_2             = @com_2
      , com_3             = @com_3
      , com_4             = @com_4
      , com_5             = @com_5
      , com_6             = @com_6
      , com_7             = @com_7
      , com_8             = @com_8
      , com_9             = @com_9
      , ALL_TLM_LEN       = @ALL_TLM_LEN
      , ORG_GLBL_ID       = @ORG_GLBL_ID
      , GLBL_ID           = @GLBL_ID
      , GLBL_ID_PRG_SRNO  = @GLBL_ID_PRG_SRNO
      , CLNT_IPAD         = @CLNT_IPAD
      , TMS_SYS_CD        = @TMS_SYS_CD
      , INTF_ID           = @INTF_ID
      , TLM_REQ_DTM       = @TLM_REQ_DTM
      , RSP_SYS_CD        = @RSP_SYS_CD
      , TLM_RSP_DTM       = @TLM_RSP_DTM
      , TRN_CD            = @TRN_CD
      , SRVC_ID           = @SRVC_ID
      , raw_payload       = replace(replace(@raw_payload, '^~~^', '\r'), '^**^', '\n')
;

EOF
# =================================================================
# 4. 실행 결과 확인 및 마무리
# =================================================================
if [ $? -eq 0 ]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] 데이터 적재 완료 성공!" >> "$LOG_FILE"
  exit 0
else
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] 에러: 데이터 적재 중 오류 발생. 로그를 확인하세요." >> "$LOG_FILE"
  exit 1
fi

