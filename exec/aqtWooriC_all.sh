#!/bin/bash
# 윈도우 포맷 /r 제거
# sed -i 's/\r$//' aqtWooriC_all.sh 
# 수행명령 : ./aqtWooriC_all.sh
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
FILE_NAME="tloaddata_all" # 읽어올 파일명
FILE_PATH="${DATA_DIR}/${FILE_NAME}"
TABLE_NAME="tloaddata_all" # 대상 테이블명

# 로그 파일 설정
LOG_FILE="${DATA_DIR}/load_data_$(date +%Y%m%d).log"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 데이터 적재 시작: ${FILE_NAME}" >> "$LOG_FILE"

# =================================================================
# 3. MariaDB LOAD DATA 실행
# =================================================================
#mariadb --local-infile=1 -v "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1
mariadb --local-infile=1 -v -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE" 2>&1

delete from aqtdb.tloaddata_eai where 1=1 and SUBSTR(sdata, 78, 4) like '*%';
delete from aqtdb.tloaddata_efe where 1=1 and SUBSTR(sdata, 78, 4) like '*%';
delete from aqtdb.tloaddata_fep where 1=1 and SUBSTR(sdata, 78, 4) like '*%';
delete from aqtdb.tloaddata_mca where 1=1 and SUBSTR(sdata, 78, 4) like '*%';

