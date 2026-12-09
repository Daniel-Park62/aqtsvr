##############################
# 윈도우 포맷 /r 제거
# sed -i 's/\r$//' aqtWooriC_mca.sh 
# 수행명령 : ./aqtWooriC_mca.sh
# =================================================================
# 1. 환경 설정 (사용자 환경에 맞게 수정하세요)
# =================================================================
DB_USER="aqtusr" #aqtusr
DB_PASS="Dawinit1!"
DB_NAME="aqtdb"
DB_HOST="127.0.0.1"
DB_PORT="3306"

# 데이터 파일 및 테이블 정보
DATA_DIR="/TranLog_Test/20261122/out" # result 파일이 있는 디렉토리
FILE_NAME="result_mca" # 읽어올 파일명
FILE_PATH="${DATA_DIR}/${FILE_NAME}"
TABLE_NAME="tloaddata_mca" # 대상 테이블명

# 로그 파일 설정
LOG_FILE="${DATA_DIR}/load_data_$(date +%Y%m%d).log"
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
#mariadb --local-infile=1 -vvv "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1
mariadb --local-infile=1 -vvv -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1

LOAD DATA LOCAL INFILE '${FILE_PATH}'
replace
INTO TABLE ${TABLE_NAME} columns TERMINATED BY '*~@^*'
ESCAPED BY ''
LINES TERMINATED BY '~~\n' ( @slen
                            , @org_glbl_id
                            , @glbl_id
                            , @glbl_id_prg_srno
                            , @srcip
                            , @proto
                            , @intf_id
                            , @stime
                            , @rsp_sys_cd
                            , @rtime
                            , @tran_cd
                            , @uri
                            , @log_type
                            , @sdata
                            , @rdata)
  SET slen             = length(@sdata)
    , rlen             = length(@rdata)
    , org_glbl_id      = @org_glbl_id
    , glbl_id          = @glbl_id
    , seqno            = @glbl_id_prg_srno
    , srcip            = @srcip
    , proto            = @proto
    , intf_id          = @intf_id
    , stime            = case when @stime is null or REPLACE(@stime, ' ', '') = '' 
                                then SYSDATE(3) 
                              else STR_TO_DATE(REPLACE(@stime, ' ', ''), '%Y%m%d%H%i%S%f') 
                              end
    , rsp_sys_cd       = @rsp_sys_cd
    , rtime            = case when @stime > @rtime 
                                then case when @stime is null or REPLACE(@stime, ' ', '') = '' 
                                            then SYSDATE(3) 
                                          else STR_TO_DATE(REPLACE(@stime, ' ', ''), '%Y%m%d%H%i%S%f') 
                                          end 
                              else case when @rtime is null or REPLACE(@rtime, ' ', '') = '' 
                                          then case when @stime is null or REPLACE(@stime, ' ', '') = '' 
                                                      then SYSDATE(3) 
                                                    else STR_TO_DATE(REPLACE(@stime, ' ', ''), '%Y%m%d%H%i%S%f') 
                                                    end 
                                        else STR_TO_DATE(REPLACE(@rtime, ' ', ''), '%Y%m%d%H%i%S%f') 
                                        end 
                              end
    , tran_cd          = @tran_cd
    , uri              = @uri
    , log_type         = @log_type
    , sdata            = replace(replace(@sdata, '^~~^', '\r'), '^**^', '\n')
    , rdata            = replace(replace(@rdata, '^~~^', '\r'), '^**^', '\n')
    , tcode            = case when @log_type = 'S' and @rsp_sys_cd in ('SMP','SMA','CBS','CBM') then 'MSC00'
                              when @log_type = 'T' and @rsp_sys_cd in ('SMP','SMA','CBS','CBM') then 'MTC00'
                              when @log_type = 'S' and @rsp_sys_cd not in ('SMP','SMA','CBS','CBM') then 'MSN00'
                              when @log_type = 'T' and @rsp_sys_cd not in ('SMP','SMA','CBS','CBM') then 'MTN00'
                              else ''
                              end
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