update aqtvdb.tvsvrdata_t set cdate = sysdate() where 1=1;
-- -----------------------
insert into tloaddata_all(
   tcode
 , stime
 , rtime
 , elapsed
 , srcip
 , srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , rsp_sys_cd
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , CAST(stime AS CHAR CHARACTER SET euckr)
  , CAST(rtime AS CHAR CHARACTER SET euckr)
  , elapsed
  , trim(CAST(srcip AS CHAR CHARACTER SET euckr)) as srcip
  , srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from tloaddata_eai
;

insert into tloaddata_all(
   tcode
 , stime
 , rtime
 , elapsed
 , srcip
 , srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , rsp_sys_cd
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , CAST(stime AS CHAR CHARACTER SET euckr)
  , CAST(rtime AS CHAR CHARACTER SET euckr)
  , elapsed
  , trim(CAST(srcip AS CHAR CHARACTER SET euckr)) as srcip
  , srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from tloaddata_efe
;

insert into tloaddata_all(
   tcode
 , stime
 , rtime
 , elapsed, srcip, srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , rsp_sys_cd
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , CAST(stime AS CHAR CHARACTER SET euckr)
  , CAST(rtime AS CHAR CHARACTER SET euckr)
  , elapsed, srcip, srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from tloaddata_fep
;

insert into tloaddata_all(
   tcode
 , stime, rtime, elapsed, srcip, srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , rsp_sys_cd
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , stime, rtime, elapsed, srcip, srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from tloaddata_mca
;

insert into tloaddata_all(
   tcode
 , stime, rtime, elapsed, srcip, srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , rsp_sys_cd
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , CAST(stime AS CHAR CHARACTER SET euckr)
  , CAST(rtime AS CHAR CHARACTER SET euckr)
  , elapsed
  , trim(CAST(srcip AS CHAR CHARACTER SET euckr)) as srcip
  , srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from tloaddata_ofep
;

insert into tloaddata_all(
   tcode
 , stime, rtime, elapsed, srcip, srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , rsp_sys_cd
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , CAST(stime AS CHAR CHARACTER SET euckr)
  , CAST(rtime AS CHAR CHARACTER SET euckr)
  , elapsed
  , trim(CAST(srcip AS CHAR CHARACTER SET euckr)) as srcip
  , srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from tloaddata_opb
;
-- ---------------------------------------------------------------
update tloaddata_all a
join aqtvdb.jmdata_e_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.glbl_id_prg_srno
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'ES%'
and b.com_4 = 'SI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_e_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+3 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'ES%'
and b.com_4 = 'SO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_e_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.GLBL_ID_PRG_SRNO
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'ET%'
and b.com_4 = 'TI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_e_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+1 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'ET%'
and b.com_4 = 'TO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;
-- ---------------------------------------------------------------
update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.glbl_id_prg_srno
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'MS%'
and b.com_4 = 'SI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+3 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'MS%'
and b.com_4 = 'SO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.GLBL_ID_PRG_SRNO
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'MT%'
and b.com_4 = 'TI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+1 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'MT%'
and b.com_4 = 'TO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;
-- ---------------------------------------------------------------
update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.glbl_id_prg_srno
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'LS%'
and b.com_4 = 'SI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+3 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'LS%'
and b.com_4 = 'SO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.GLBL_ID_PRG_SRNO
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'LT%'
and b.com_4 = 'TI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_m_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+1 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'LT%'
and b.com_4 = 'TO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;
-- ---------------------------------------------------------------
update tloaddata_all a
join aqtvdb.jmdata_tf_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.glbl_id_prg_srno
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'FS%'
and b.com_4 = 'SI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_tf_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+3 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'FS%'
and b.com_4 = 'SO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_tf_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.GLBL_ID_PRG_SRNO
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'FT%'
and b.com_4 = 'TI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_tf_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+1 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'FT%'
and b.com_4 = 'TO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;
-- ---------------------------------------------------------------
update tloaddata_all a
join aqtvdb.jmdata_ef_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.glbl_id_prg_srno
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'NS%'
and b.com_4 = 'SI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_ef_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+3 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'NS%'
and b.com_4 = 'SO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_ef_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno = b.GLBL_ID_PRG_SRNO
set a.sdata = b.raw_payload 
, a.glbl_id = substr(b.raw_payload, 46, 32)
where a.tcode like 'NT%'
and b.com_4 = 'TI'
and nvl(a.sdata,'') <> nvl(b.raw_payload,'')
;

update tloaddata_all a
join aqtvdb.jmdata_ef_b b
	on a.intf_id = b.intf_id
	and a.org_glbl_id = b.org_glbl_id
	and a.seqno+1 = b.GLBL_ID_PRG_SRNO
set a.rdata = b.raw_payload 
where a.tcode like 'NT%'
and b.com_4 = 'TO'
and nvl(a.rdata,'') <> nvl(b.raw_payload,'')
;
-- -----------------------
update tloaddata_all set cdate = sysdate() where 1=1;
-- -----------------------

update tloaddata_all
set sdata = concat(substr(cast(LENGTH(sdata)-8 + 100000000 as char(9)), 2, 8), substr(sdata, 9))
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
and trim(sdata) <> '@@'
and slen <> left(sdata,8)+8
;

update tloaddata_all
set intf_id = substr(CAST(sdata AS CHAR CHARACTER SET euckr), 156, 12)
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
and intf_id <> substr(sdata, 156, 12)
;

update tloaddata_all
set org_glbl_id = substr(CAST(sdata AS CHAR CHARACTER SET euckr), 14, 32)
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
and org_glbl_id <> substr(sdata, 14, 32)
;

update tloaddata_all
set glbl_id = substr(CAST(sdata AS CHAR CHARACTER SET euckr), 46, 32)
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
and glbl_id <> substr(sdata, 46, 32)
;
-- -----------------------
UPDATE tloaddata_all a
INNER JOIN (SELECT pkey
			     , STR_TO_DATE(CASE WHEN LENGTH(rdata_rtime) = 9 THEN RPAD(CONCAT(LEFT(sdata_stime, 8), rdata_rtime), 17, '0')
						            WHEN LENGTH(rdata_rtime) BETWEEN 10 AND 17 THEN RPAD(rdata_rtime, 17, '0')
						       	    ELSE rdata_rtime 
						       END, '%Y%m%d%H%i%S%f') AS p_rtime
			FROM (  SELECT pkey
				         , TRIM(REPLACE(COALESCE(SUBSTR(sdata, 206,17),''), ' ', '')) AS sdata_stime
				         , TRIM(REPLACE(COALESCE(SUBSTR(sdata, 236,17),''), ' ', '')) AS sdata_rtime
				         , TRIM(REPLACE(COALESCE(SUBSTR(rdata, 206,17),''), ' ', '')) AS rdata_stime
				         , TRIM(REPLACE(COALESCE(SUBSTR(rdata, 236,17),''), ' ', '')) AS rdata_rtime
				    FROM tloaddata_all
				    WHERE 1=1
				    and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
				) ParsedData
			WHERE rdata_rtime <> ''
			and sdata_stime <> ''
			and length(sdata_stime) > 5) b
	on a.pkey = b.pkey 
SET a.rtime = b.p_rtime
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
;
-- -----------------------
update tloaddata_all 
set rdata = concat(substr(rdata, 1, 204), 'R', substr(rdata, 206))
where 1=1
and substr(rdata, 205, 1) <> 'R'
and trim(rdata) <> '@@'
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
;

update tloaddata_all 
set sdata = concat(substr(sdata, 1, 204), 'S', substr(sdata, 206))
where 1=1
and substr(sdata, 205, 1) <> 'S'
and trim(sdata) <> '@@'
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
;

update tloaddata_all 
set sdata = concat(substr(sdata, 1, 138), 'T', substr(sdata, 140))
where 1=1
and trim(sdata) <> '@@'
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
;
-- -----------------------
UPDATE aqtdb.tloaddata_all 
SET proto = case when proto in (0,3) then 0 else proto end
  , uri = case when proto in (0,3) then intf_id else uri end
  , seqno = CAST(SUBSTR(sdata, 78, 4) AS DECIMAL(4,0))
--   , slen = LENGTH(sdata) 
  , slen = CHAR_LENGTH(TRIM(TRAILING '\n' FROM sdata)) 
--   , rlen = LENGTH(rdata)
  , rlen = CHAR_LENGTH(TRIM(TRAILING '\n' FROM rdata)) 
  , stime = case when datediff(stime,rtime) > 0 then rtime else stime end
  , rtime = case when svctime > 86400 then DATE_ADD(stime, INTERVAL 9999 SECOND) else rtime end
  , elapsed = case when datediff(stime,rtime) > 0 then time_to_sec(timediff(rtime,stime)) 
  				   when svctime > 86400 then 9999
  				   else elapsed end
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
;
-- -----------------------
update aqtdb.tloaddata_all 
set proto=3 
where 1=1
and (tcode like 'MTC%' or tcode like 'ETC%' or tcode like 'FTC%' or tcode like 'NTC%')
;

UPDATE aqtdb.tloaddata_all 
SET uri = case when (uri like '#%' or tran_cd like '#%' or nvl(tran_cd,'') = '') then ' ' else uri end
  , tran_cd = case when (uri like '#%' or tran_cd like '#%' or nvl(tran_cd,'') = '') then ' ' else tran_cd end
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
;

update tloaddata_all 
set uri = '/'
  , method='POST' 
  , headers='Content-Type: application/octet-stream\r\nAccept: application/json'
  , proto=1
where 1=1
and ((tcode like 'ETN%')
	or (tcode like 'M%'
		and rsp_sys_cd in ( 'AIP','BPL','BPR','DST','IEU'
    		               ,'ITU','KST','MSS','PID','REU'
        		          ,'RNU','TLV','TRS','WTB','WTI'))
	or (tcode like 'M%'
		and rsp_sys_cd in ('UTM')
		and intf_id not in ('UTMMR0007396','UTMMR0047044','UTMMR0056335'))
    )
;

update tloaddata_all
set sdata = CAST(sdata AS CHAR CHARACTER SET euckr)
where 1=1
and tcode like 'E%'
;
-- -----------------------
UPDATE aqtdb.tloaddata_all a 
JOIN aqtdb.tinterfaceinfo b 
	ON a.intf_id = b.intf_id 
SET a.tcode = concat(substr(a.tcode,1,2), if(b.rsp_sys_cd in ('SMP','SMA','CBS','CBM'),'C','N'), substr(a.tcode,4,2)) 
WHERE 1=1  
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
AND a.tcode != concat(substr(a.tcode,1,2), if(b.rsp_sys_cd in ('SMP','SMA','CBS','CBM'),'C','N'), substr(a.tcode,4,2))
; 

update tloaddata_all a
join tmcaport p
	on SUBSTR(a.sdata,198,3) = p.syscd
	and p.proto = '1'
set a.tcode = concat('LS',substr(a.tcode, 3, 3))
where 1=1
and a.tcode like 'MS%'
;

update tloaddata_all
set uri = '/'
  , method='POST'
  , headers='Content-Type: application/octet-stream; charset=MS949\r\nAccept: application/json'
  , proto=1
where 1=1
and tcode like 'L%'
;
-- -----------------------
update aqtdb.tloaddata_all a 
JOIN aqtdb.tinterfaceinfo b 
	ON a.intf_id = b.intf_id 
set a.rsp_sys_cd = b.rsp_sys_cd
WHERE 1=1  
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
and a.rsp_sys_cd <> b.rsp_sys_cd 
and length(b.rsp_sys_cd) < 4
; 

update tloaddata_all
set rlen = substr(rdata, 1, 8)+8
where 1=1
and (tcode like 'M%' or tcode like 'L%' or tcode like 'E%' or tcode like 'F%' or tcode like 'N%')
and rdata IS NOT NULL
and LENGTH(rdata) >= 8
and trim(rdata) <> '@@'
AND SUBSTR(rdata, 1, 8) REGEXP '^[0-9]+$'
and substr(rdata, 1, 8)+8 <> CHAR_LENGTH(rdata)
;

-- -----------------------
-- 10. TCODE 수정
 update tloaddata_all a
  left join tinterfaceinfo b 
  	on a.intf_id = b.intf_id
  set tcode = concat(case when b.business_code = 'EFHB' then 'Q' -- 전자금융공동망
                          when b.business_code in ('OPBK','WCER','PACK') then 'S' -- OPBK(오픈뱅킹), WCER(WON인증), PACK(신용꾸러미)
                          else 'R' end
					,substr(tcode,2,1)
					,case when b.rsp_sys_cd in ('SMP','SMA','CBS','CBM') and SUBSTR(a.intf_id, 1, 3) <> 'EXT' then 'C'
						  when b.rsp_sys_cd in ('SMP','SMA','CBS','CBM') and SUBSTR(a.intf_id, 1, 3) = 'EXT' then 'C'
						  when b.rsp_sys_cd not in ('SMP','SMA','CBS','CBM') and SUBSTR(a.intf_id, 1, 3) = 'EXT' then 'N'
						  when b.rsp_sys_cd not in ('SMP','SMA','CBS','CBM') and SUBSTR(a.intf_id, 1, 3) <> 'EXT' then 'N'
						  else 'N' end
					,if(proto = 1, '1','0')
					,substr(tcode,5)
                	)
  where 1=1
  and( substr(tcode, 1, 1) = 'F'
  or  substr(tcode, 1, 1) = 'O'
  or  substr(tcode, 1, 1) = 'P'
  or  substr(tcode, 1, 1) = 'N')
;

insert into tloaddata(
   tcode
 , stime
 , rtime
 , elapsed
 , srcip
 , srcport, dstip, dstport
 , proto
 , method
 , uri
 , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
 , sdata, rdata, cdate
 , org_glbl_id
 , glbl_id
 , intf_id
 , rsp_sys_cd
 , log_type
 , tran_cd
  )
  select CAST(tcode AS CHAR CHARACTER SET euckr)
  , CAST(stime AS CHAR CHARACTER SET euckr)
  , CAST(rtime AS CHAR CHARACTER SET euckr)
  , elapsed
  , trim(CAST(srcip AS CHAR CHARACTER SET euckr)) as srcip
  , srcport, dstip, dstport
  , CAST(proto AS CHAR CHARACTER SET euckr)
  , method
  , CAST(uri AS CHAR CHARACTER SET euckr)
  , seqno, ackno, rcode, rhead, errinfo, params, headers, slen, rlen
  , sdata, rdata, cdate
  , CAST(org_glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(glbl_id AS CHAR CHARACTER SET euckr)
  , CAST(intf_id AS CHAR CHARACTER SET euckr)
  , CAST(rsp_sys_cd AS CHAR CHARACTER SET euckr)
  , CAST(log_type AS CHAR CHARACTER SET euckr)
  , CAST(tran_cd AS CHAR CHARACTER SET euckr)
  from tloaddata_all
;

-- tloaddata TCODE 수정
update aqtdb.tloaddata
set tcode = concat(substr(tcode,1,4),if(stime < '2026-07-01 00:00:00','1','2'))
where 1=1
and substr(tcode,5,1) = '0'
;

truncate table aqtvdb.tsvrdata;

insert into aqtvdb.tsvrdata(org_glbl_id, glbl_id, intf_id, rsp_sys_cd, log_type, tran_cd, pkey, glbl_id_prg_srno)
select org_glbl_id, glbl_id, intf_id, rsp_sys_cd, log_type, tran_cd, pkey, seqno from ttcppacket
;

delete from aqtvdb.tvsvrdata where cdate >= curdate();

insert into aqtvdb.tvsvrdata(tlm_chs_no,glbl_id,intf_id,log_type,sdata,rdata,cdate)
select tlm_chs_no,glbl_id,intf_id,log_type,sdata,rdata,cdate from aqtvdb.tvsvrdata_t
;

-- truncate table aqtvdb.tvsvrdata_t;
-- truncate table tloaddata_eai;
-- truncate table tloaddata_efe;
-- truncate table tloaddata_fep;
-- truncate table tloaddata_mca;
-- truncate table tloaddata_ofep;
-- truncate table tloaddata_all;

EOF
# =================================================================
# 4. 실행 결과 확인 및 마무리
# =================================================================
if [ $? -eq 0 ]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] 데이터 적재 완료 성공!" >> "$LOG_FILE"
else
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] 에러: 데이터 적재 중 오류 발생. 로그를 확인하세요." >> "$LOG_FILE"
  exit 1
fi

exit 0

