-- --------------------------------------------------------
-- 호스트:                          MySQL
-- 서버 버전:                        10.5.9-MariaDB - mariadb.org binary distribution
-- 서버 OS:                        Win64
-- HeidiSQL 버전:                  11.0.0.5919
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;

CREATE DATABASE IF NOT EXISTS `aqtdb2` ;
USE `aqtdb2`;

GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' IDENTIFIED BY 'dawinit1';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'localhost' IDENTIFIED BY 'dawinit1';

CREATE OR REPLACE USER 'aqtusr'@'%' IDENTIFIED BY 'Dawinit1!';
CREATE OR REPLACE USER 'aqtusr'@'localhost' IDENTIFIED BY 'Dawinit1!';
GRANT EXECUTE,SELECT, DELETE, INSERT, CREATE VIEW, EVENT, UPDATE, TRIGGER,alter,file  ON *.* TO 'aqtusr'@'%';
GRANT EXECUTE,SELECT, DELETE, INSERT, CREATE VIEW, EVENT, UPDATE, TRIGGER,alter,file  ON *.* TO 'aqtusr'@'localhost';

flush PRIVILEGES ;

-- 뷰 aqtdb.aqt_business_tb 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `aqt_business_tb` (
	`APP_ID` VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	`APPNM` VARCHAR(60) NULL COLLATE 'utf8_general_ci',
	`MAIN_MGR` VARCHAR(50) NULL COMMENT '담당자' COLLATE 'utf8_general_ci',
	`HOST_IP` VARCHAR(50) NULL COLLATE 'utf8_general_ci',
	`HOST_PORT` INT(11) NULL,
	`gubun` TINYINT(4) NULL,
	`scnt` INT(10) UNSIGNED NULL COMMENT '대상서비스수',
	`CRT_ID` VARCHAR(50) NOT NULL COMMENT '생성자 ID' COLLATE 'utf8_general_ci',
	`CRT_DT` DATETIME NOT NULL COMMENT '생성일자',
	`UDT_ID` VARCHAR(50) NULL COMMENT '수정자 ID' COLLATE 'utf8_general_ci',
	`UDT_DT` DATETIME NULL COMMENT '수정일자'
) ENGINE=MyISAM;

-- 테이블 aqtdb.aqt_commheaderfield_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_commheaderfield_tb` (
  `COMMHDFLD_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY (AUTO INCREMENT)',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무ID',
  `COMMHD_ID` int(11) NOT NULL COMMENT 'COMMHEADER ID(FK)',
  `FLD_KR_NM` varchar(200) DEFAULT NULL COMMENT '필드명(영문)',
  `FLD_EN_NM` varchar(200) DEFAULT NULL COMMENT '필드명(한글)',
  `FLD_TYPE` varchar(50) DEFAULT NULL COMMENT '필드타입',
  `FLD_LEN` int(11) DEFAULT NULL COMMENT '필드자리수',
  `FLD_CMT` varchar(500) DEFAULT NULL COMMENT '필드설명',
  `FLD_SGMT` char(1) DEFAULT NULL COMMENT '세그먼트(1:CHLHEADER, 2:COMMONHEADER, 3:DATAHEADER, 4:DATABODY, 5:TAIL)',
  `ST_POS` int(11) DEFAULT NULL COMMENT '시작위치',
  `FLD_ORDER` int(11) DEFAULT NULL COMMENT '순서',
  `ESSEN_YN` char(1) DEFAULT NULL COMMENT '필수여부',
  `DEFAULT_VAL` varchar(200) DEFAULT NULL COMMENT '기본값',
  `FLD_FORMAT` varchar(200) DEFAULT NULL COMMENT '포맷/패턴',
  `FLD_CDSET` varchar(200) DEFAULT NULL COMMENT '코드셋',
  `MASK_YN` char(1) DEFAULT NULL COMMENT '마스킹여부',
  `META_CONV_RULE` varchar(500) DEFAULT NULL COMMENT '비고 (메타성으로 변환 룰 입력)',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  PRIMARY KEY (`COMMHDFLD_ID`),
  KEY `IDX_AQT_COMMHEADERFIELD_TB_01` (`APP_ID`),
  KEY `IDX_AQT_COMMHEADERFIELD_TB_02` (`COMMHD_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='COMMHEADER 필드';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_commheader_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_commheader_tb` (
  `COMMHD_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY (AUTO INCREMENT)',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무ID',
  `COMMHD_KR_NM` varchar(200) DEFAULT NULL COMMENT 'COMMHEADER NAME(한글)',
  `COMMHD_EN_NM` varchar(200) DEFAULT NULL COMMENT 'COMMHEADER NAME(영문)',
  `MSG_TYPE` char(1) DEFAULT NULL COMMENT '전문유형(1:요청/2:응답)',
  `FORMAT_GB` char(1) DEFAULT NULL COMMENT '포맷(1:FIXED/2:JSON/3:XML)',
  `DIREC_GB` char(1) DEFAULT NULL COMMENT '방향(1:INBOUND/2:OUTBOUND)',
  `TOT_LEN` int(11) DEFAULT NULL COMMENT '전체길이(FIXED만 해당)',
  `COMMENT` varchar(500) DEFAULT NULL COMMENT '설명(해당 전문의 역할/설명)',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  PRIMARY KEY (`COMMHD_ID`),
  KEY `IDX_AQT_COMMHEADER_TB_01` (`APP_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='COMMHEADER 공통';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_messagedata_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_messagedata_tb` (
  `MSGDT_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY (AUTO INCREMENT)',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무ID',
  `MSG_ID` int(11) NOT NULL COMMENT '전문ID',
  `SVC_URI` varchar(500) DEFAULT NULL COMMENT 'URI/서비스',
  `PROTOCOL_GB` char(1) DEFAULT NULL COMMENT '프로토콜(0.TCP, 1.HTTP, 2.UDP, 3.TMAX)',
  `METHOD` varchar(20) DEFAULT NULL COMMENT 'Method(예:GET, POST, PUT, PATCH, DELETE, HEAD, OPTIONS)',
  `HEADER_VAL` varchar(5000) DEFAULT NULL COMMENT '전문 HEADER',
  `PARAM_VAL` varchar(5000) DEFAULT NULL COMMENT 'GET Parameter',
  `FIXEDLEN_VAL` mediumblob DEFAULT NULL COMMENT 'FIXED LEN 데이터',
  `COMMENT` varchar(500) DEFAULT NULL COMMENT '비고',
  `CRT_ID` varchar(50) NOT NULL DEFAULT '' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT '' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() ON UPDATE current_timestamp() COMMENT '수정일자',
  `srcip` varchar(30) DEFAULT NULL COMMENT '소스ip',
  `srcport` int(10) unsigned DEFAULT NULL COMMENT '소스port',
  `o_dstip` varchar(30) DEFAULT NULL COMMENT 'org 목적지ip',
  `o_dstport` int(10) unsigned DEFAULT NULL COMMENT 'org 목적지port',
  `dstip` varchar(30) DEFAULT NULL COMMENT '목적지ip',
  `dstport` int(10) unsigned DEFAULT NULL COMMENT '목적지port',
  `origin` char(1) DEFAULT NULL COMMENT '0:자동생성(tloaddata) 1:수작업등록',
  `rcode` int(10) unsigned DEFAULT NULL COMMENT 'return code',
  `RHEADER_VAL` varchar(5000) DEFAULT NULL COMMENT 'Response 전문 HEADER',
  `RFIXEDLEN_VAL` mediumblob DEFAULT NULL COMMENT '수신 데이터',
  PRIMARY KEY (`MSGDT_ID`),
  KEY `IDX_AQT_MESSAGEDATA_TB_01` (`APP_ID`),
  KEY `IDX_AQT_MESSAGEDATA_TB_02` (`MSG_ID`),
  KEY `IDX_SVC_URI_DT` (`SVC_URI`,`CRT_DT`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=COMPRESSED COMMENT='공통전문 + 업무전문 자료';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_messagefield_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_messagefield_tb` (
  `MSGFLD_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY (AUTO INCREMENT)',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무ID',
  `MSG_ID` int(11) NOT NULL COMMENT '전문ID',
  `FLD_KR_NM` varchar(200) DEFAULT NULL COMMENT '필드명(영문)',
  `FLD_EN_NM` varchar(200) DEFAULT NULL COMMENT '필드명(한글)',
  `FLD_TYPE` varchar(50) DEFAULT NULL COMMENT '필드타입',
  `FLD_LEN` int(11) DEFAULT NULL COMMENT '필드자리수',
  `FLD_CMT` varchar(500) DEFAULT NULL COMMENT '필드설명',
  `FLD_SGMT` char(1) DEFAULT NULL COMMENT '세그먼트(HEADER, BODY, TAILER)',
  `ST_POS` int(11) DEFAULT NULL COMMENT '시작위치',
  `FLD_DEPTH` int(11) DEFAULT NULL COMMENT '필드깊이',
  `REPET_NUM` int(11) DEFAULT NULL COMMENT '반복횟수',
  `FLD_ORDER` int(11) DEFAULT NULL COMMENT '순서',
  `ESSEN_YN` char(1) DEFAULT NULL COMMENT '필수여부',
  `DEFAULT_VAL` varchar(200) DEFAULT NULL COMMENT '기본값',
  `FLD_FORMAT` varchar(200) DEFAULT NULL COMMENT '포맷/패턴',
  `DY_YN` char(1) DEFAULT NULL COMMENT 'Dynamic',
  `DY_KIND` char(1) DEFAULT NULL COMMENT '1.날짜(YYYY-MM-DD) 2.시간(HH:MM:SS) 3.날짜+시간(YYYY-MM-DD HH:MM:SS) 4.일련번호(자동생성) 5.UUID(32자리)',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() ON UPDATE current_timestamp() COMMENT '수정일자',
  PRIMARY KEY (`MSGFLD_ID`),
  KEY `IDX_AQT_MESSAGEFIELD_TB_01` (`APP_ID`),
  KEY `IDX_AQT_MESSAGEFIELD_TB_02` (`MSG_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='업무전문 필드';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_message_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_message_tb` (
  `MSG_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY (AUTO INCREMENT)',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무ID',
  `COMMHD_ID` int(11) NOT NULL COMMENT 'COMMHEADER ID(FK)',
  `MSG_KR_NM` varchar(200) DEFAULT NULL COMMENT '전문명(한글)',
  `MSG_EN_NM` varchar(200) DEFAULT NULL COMMENT '전문명(영문)',
  `REL_MSG_ID` int(11) DEFAULT NULL COMMENT '연관업무ID(송신:수신)',
  `MSG_TYPE` char(1) DEFAULT NULL COMMENT '전문유형(요청/응답)',
  `FORMAT_GB` char(1) DEFAULT NULL COMMENT '포맷(FIXED/JSON/XML)',
  `DIREC_GB` char(1) DEFAULT NULL COMMENT '방향(INBOUND/OUTBOUND)',
  `TOT_LEN` int(11) DEFAULT NULL COMMENT '전체길이(FIXED만 해당)',
  `COMMENT` varchar(500) DEFAULT NULL COMMENT '설명(해당 전문의 역할/설명)',
  `CRT_ID` varchar(50) NOT NULL DEFAULT '' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT '' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() ON UPDATE current_timestamp() COMMENT '수정일자',
  PRIMARY KEY (`MSG_ID`),
  KEY `IDX_AQT_MESSAGE_TB_01` (`APP_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='업무전문 공통';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 뷰 aqtdb.aqt_project_tb 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `aqt_project_tb` (
	`PRJ_ID` INT(11) NOT NULL,
	`PRJ_NM` VARCHAR(200) NULL COLLATE 'utf8_general_ci',
	`TCODE` VARCHAR(20) NULL COLLATE 'utf8_general_ci',
	`ENC_VAL` VARCHAR(20) NULL COMMENT 'default encoding' COLLATE 'utf8_general_ci',
	`PROTO_COL` CHAR(1) NULL COLLATE 'utf8_general_ci',
	`DIFFC_COND` VARCHAR(200) NULL COLLATE 'utf8_general_ci',
	`COMPR_YN` CHAR(1) NULL COLLATE 'utf8_general_ci',
	`VIRT_COL1` VARCHAR(50) NULL COLLATE 'utf8_general_ci',
	`VIRT_COL2` VARCHAR(50) NULL COLLATE 'utf8_general_ci'
) ENGINE=MyISAM;

-- 테이블 aqtdb.aqt_scenariotestcasedata_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_scenariotestcasedata_tb` (
  `SITCD_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY',
  `SIO_ID` varchar(20) NOT NULL COMMENT '시나리오PKEY',
  `SITC_ID` int(11) NOT NULL COMMENT '시나리오테스트케이스PKEY',
  `TC_O_SENDDT` datetime DEFAULT NULL COMMENT 'org 송신시간',
  `TC_SENDDT` datetime DEFAULT NULL COMMENT '송신시간',
  `TC_RECEIVEDT` datetime DEFAULT NULL COMMENT '수신시간',
  `TC_TIMETAKEN` double(22,3) DEFAULT NULL COMMENT '소요시간',
  `TC_RESULT` varchar(50) DEFAULT NULL COMMENT '수행결과',
  `TC_RESPCODE` int(10) unsigned DEFAULT NULL COMMENT '응답코드',
  `TC_ERRLOG` varchar(50) DEFAULT NULL COMMENT '오류내역',
  `SVC_URI` varchar(500) DEFAULT NULL COMMENT 'URI/서비스',
  `RHEADER_VAL` varchar(5000) DEFAULT NULL COMMENT 'Response 전문 HEADER',
  `HEADER_VAL` varchar(5000) DEFAULT NULL COMMENT '전문 HEADER',
  `PARAM_VAL` varchar(5000) DEFAULT NULL COMMENT 'GET Parameter',
  `SLEN` int(10) unsigned DEFAULT 0 COMMENT '송신데이터길이',
  `RLEN` int(10) unsigned DEFAULT 0 COMMENT '수신데이터길이',
  `RFIXEDLEN_VAL` mediumblob DEFAULT NULL COMMENT '수신 데이터',
  `FIXEDLEN_VAL` mediumblob DEFAULT NULL COMMENT '송신 데이터',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  `srcip` varchar(30) DEFAULT NULL COMMENT '소스ip',
  `srcport` int(10) unsigned DEFAULT NULL COMMENT '소스port',
  `o_dstip` varchar(30) DEFAULT NULL COMMENT 'org 목적지ip',
  `o_dstport` int(10) unsigned DEFAULT NULL COMMENT 'org 목적지port',
  `dstip` varchar(30) DEFAULT NULL COMMENT '목적지ip',
  `dstport` int(10) unsigned DEFAULT NULL COMMENT '목적지port',
  `PROTOCOL_GB` char(1) DEFAULT NULL COMMENT '프로토콜(0.TCP, 1.HTTP, 2.UDP, 3.TMAX)',
  `origin` char(1) DEFAULT NULL COMMENT '0:자동생성(tloaddata) 1:수작업등록',
  `METHOD` varchar(20) DEFAULT NULL COMMENT 'Method(예:GET, POST, PUT, PATCH, DELETE, HEAD, OPTIONS)',
  PRIMARY KEY (`SITCD_ID`),
  KEY `IDX_AQT_SCENARIOTESTCASEDATA_TB_01` (`SIO_ID`),
  KEY `IDX_AQT_SCENARIOTESTCASEDATA_TB_02` (`SITC_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='시나리오 테스트케이스 데이터';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_scenariotestcase_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_scenariotestcase_tb` (
  `SITC_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY',
  `SIO_ID` varchar(20) NOT NULL COMMENT '시나리오PKEY',
  `TC_ID` varchar(20) NOT NULL COMMENT '테스트케이스PKEY',
  `SITC_ORD` int(10) DEFAULT NULL COMMENT '수행순서',
  `SITC_STDT` datetime DEFAULT NULL COMMENT '시작시간',
  `SITC_EDDT` datetime DEFAULT NULL COMMENT '종료시간',
  `SITC_DURTM` int(10) DEFAULT NULL COMMENT '소요시간',
  `SITC_RESULT` char(1) DEFAULT NULL COMMENT '수행결과(1:정상, 2:실패)',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  PRIMARY KEY (`SITC_ID`),
  KEY `IDX_AQT_SCENARIOTESTCASE_TB_01` (`SIO_ID`),
  KEY `IDX_AQT_SCENARIOTESTCASE_TB_02` (`TC_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='시나리오 테스트케이스';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_scenario_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_scenario_tb` (
  `SIO_ID` varchar(20) NOT NULL COMMENT '시나리오PKEY',
  `SIO_NM` varchar(200) DEFAULT NULL COMMENT '시나리오명',
  `SIO_OWNER` varchar(50) DEFAULT NULL COMMENT '책임자(설계자)',
  `SIO_ACTOR` varchar(50) DEFAULT NULL COMMENT '수행주체',
  `SIO_REQID` varchar(50) DEFAULT NULL COMMENT '기획서/요구사항',
  `SIO_ESTTM` int(10) DEFAULT NULL COMMENT '수행예상시간',
  `SIO_EXEPHASE` varchar(50) DEFAULT NULL COMMENT '테스트수행단계(차수)(예:1차통합, 2차통합, 최종리허설)',
  `SIO_LASTRDT` datetime DEFAULT sysdate() COMMENT '마지막 실행일자',
  `SIO_DESC` varchar(500) DEFAULT NULL COMMENT '설명',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  PRIMARY KEY (`SIO_ID`),
  KEY `IDX_AQT_SCENARIO_TB_01` (`SIO_NM`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='시나리오';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 뷰 aqtdb.aqt_service_tb 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `aqt_service_tb` (
	`svc_id` INT(10) UNSIGNED NOT NULL,
	`svc_uri` VARCHAR(256) NOT NULL COMMENT '서비스id or uri' COLLATE 'utf8_general_ci',
	`app_id` VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	`svc_kr_nm` VARCHAR(200) NULL COMMENT '한글서비스명' COLLATE 'utf8_general_ci',
	`svc_en_nm` VARCHAR(200) NULL COMMENT '영문서비스명' COLLATE 'utf8_general_ci',
	`svc_kind` CHAR(1) NULL COMMENT '서비스종류' COLLATE 'utf8_general_ci',
	`task` VARCHAR(50) NULL COMMENT '업무명' COLLATE 'utf8_general_ci',
	`svc_mgr` VARCHAR(50) NULL COMMENT '담당자' COLLATE 'utf8_general_ci',
	`cumcnt` INT(10) UNSIGNED NULL COMMENT '누적건수',
	`crt_id` VARCHAR(50) NOT NULL COMMENT '생성자 ID' COLLATE 'utf8_general_ci',
	`crt_dt` DATETIME NOT NULL COMMENT '생성일자',
	`udt_id` VARCHAR(50) NULL COMMENT '수정자 ID' COLLATE 'utf8_general_ci',
	`udt_dt` DATETIME NULL COMMENT '수정일자'
) ENGINE=MyISAM;

-- 테이블 aqtdb.aqt_testcasedata_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_testcasedata_tb` (
  `TCDT_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY (AUTO INCREMENT)',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무ID',
  `TC_ID` varchar(20) NOT NULL COMMENT '테스트케이스ID (TESTCASE ID)',
  `SEARCH_ID` int(11) NOT NULL COMMENT '검색조건ID',
  `MSG_ID` int(11) NOT NULL COMMENT '전문ID',
  `TC_O_SENDDT` datetime DEFAULT NULL COMMENT 'org 송신시간',
  `TC_SENDDT` datetime DEFAULT NULL COMMENT '송신시간',
  `TC_RECEIVEDT` datetime DEFAULT NULL COMMENT '수신시간',
  `TC_TIMETAKEN` double(22,3) DEFAULT NULL COMMENT '소요시간',
  `TC_RESULT` varchar(50) DEFAULT NULL COMMENT '수행결과',
  `TC_RESPCODE` int(10) unsigned DEFAULT NULL COMMENT '응답코드',
  `TC_ERRLOG` varchar(50) DEFAULT NULL COMMENT '오류내역',
  `SVC_URI` varchar(500) DEFAULT NULL COMMENT 'URI/서비스',
  `RHEADER_VAL` varchar(5000) DEFAULT NULL COMMENT 'Response 전문 HEADER',
  `HEADER_VAL` varchar(5000) DEFAULT NULL COMMENT '전문 HEADER',
  `PARAM_VAL` varchar(5000) DEFAULT NULL COMMENT 'GET Parameter',
  `SLEN` int(10) unsigned DEFAULT NULL COMMENT '송신데이터길이',
  `RLEN` int(10) unsigned DEFAULT NULL COMMENT '수신데이터길이',
  `RFIXEDLEN_VAL` mediumblob DEFAULT NULL COMMENT '수신 데이터',
  `FIXEDLEN_VAL` mediumblob DEFAULT NULL COMMENT '송신 데이터',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  `srcip` varchar(30) DEFAULT NULL COMMENT '소스ip',
  `srcport` int(10) unsigned DEFAULT NULL COMMENT '소스port',
  `o_dstip` varchar(30) DEFAULT NULL COMMENT 'org 목적지ip',
  `o_dstport` int(10) unsigned DEFAULT NULL COMMENT 'org 목적지port',
  `dstip` varchar(30) DEFAULT NULL COMMENT '목적지ip',
  `dstport` int(10) unsigned DEFAULT NULL COMMENT '목적지port',
  `PROTOCOL_GB` char(1) DEFAULT NULL COMMENT '프로토콜(0.TCP, 1.HTTP, 2.UDP, 3.TMAX)',
  `origin` char(1) DEFAULT NULL COMMENT '0:자동생성(tloaddata) 1:수작업등록',
  `METHOD` varchar(20) DEFAULT NULL COMMENT 'Method(예:GET, POST, PUT, PATCH, DELETE, HEAD, OPTIONS)',
  PRIMARY KEY (`TCDT_ID`),
  KEY `IDX_AQT_TESTCASEDATA_TB_01` (`APP_ID`),
  KEY `IDX_AQT_TESTCASEDATA_TB_02` (`TC_ID`),
  KEY `IDX_AQT_TESTCASEDATA_TB_03` (`SEARCH_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='테스트 케이스 데이터';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_testcasesearch_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_testcasesearch_tb` (
  `SEARCH_ID` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT 'PKEY (AUTO INCREMENT)',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무 ID',
  `TC_ID` varchar(20) NOT NULL COMMENT '테스트 케이스 ID (TESTCASE ID)',
  `MSG_ID` int(11) DEFAULT NULL COMMENT '전문 ID',
  `MSGFLD01_ID` int(11) DEFAULT NULL COMMENT '전문필드01 ID',
  `SEARCH01_NM` varchar(500) DEFAULT NULL COMMENT '검색어01',
  `MSGFLD02_ID` int(11) DEFAULT NULL COMMENT '전문필드02 ID',
  `SEARCH02_NM` varchar(500) DEFAULT NULL COMMENT '검색어02',
  `MSGFLD03_ID` int(11) DEFAULT NULL COMMENT '전문필드03 ID',
  `SEARCH03_NM` varchar(500) DEFAULT NULL COMMENT '검색어03',
  `MSGFLD04_ID` int(11) DEFAULT NULL COMMENT '전문필드04 ID',
  `SEARCH04_NM` varchar(500) DEFAULT NULL COMMENT '검색어04',
  `SEARCH_CNT` int(10) DEFAULT 0 COMMENT '조회건수',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  PRIMARY KEY (`SEARCH_ID`),
  KEY `IDX_AQT_TESTCASESEARCH_TB_01` (`APP_ID`),
  KEY `IDX_AQT_TESTCASESEARCH_TB_02` (`TC_ID`),
  KEY `IDX_AQT_TESTCASESEARCH_TB_03` (`MSG_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='테스트 케이스 검색조건';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.aqt_testcase_tb 구조 내보내기
CREATE TABLE IF NOT EXISTS `aqt_testcase_tb` (
  `TC_ID` varchar(20) NOT NULL COMMENT 'PKEY',
  `APP_ID` varchar(20) NOT NULL COMMENT '업무 ID',
  `TC_NAME` varchar(200) DEFAULT NULL COMMENT '테스트케이스 명',
  `TC_GUBUN` char(1) NOT NULL DEFAULT '0' COMMENT '0:단위케스트, 1:통합테스트, 2:성능테스트',
  `TC_WRITER` varchar(50) DEFAULT NULL COMMENT '작성자',
  `TC_WRTDT` datetime DEFAULT sysdate() COMMENT '작성일자',
  `TC_BUSMGR` varchar(50) DEFAULT NULL COMMENT '업무담당자',
  `TC_ITMGR` varchar(50) DEFAULT NULL COMMENT 'IT담당자',
  `TC_SERVER` varchar(50) DEFAULT NULL COMMENT '대상서버',
  `TC_PORT` varchar(50) DEFAULT NULL COMMENT '대상PORT',
  `CRT_ID` varchar(50) NOT NULL DEFAULT 'MONADMIN' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT sysdate() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT 'MONADMIN' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT sysdate() COMMENT '수정일자',
  `type` char(1) DEFAULT NULL COMMENT '1.배치테스트 2.실시간',
  `endDate` date DEFAULT NULL COMMENT '테스트종료일',
  `tdir` varchar(80) DEFAULT NULL,
  `thost` varchar(50) DEFAULT NULL,
  `tport` int(10) unsigned DEFAULT NULL,
  `encval` varchar(100) DEFAULT NULL,
  `pro` char(1) DEFAULT NULL,
  `svc_cnt` int(10) unsigned DEFAULT NULL,
  `fsvc_cnt` int(10) unsigned DEFAULT NULL,
  `data_cnt` int(10) unsigned DEFAULT NULL,
  `scnt` int(10) unsigned DEFAULT NULL,
  `fcnt` int(10) unsigned DEFAULT NULL,
  `cmpCode` varchar(20) DEFAULT NULL COMMENT '주비교테스트',
  `tenv` varchar(100) DEFAULT NULL COMMENT '별도환경파일위치',
  PRIMARY KEY (`TC_ID`),
  KEY `IDX_AQT_TESTCASE_TB_01` (`APP_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='테스트 케이스';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 이벤트 aqtdb.ev_cnt_upd 구조 내보내기
DELIMITER //
CREATE EVENT `ev_cnt_upd` ON SCHEDULE EVERY 1 DAY STARTS '2025-11-20 01:00:59' ON COMPLETION PRESERVE DISABLE COMMENT '서비스별 총누적건수 업데이트' DO BEGIN

	CALL sp_allsum();
END//
DELIMITER ;

-- 프로시저 aqtdb.sp_allsum 구조 내보내기
DELIMITER //
CREATE PROCEDURE `sp_allsum`()
BEGIN

	DECLARE done INT DEFAULT FALSE;
	DECLARE VCODE VARCHAR(50) ;
	DECLARE cur CURSOR FOR SELECT CODE tcode FROM tmaster WHERE lvl > '0'  ;
	
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  OPEN cur;

  read_loop: LOOP
    FETCH cur INTO VCODE;

    IF done THEN
      LEAVE read_loop;
    END IF;

	CALL sp_summary(vcode) ;
  END LOOP;

  CALL sp_insService() ;
  CLOSE cur;
END//
DELIMITER ;

-- 프로시저 aqtdb.sp_copytestdata 구조 내보내기
DELIMITER //
CREATE PROCEDURE `sp_copytestdata`(
	IN `src_code` VARCHAR(50),
	IN `dst_code` VARCHAR(50),
	IN `cond` VARCHAR(1000),
	IN `numbyuri` INT
)
main: BEGIN

/*
	DECLARE cnt1 INT ;
	SELECT COUNT(1) INTO cnt1 FROM ttcppacket WHERE TCODE = dst_code ;
	
	if cnt1 > 0 then
		SELECT '이전 복사작업된 데이터가 있습니다.' ;
		leave main;
	END if ;
*/	
	DECLARE v_pkey INT ;
	DECLARE v_msg_u VARCHAR(100) DEFAULT '' ;
	DECLARE v_msg VARCHAR(100) ;
	
   DECLARE exit handler for SQLEXCEPTION
    BEGIN
        ROLLBACK;   
		  get diagnostics condition 1
                @rs = RETURNED_SQLSTATE , @mt = MESSAGE_TEXT;

        SELECT  CONCAT('SQL 실행중 오류발생!! ',@mt, CHAR(10),  cond) ;
        UPDATE texecjob SET resultStat = 3, msg = 'SQL 실행중 오류발생!!', enddt = NOW() WHERE pkey = v_pkey ;
    END;


	SET @NN = 0 ;
	SET @SRC = src_code ;
	SET @DST = dst_code ;
	SET @NUM = numbyuri ;
	 
	INSERT INTO texecjob (jobkind, tdesc, tcode,  in_file, resultStat, etc, tnum ,reqnum, startdt)
	 VALUES ( 3, '전문복제작업', @DST, @SRC,  1, cond, 1, @NUM, NOW() ) ;
	
	SELECT LAST_INSERT_ID() INTO v_pkey ;
/*	
	EXECUTE IMMEDIATE @SQLT USING @SRC, @DST  ;
	if @NN > 0 then
		SELECT '이전 복사작업된 데이터가 있습니다.' ;
		UPDATE texecjob SET resultStat = 3, msg = '이전 복사작업된 데이터가 있습니다.', enddt = NOW() WHERE pkey = v_pkey ;
		leave main;
	END if ;
	UPDATE ttcppacket d, ttcppacket s SET d.rcode = 0 , d.rhead = NULL, d.errinfo = NULL ,d.slen = s.slen, d.rlen = 0, d.sdata = s.sdata, d.rdata = NULL , d.stime = s.stime, d.rtime = s.rtime, d.elapsed = 0
	WHERE d.tcode = @DST AND s.tcode = @SRC AND d.cmpid = s.cmpid ;

	IF ROW_COUNT() > 0 THEN 
		SELECT CONCAT( ROW_COUNT(), ' 건 수정되었음', CHR(13),CHR(10)) INTO v_msg_u ;
	END IF ;
*/

	if numbyuri = 0 then
	   SET @NUM = 9999999 ;
	END if ;
	SET @SQLT = CONCAT ( 
	' INSERT into ttcppacket 
	( tcode, cmpid, o_stime, stime, rtime,  elapsed, srcip, srcport, dstip, dstport, proto, method, uri, seqno, ackno, rcode,rhead, slen, rlen, sdata, rdata ,errinfo)
	SELECT ? ,cmpid, o_stime, stime, rtime,  elapsed, srcip, srcport, dstip, dstport, proto, method, uri, seqno, ackno, 0, "미수행",slen, 0, sdata, rdata, errinfo
	FROM ( SELECT ROW_NUMBER() OVER (PARTITION BY URI) rno, t.* FROM ttcppacket t WHERE TCODE = ? ', cond,
	       '  ) x 
	WHERE not exists (select 1 from ttcppacket where tcode = ? and cmpid = x.cmpid  ) and rno <= ? '  ) ;
	
	EXECUTE IMMEDIATE @SQLT USING @DST, @SRC, @DST, @NUM  ;

	SELECT CONCAT( v_msg_u, ROW_COUNT(), ' 건 복제되었음') INTO v_msg ;
	
	UPDATE texecjob SET resultStat = 2, msg = v_msg , enddt = NOW() WHERE pkey = v_pkey ;
	
	INSERT INTO thostmap ( tcode, appid, thost, tport ) 
	SELECT @DST, appid, thost, tport FROM thostmap s
	WHERE tcode = @SRC 
	  AND NOT EXISTS (SELECT 1 FROM thostmap WHERE tcode = @DST AND appid = s.appid ) ;
	
	SELECT v_msg ;
	
	COMMIT;
END//
DELIMITER ;

-- 프로시저 aqtdb.sp_insService 구조 내보내기
DELIMITER //
CREATE PROCEDURE `sp_insService`()
    COMMENT 'packet데이터로 부터 uri 가져옴'
BEGIN

INSERT INTO tservice (svcid, appid, svckor, svceng, svckind, task, manager, cumcnt )
SELECT c.* FROM 
( SELECT svcid, appid, regexp_replace(svcid,'.*/','') nn,regexp_replace(svcid,'.*/',''),
       '0', appid task ,'', COUNT(svcid) cumcnt
 FROM tsvcsum X
 GROUP BY svcid,  appid  ) c
 ON DUPLICATE KEY UPDATE cumcnt = c.cumcnt
;

END//
DELIMITER ;

-- 프로시저 aqtdb.sp_loaddata 구조 내보내기
DELIMITER //
CREATE PROCEDURE `sp_loaddata`(
	IN `p_src` VARCHAR(50),
	IN `p_dst` VARCHAR(50),
	IN `p_cond` VARCHAR(500)
)
BEGIN

DECLARE v_msg VARCHAR(100) ;

SELECT appid INTO @vappid FROM tmaster WHERE CODE = p_dst ;

SET @SQLT = CONCAT ( '
							INSERT INTO ttcppacket ( tcode, cmpid,appid,  o_stime, stime, rtime, elapsed, srcip, srcport, dstip, dstport, proto, method, 
											 uri, rcode, seqno, ackno, slen, rlen, sdata, rdata, errinfo	,rhead, headers,params	) 
							SELECT \'', p_dst,'\', t.pkey ,\'', @vappid, '\', o_stime, stime, rtime, elapsed, srcip, srcport, dstip, dstport, proto, method, 
											 uri, rcode, seqno, ackno, slen, rlen, sdata, rdata, errinfo	,rhead,headers,params FROM TLOADDATA t  WHERE '
		, if (p_src = '%' ,'true', CONCAT('TCODE = \'',p_src,'\'') ) , p_cond );
		

EXECUTE IMMEDIATE @SQLT   ;

SELECT CONCAT( format(ROW_COUNT(),0), ' 건 복제되었음:', p_dst ) INTO v_msg ;
/*	
	INSERT INTO texecjob (jobkind, tdesc, tcode,  in_file, resultStat, etc, tnum ,reqnum, startdt, enddt, msg)
	 VALUES ( 3, '전문생성작업', p_dst, p_src,  2, p_cond, 1, p_ecnt, cdate,NOW(), v_msg ) ;
*/	 
	 SELECT v_msg ;
	
END//
DELIMITER ;

-- 프로시저 aqtdb.sp_loaddata2 구조 내보내기
DELIMITER //
CREATE PROCEDURE `sp_loaddata2`(
	IN `p_src` VARCHAR(50),
	IN `p_dst` VARCHAR(50),
	IN `p_cond` VARCHAR(500),
	IN `p_ecnt` INT
)
BEGIN

DECLARE v_msg VARCHAR(100) ;
DECLARE icnt INT DEFAULT 0;
DECLARE done INT DEFAULT FALSE ;
DECLARE cdate DATETIME DEFAULT NOW();
DECLARE s_uri TYPE of tloaddata.uri DEFAULT '';


DECLARE cur1 CURSOR FOR
	SELECT uri FROM tloaddata where tcode like p_src GROUP BY uri ;
	
DECLARE cur2 CURSOR FOR 
	SELECT pkey, o_stime, rtime, elapsed, srcip, srcport, dstip, dstport, proto, method,rcode, 
			seqno, ackno, slen, rlen, sdata, rdata, errinfo,rhead, headers,params,appid
	 FROM vtloaddata t
	WHERE uri = s_uri
	  AND NOT EXISTS (SELECT 1 FROM ttcppacket WHERE tcode = p_dst AND cmpid = t.pkey)
	ORDER BY o_stime desc
	LIMIT p_ecnt ;

	
DECLARE CONTINUE HANDLER FOR NOT FOUND SET done := TRUE ;

SET @SQLT = CONCAT ( 
	'create or REPLACE VIEW VTLOADDATA AS
	  SELECT t.*,B.APPID APPID FROM TLOADDATA t , VTCASE B WHERE '
	  , CONCAT('b.TCODE = \'',p_dst,'\'')  
	  , if (p_src = '%' ,'', CONCAT('and t.TCODE = \'',p_src,'\'') ) 
	  , p_cond ) ; 

/*
	  SELECT t.*,IFNULL(B.APPID,\'\') APPID FROM TLOADDATA t LEFT JOIN tapphosts B ON (T.DSTIP = B.THOST AND (T.DSTPORT = B.tport OR B.tport = 0)) WHERE ',
	   if (p_src = '%' ,'true', CONCAT('TCODE = \'',p_src,'\'') ) , p_cond ) ; 
*/
-- SELECT @SQLT ;
EXECUTE IMMEDIATE @SQLT   ;

if (p_ecnt = 0) then set p_ecnt = 9999999;  END if ;

OPEN cur1 ;

readuri: LOOP
	FETCH cur1 INTO s_uri ;
	if done then leave readuri ; 	END if ;
	if (p_ecnt > 0 and (SELECT COUNT(1) FROM vpacket WHERE tcode = p_dst AND uri = s_uri) >= p_ecnt ) then ITERATE readuri; END if ;
	
	OPEN cur2 ;
	BEGIN 
		DECLARE vrec ROW TYPE of cur2 ;
		insloop: LOOP
			fetch cur2 INTO vrec ;
			if done then leave insloop ; END if ;
			INSERT INTO ttcppacket ( tcode, cmpid, appid, o_stime, stime, rtime, elapsed, srcip, srcport, dstip, dstport, proto, method, 
											 rcode, uri, seqno, ackno, slen, rlen, sdata, rdata, errinfo	,rhead,headers,params	)
								VALUES (p_dst, vrec.pkey, vrec.appid,  vrec.o_stime, vrec.o_stime, vrec.rtime, vrec.elapsed, vrec.srcip, vrec.srcport, 
									vrec.dstip, vrec.dstport, vrec.proto, vrec.method, vrec.rcode,
									s_uri, vrec.seqno, vrec.ackno, vrec.slen, vrec.rlen, vrec.sdata, vrec.rdata, vrec.errinfo	,vrec.rhead, vrec.headers,vrec.params	) ;
			SET icnt = icnt + 1;
		END loop ;
	END;
	close cur2;
	SET done := FALSE ;
	
END LOOP ;
		
close cur1 ;


SELECT CONCAT( format(icnt,0), ' 건 복제되었음:', p_dst ) INTO v_msg ;
/*	
	INSERT INTO texecjob (jobkind, tdesc, tcode,  in_file, resultStat, etc, tnum ,reqnum, startdt, enddt, msg)
	 VALUES ( 3, '전문생성작업', p_dst, p_src,  2, p_cond, 1, p_ecnt, cdate,NOW(), v_msg ) ;
*/	 
	 SELECT v_msg ;
	
END//
DELIMITER ;

-- 프로시저 aqtdb.sp_summary 구조 내보내기
DELIMITER //
CREATE PROCEDURE `sp_summary`(
	IN `in_tcode` VARCHAR(50)
)
    COMMENT '데이터통계수집'
BEGIN
	UPDATE tsvcsum SET avgt=0,stdv=0,tcnt=0,scnt=0,fcnt=0
	 WHERE tcode = in_tcode ;
	
	INSERT  INTO  tsvcsum ( tcode, svcid, appid, tcnt, avgt, stdv, scnt, fcnt )
		SELECT * FROM 
		(select in_tcode, t.uri svcid, appid,  count(1) tcnt, IFNULL(round(avg(t.svctime),3),0) avgt,
		         IFNULL(round(stddev(t.svctime),3),0) stdv, sum(case when t.sflag = '1' then 1 else 0 end) scnt 
		        , sum(case when t.sflag = '2' then 1 else 0 end) fcnt 
		        from   vpacket t   
		        WHERE tcode = in_tcode
		      GROUP BY  t.uri, t.appid
		      ) c
		 ON DUPLICATE KEY
		 UPDATE  tcnt = c.tcnt, avgt = c.avgt, stdv = c.stdv, scnt=c.scnt, fcnt=c.fcnt ;

	UPDATE tmaster T LEFT JOIN  (
		SELECT      tcode, sum(if(tcnt>0,1,0) ) svc_cnt
		, sum(if(fcnt>0,1,0)) fsvc_cnt
		, SUM(tcnt) data_cnt
		, sum(scnt) scnt
		, sum(fcnt) fcnt
		 from  tsvcsum 
		 WHERE TCODE = in_tcode 
		 GROUP BY TCODE
		) SUMM ON (t.code = summ.tcode)
	  SET T.svc_cnt = ifnull(summ.svc_cnt,0),
			T.fsvc_cnt = ifnull(summ.fsvc_cnt,0),
			T.data_cnt = ifnull(summ.data_cnt,0),
			T.scnt = ifnull(summ.scnt,0),
			T.fcnt = ifnull(summ.fcnt,0)
		WHERE t.code like in_tcode  ;
		
	UPDATE tlevel l, ( 
		SELECT lvl, COUNT(DISTINCT svcid ) svc_cnt, SUM(s.tcnt)  data_cnt, SUM(s.scnt) scnt
		 FROM  tsvcsum s join tmaster m ON (s.tcode = m.code)
		 WHERE lvl > '0' 
		 GROUP BY LVL  
	) s
	SET l.svc_cnt  = s.svc_cnt, l.data_cnt = s.data_cnt , l.scnt = s.scnt
	WHERE l.lvl = s.lvl ;
	
  
   COMMIT;
	
END//
DELIMITER ;

-- 프로시저 aqtdb.sp_summtask 구조 내보내기
DELIMITER //
CREATE PROCEDURE `sp_summtask`(
	IN `in_task` VARCHAR(50)
)
BEGIN

	DELETE FROM ttasksum  WHERE NOT EXISTS 
	 ( SELECT 1 FROM tsvcsum a JOIN tmaster b ON (a.tcode = b.code )  
	   WHERE ttasksum.task = a.appid AND ttasksum.lvl = m.lvl) ;
	
	INSERT INTO ttasksum ( task, lvl, svc_cnt, fsvc_cnt, data_cnt, scnt, fcnt, udate )
	 SELECT APPID, lvl, svc_cnt, fsvc_cnt, data_cnt, scnt, fcnt , NOW() FROM 
	 ( 		SELECT      s.APPID, lvl, count(distinct if(s.tcnt>0,SVCID,NULL) ) svc_cnt
		, count(distinct case when s.fcnt>0 then SVCID end ) fsvc_cnt
		, SUM(s.tcnt) data_cnt
		, SUM(s.scnt) scnt
		, SUM(s.fcnt) fcnt
		 from  tsvcsum s JOIN vtcase m  ON (s.tcode = m.tcode)
		 WHERE s.APPID like in_task
		 GROUP BY s.APPID, lvl
	 ) summ
	 ON DUPLICATE KEY 
	UPDATE svc_cnt = summ.svc_cnt,
			 fsvc_cnt = summ.fsvc_cnt,
			 data_cnt = summ.data_cnt,
			 scnt = summ.scnt,
			 fcnt = summ.fcnt,
			 udate = NOW()
		;
	COMMIT;

	SELECT ROW_COUNT() ;		
END//
DELIMITER ;

-- 테이블 aqtdb.tapphosts 구조 내보내기
CREATE TABLE IF NOT EXISTS `tapphosts` (
  `pkey` int(11) NOT NULL AUTO_INCREMENT,
  `appid` varchar(50) NOT NULL,
  `thost` varchar(50) NOT NULL,
  `tport` int(10) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`pkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='appid 별 host,port 정보 ( 데이터로드시 참고 )';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tapplication 구조 내보내기
CREATE TABLE IF NOT EXISTS `tapplication` (
  `appid` varchar(50) NOT NULL,
  `appnm` varchar(60) DEFAULT NULL,
  `manager` varchar(50) DEFAULT NULL COMMENT '담당자',
  `hostIp` varchar(50) DEFAULT '',
  `hostPort` int(11) DEFAULT 0,
  `gubun` tinyint(4) DEFAULT 0,
  `scnt` int(10) unsigned DEFAULT 0 COMMENT '대상서비스수',
  `CRT_ID` varchar(50) NOT NULL DEFAULT '' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT current_timestamp() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT '' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp() COMMENT '수정일자',
  PRIMARY KEY (`appid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='테스트대상 application';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.taqtprog 구조 내보내기
CREATE TABLE IF NOT EXISTS `taqtprog` (
  `progno` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `pgb` char(1) DEFAULT NULL COMMENT '1. 테스트 시작 전 2.개별송신전 3.개별송신후  4.테스트 완료후',
  `pgkind` tinyint(1) unsigned DEFAULT NULL COMMENT '1.JS  2. c',
  `nm` varchar(50) DEFAULT NULL COMMENT '프로그램명',
  `src` longtext DEFAULT NULL COMMENT '소스내용',
  PRIMARY KEY (`progno`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='테스트 전후 수행하는 프로세스 정의';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.taqtuser 구조 내보내기
CREATE TABLE IF NOT EXISTS `taqtuser` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `Host` varchar(50) NOT NULL,
  `usrid` varchar(50) NOT NULL,
  `usrdesc` varchar(100) NOT NULL COMMENT '사용자설명',
  `pass1` varchar(50) NOT NULL DEFAULT password('aqtuser'),
  `admin` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '0.조회만 1.테스트수행 2.테스트관리자 ',
  `apps` varchar(100) NOT NULL DEFAULT '',
  `lastin` datetime NOT NULL DEFAULT current_timestamp(),
  `lcnt` int(11) NOT NULL DEFAULT 0,
  `regdt` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`pkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tconfig 구조 내보내기
CREATE TABLE IF NOT EXISTS `tconfig` (
  `id` int(11) NOT NULL DEFAULT 1,
  `pass1` varchar(50) DEFAULT NULL COMMENT '테스트admin passwd',
  `TCODE` varchar(20) DEFAULT NULL,
  `encval` varchar(20) DEFAULT NULL COMMENT 'default encoding',
  `proto` char(1) DEFAULT '0',
  `diffc` varchar(200) DEFAULT 'AND (a.rcode <> b.rcode or a.rcode > 399 or b.rcode > 399)',
  `pjtnm` varchar(200) DEFAULT NULL,
  `compr` char(1) DEFAULT '0',
  `COL1` varchar(50) DEFAULT NULL,
  `COL2` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.texecing 구조 내보내기
CREATE TABLE IF NOT EXISTS `texecing` (
  `pkey` int(10) unsigned NOT NULL COMMENT 'texecjob id',
  `tcnt` int(10) unsigned DEFAULT 0 COMMENT '총건수',
  `ccnt` int(10) unsigned DEFAULT 0 COMMENT '처리건수',
  `ecnt` int(10) unsigned DEFAULT 0 COMMENT '오류건수',
  `qcnt` int(10) unsigned DEFAULT 0,
  `pidv` int(10) unsigned DEFAULT 0 COMMENT '작업pid',
  `elaps` double(15,3) unsigned DEFAULT 0.000 COMMENT '경과시간(초)',
  `reqkill` char(1) DEFAULT '' COMMENT '"1".작업중지요청 ',
  `udate` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`pkey`)
) ENGINE=MEMORY DEFAULT CHARSET=utf8;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.texecjob 구조 내보내기
CREATE TABLE IF NOT EXISTS `texecjob` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'job id',
  `ppkey` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '선행 id',
  `jobkind` smallint(5) unsigned NOT NULL DEFAULT 9 COMMENT '1.패킷파일import 2.실시간수집 8.실시간수행 9.테스트수행',
  `tcode` varchar(50) NOT NULL DEFAULT '',
  `tdesc` varchar(80) NOT NULL DEFAULT '' COMMENT '테스트설명',
  `tnum` smallint(5) unsigned NOT NULL DEFAULT 10 COMMENT '쓰레드 수',
  `dbskip` char(1) NOT NULL DEFAULT '0' COMMENT '1. dbupdate skip',
  `etc` varchar(2500) NOT NULL DEFAULT '' COMMENT '기타 선택조건',
  `in_file` varchar(100) NOT NULL DEFAULT '' COMMENT '입력파일 or src Tcode',
  `limits` varchar(30) NOT NULL DEFAULT '' COMMENT '처리건수 ( 예: 1,10 )',
  `cmdl` varchar(256) NOT NULL DEFAULT '' COMMENT '수행명령',
  `tuser` varchar(50) NOT NULL DEFAULT '',
  `tdir` varchar(50) NOT NULL DEFAULT '',
  `tenv` varchar(50) NOT NULL DEFAULT '',
  `thost` varchar(50) NOT NULL DEFAULT '',
  `tport` int(10) unsigned NOT NULL DEFAULT 0,
  `reqstartDt` datetime NOT NULL DEFAULT current_timestamp() COMMENT '작업시작요청일시',
  `exectype` smallint(5) unsigned NOT NULL DEFAULT 0 COMMENT '0.즉시실행  1.송신시간에 맞추어',
  `resultstat` smallint(5) unsigned NOT NULL DEFAULT 0 COMMENT '0. 작성중(등록) 1.실행대기 2.수행중  3.실행오류  9.수행완료',
  `reqnum` float(10,3) unsigned NOT NULL DEFAULT 0.000 COMMENT '(송신간격 or uri별건수)',
  `repnum` int(10) unsigned NOT NULL DEFAULT 1 COMMENT '반복횟수',
  `tcnt` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '대상건수',
  `ccnt` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '처리건수',
  `ecnt` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '오류건수',
  `startDt` datetime DEFAULT NULL COMMENT '작업시작시간',
  `endDt` datetime DEFAULT NULL COMMENT '작업종료시간',
  `msg` mediumtext DEFAULT '' COMMENT '작업메세지',
  `jdata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT '패킷캡쳐에 사용될 정보' CHECK (json_valid(`jdata`)),
  PRIMARY KEY (`pkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='테스트작업요청\r\njobkind :\r\n1.패킷파일import 2.실시간수집 8.실시간수행 9.테스트수행';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.texecjson 구조 내보내기
CREATE TABLE IF NOT EXISTS `texecjson` (
  `pkey` int(11) NOT NULL COMMENT 'texecjob id',
  `jdata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`jdata`)),
  PRIMARY KEY (`pkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.texecprog 구조 내보내기
CREATE TABLE IF NOT EXISTS `texecprog` (
  `pkey` int(10) unsigned NOT NULL COMMENT 'texecjob id',
  `progno` int(10) unsigned NOT NULL COMMENT '적용프로그램 id',
  PRIMARY KEY (`pkey`,`progno`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='작업시 적용될 프로그램 정의';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.thostmap 구조 내보내기
CREATE TABLE IF NOT EXISTS `thostmap` (
  `tcode` varchar(50) NOT NULL DEFAULT '',
  `appid` varchar(50) NOT NULL DEFAULT '',
  `thost` varchar(50) DEFAULT NULL,
  `tport` int(11) unsigned DEFAULT NULL,
  PRIMARY KEY (`tcode`,`appid`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='테스트 수행시 대상 host,port 를 정의';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tinputdata 구조 내보내기
CREATE TABLE IF NOT EXISTS `tinputdata` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `appid` varchar(50) NOT NULL DEFAULT '',
  `sq` int(10) unsigned NOT NULL DEFAULT 0,
  `stime` datetime(6) NOT NULL COMMENT '송신시간',
  `rtime` datetime(6) NOT NULL COMMENT '수신시간',
  `svctime` double(22,3) GENERATED ALWAYS AS (time_to_sec(timediff(`rtime`,`stime`))) VIRTUAL,
  `elapsed` double(22,3) NOT NULL DEFAULT time_to_sec(timediff(`rtime`,`stime`)) COMMENT '소요시간',
  `srcip` varchar(30) DEFAULT NULL COMMENT '소스ip',
  `srcport` int(10) unsigned DEFAULT NULL COMMENT '소스port',
  `dstip` varchar(30) DEFAULT NULL COMMENT '목적지ip',
  `dstport` int(10) unsigned DEFAULT NULL COMMENT '목적지port',
  `proto` char(1) DEFAULT '0' COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"',
  `method` varchar(20) DEFAULT NULL COMMENT 'method',
  `uri` varchar(512) DEFAULT NULL,
  `slen` int(10) unsigned DEFAULT NULL COMMENT '송신데이터길이',
  `params` varchar(1000) DEFAULT NULL COMMENT 'http 일경우 query string',
  `headers` varchar(5000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'http 일 경우 추가헤더',
  `sdata` mediumblob DEFAULT NULL COMMENT '송신데이터',
  `cdate` datetime(6) DEFAULT current_timestamp(6) COMMENT '생성일시',
  PRIMARY KEY (`pkey`),
  KEY `appid_sq` (`appid`,`sq`),
  KEY `appid_uri` (`appid`,`uri`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 ROW_FORMAT=COMPRESSED;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tlevel 구조 내보내기
CREATE TABLE IF NOT EXISTS `tlevel` (
  `lvl` char(1) NOT NULL DEFAULT '0',
  `lvl_nm` varchar(50) NOT NULL DEFAULT '',
  `svc_cnt` int(10) unsigned NOT NULL DEFAULT 0,
  `data_cnt` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '테스트수행건수',
  `scnt` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '성공건수'
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='테스트 level 단위, 통합, 실시간 ';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tloaddata 구조 내보내기
CREATE TABLE IF NOT EXISTS `tloaddata` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `tcode` varchar(50) CHARACTER SET utf8 NOT NULL,
  `o_stime` datetime(6) NOT NULL COMMENT 'org 송신시간',
  `stime` datetime(6) NOT NULL COMMENT '송신시간',
  `rtime` datetime(6) NOT NULL COMMENT '수신시간',
  `elapsed` double(22,3) NOT NULL DEFAULT time_to_sec(timediff(`rtime`,`stime`)) COMMENT '소요시간',
  `svctime` double(22,3) GENERATED ALWAYS AS (time_to_sec(timediff(`rtime`,`stime`))) VIRTUAL,
  `srcip` varchar(30) CHARACTER SET utf8 DEFAULT NULL COMMENT '소스ip',
  `srcport` int(10) unsigned DEFAULT NULL COMMENT '소스port',
  `dstip` varchar(30) CHARACTER SET utf8 DEFAULT NULL COMMENT '목적지ip',
  `dstport` int(10) unsigned DEFAULT NULL COMMENT '목적지port',
  `proto` char(1) CHARACTER SET utf8 DEFAULT '0' COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"',
  `method` varchar(20) CHARACTER SET utf8 DEFAULT NULL COMMENT 'method',
  `uri` varchar(512) CHARACTER SET utf8 DEFAULT NULL,
  `seqno` int(10) unsigned DEFAULT NULL,
  `ackno` int(10) unsigned DEFAULT NULL,
  `rcode` int(10) unsigned DEFAULT 0 COMMENT 'return code',
  `sflag` char(1) CHARACTER SET utf8 GENERATED ALWAYS AS (if(`rcode` > 399,'2',if(`rcode` = 0,'0','1'))) VIRTUAL,
  `rhead` varchar(8192) DEFAULT NULL COMMENT 'response header',
  `params` varchar(2000) DEFAULT NULL,
  `headers` varchar(5000) DEFAULT NULL,
  `errinfo` varchar(200) DEFAULT NULL,
  `slen` int(10) unsigned DEFAULT NULL COMMENT '송신데이터길이',
  `rlen` int(10) unsigned DEFAULT NULL COMMENT '수신데이터길이',
  `sdata` mediumblob DEFAULT NULL COMMENT '송신데이터',
  `rdata` mediumblob DEFAULT NULL COMMENT '수신데이터',
  `cdate` datetime(6) DEFAULT current_timestamp(6) COMMENT '생성일시',
  PRIMARY KEY (`pkey`) USING BTREE,
  KEY `tcode` (`tcode`,`o_stime`) USING BTREE,
  KEY `uri` (`uri`,`o_stime`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=COMPRESSED;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tmaster 구조 내보내기
CREATE TABLE IF NOT EXISTS `tmaster` (
  `code` varchar(20) NOT NULL,
  `type` char(1) DEFAULT '0' COMMENT '0.배치테스트 1.실시간',
  `lvl` char(1) DEFAULT '0' COMMENT '0.ORIGIN 1.단위  2.통합테스트 3.정합성',
  `desc1` varchar(50) DEFAULT NULL,
  `cmpCode` varchar(20) DEFAULT NULL COMMENT '주비교테스트',
  `tdate` date DEFAULT current_timestamp() COMMENT '테스트시작일',
  `endDate` date DEFAULT NULL COMMENT '테스트종료일',
  `tdir` varchar(80) DEFAULT NULL,
  `tuser` varchar(20) DEFAULT NULL,
  `appid` varchar(50) DEFAULT '',
  `thost` varchar(50) DEFAULT NULL,
  `tport` int(10) unsigned NOT NULL DEFAULT 0,
  `tenv` varchar(100) DEFAULT NULL COMMENT 'encoding',
  `pro` char(1) DEFAULT '0' COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"',
  `svc_cnt` int(10) unsigned DEFAULT 0,
  `fsvc_cnt` int(10) unsigned DEFAULT 0,
  `data_cnt` int(10) unsigned DEFAULT 0,
  `scnt` int(10) unsigned DEFAULT 0,
  `fcnt` int(10) unsigned DEFAULT 0,
  `sgb` char(1) DEFAULT '0' COMMENT '1.testcase',
  `TC_WRITER` varchar(50) DEFAULT '' COMMENT '작성자',
  `TC_BUSMGR` varchar(50) DEFAULT '' COMMENT '담당자',
  `TC_WRTDT` datetime DEFAULT current_timestamp() COMMENT '작성일자',
  `TC_ITMGR` varchar(50) DEFAULT NULL COMMENT 'IT담당자',
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='테스트 기본정보';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tmocksvr 구조 내보내기
CREATE TABLE IF NOT EXISTS `tmocksvr` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `svrnm` varchar(50) NOT NULL,
  `svrkind` tinyint(1) unsigned NOT NULL DEFAULT 0 COMMENT '0.tcp 1.http 2.오픈뱅킹',
  `status` tinyint(4) unsigned NOT NULL DEFAULT 0 COMMENT '0.정지, 1.대기,2.실핼중 3.오류',
  `procid` int(10) unsigned NOT NULL DEFAULT 0 COMMENT '실행중 pid',
  `reqstop` tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT '1. 작업중지요청',
  `portno` smallint(6) unsigned NOT NULL DEFAULT 0 COMMENT '대기 port',
  `allowip` varchar(20) NOT NULL DEFAULT '' COMMENT ',로 분리 지정(빈칸이면 모두허용)',
  `srcnm` varchar(80) NOT NULL DEFAULT '' COMMENT '서버소스',
  PRIMARY KEY (`pkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='테스트를 위한 모의서버를 설정, 시작/종료 처리한다';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tmocksvrlog 구조 내보내기
CREATE TABLE IF NOT EXISTS `tmocksvrlog` (
  `pkey` int(11) NOT NULL,
  `logs` text DEFAULT '',
  PRIMARY KEY (`pkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='모의서버 로그';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tprogress 구조 내보내기
CREATE TABLE IF NOT EXISTS `tprogress` (
  `pkey` int(11) NOT NULL AUTO_INCREMENT,
  `appid` varchar(50) NOT NULL COMMENT '업무코드',
  `pgid` varchar(50) NOT NULL COMMENT '프로그램id',
  `mngr` varchar(50) NOT NULL DEFAULT '' COMMENT '담당자',
  `trcode` varchar(50) DEFAULT '' COMMENT '거래코드',
  `udate` date DEFAULT current_timestamp() COMMENT '신규/변경일',
  `transdt` date DEFAULT NULL COMMENT '전환완료일',
  `transStatus` tinyint(4) DEFAULT 0 COMMENT '전환상태 (0.준비 8.전환오류 9.전환완료)',
  `testdt` date DEFAULT NULL COMMENT '테스트일자',
  `teststatus` tinyint(4) DEFAULT 0 COMMENT '테스트상태(0.준비 8.오류 9.테스트완료',
  PRIMARY KEY (`pkey`),
  UNIQUE KEY `appid_pgid` (`appid`,`pgid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='진행현황';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tpromst 구조 내보내기
CREATE TABLE IF NOT EXISTS `tpromst` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'pkey',
  `appid` varchar(50) NOT NULL COMMENT '업무구분',
  `pgid` varchar(50) NOT NULL COMMENT '프로그램id',
  `svcid` varchar(50) NOT NULL DEFAULT '' COMMENT '서비스id',
  `desc` varchar(50) DEFAULT NULL COMMENT '프로그램설명',
  `unuse` tinyint(4) DEFAULT NULL COMMENT '미사용여부',
  `manager` varchar(50) DEFAULT NULL COMMENT '담당자',
  `buildnm` varchar(50) DEFAULT NULL COMMENT '빌드파일명',
  `trcode` varchar(50) DEFAULT NULL COMMENT '대표거래코드',
  PRIMARY KEY (`pkey`),
  UNIQUE KEY `appid_pgid` (`appid`,`pgid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='프로그램/서비스';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tprostat 구조 내보내기
CREATE TABLE IF NOT EXISTS `tprostat` (
  `pkey` int(10) unsigned NOT NULL COMMENT 'tpromst의 pkey',
  `loadt` char(8) NOT NULL DEFAULT '' COMMENT '신규/변경일',
  `unuse` tinyint(4) DEFAULT 0 COMMENT '미사용여부 1.미사용',
  `transdt` date DEFAULT NULL COMMENT '전환일(소스마이그레이션)',
  `buildt` date DEFAULT NULL COMMENT '컴파일/빌드일',
  `utestdt` date DEFAULT NULL COMMENT '단위테스트(기능점검)일',
  PRIMARY KEY (`pkey`,`loadt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='프로그램/서비스 테스트 현황';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tprosvc 구조 내보내기
CREATE TABLE IF NOT EXISTS `tprosvc` (
  `pkey` int(10) unsigned NOT NULL COMMENT 'pkey(tpromst)',
  `svcid` varchar(50) NOT NULL DEFAULT '' COMMENT '서비스id',
  PRIMARY KEY (`pkey`,`svcid`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='프로그램(공통)/서비스매핑';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.trequest 구조 내보내기
CREATE TABLE IF NOT EXISTS `trequest` (
  `pkey` int(10) unsigned NOT NULL,
  `cmpid` int(10) unsigned NOT NULL,
  `tcode` varchar(50) NOT NULL DEFAULT '',
  `uuid` varchar(512) DEFAULT NULL,
  `reqUser` varchar(50) NOT NULL DEFAULT '' COMMENT '요청자',
  `reqDt` timestamp NULL DEFAULT current_timestamp() COMMENT '요청일시',
  PRIMARY KEY (`pkey`)
) ENGINE=MEMORY DEFAULT CHARSET=utf8 COMMENT='tr재전송요청';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tservice 구조 내보내기
CREATE TABLE IF NOT EXISTS `tservice` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `svcid` varchar(256) NOT NULL COMMENT '서비스id or uri',
  `appid` varchar(50) NOT NULL DEFAULT '',
  `svckor` varchar(200) DEFAULT NULL COMMENT '한글서비스명',
  `svceng` varchar(200) DEFAULT NULL COMMENT '영문서비스명',
  `svckind` char(1) DEFAULT NULL COMMENT '서비스종류',
  `task` varchar(50) DEFAULT NULL COMMENT '업무명',
  `manager` varchar(50) DEFAULT NULL COMMENT '담당자',
  `cumcnt` int(10) unsigned DEFAULT 0 COMMENT '누적건수',
  `CRT_ID` varchar(50) NOT NULL DEFAULT '' COMMENT '생성자 ID',
  `CRT_DT` datetime NOT NULL DEFAULT current_timestamp() COMMENT '생성일자',
  `UDT_ID` varchar(50) DEFAULT '' COMMENT '수정자 ID',
  `UDT_DT` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp() COMMENT '수정일자',
  PRIMARY KEY (`pkey`) USING BTREE,
  UNIQUE KEY `svcapp` (`svcid`,`appid`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='서비스 id / name';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.tsvcsum 구조 내보내기
CREATE TABLE IF NOT EXISTS `tsvcsum` (
  `tcode` varchar(50) NOT NULL,
  `svcid` varchar(256) NOT NULL,
  `appid` varchar(50) NOT NULL,
  `tcnt` int(10) unsigned DEFAULT 0 COMMENT '총건수',
  `maxt` double(22,3) unsigned DEFAULT 0.000 COMMENT 'max응답',
  `mint` double(22,3) unsigned DEFAULT 0.000 COMMENT 'min응답',
  `avgt` double(22,3) unsigned DEFAULT 0.000 COMMENT '평균응답',
  `stdv` double(22,3) unsigned DEFAULT 0.000 COMMENT '표준편차',
  `elaps` double(22,3) unsigned DEFAULT 0.000 COMMENT '소요시간',
  `scnt` int(10) unsigned DEFAULT 0 COMMENT '성공건수',
  `fcnt` int(10) unsigned DEFAULT 0 COMMENT '실패건수',
  `o_avgt` double(22,3) unsigned DEFAULT 0.000,
  `o_stdv` double(22,3) unsigned DEFAULT 0.000,
  `o_scnt` int(10) unsigned DEFAULT 0,
  `o_fcnt` int(10) unsigned DEFAULT 0,
  PRIMARY KEY (`tcode`,`svcid`,`appid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='tid+서비스id+업무id 별 집계';

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.ttasksum 구조 내보내기
CREATE TABLE IF NOT EXISTS `ttasksum` (
  `task` varchar(50) NOT NULL,
  `lvl` char(1) NOT NULL DEFAULT '0' COMMENT '0.ORIGIN 1.단위  2.통합테스트',
  `svc_cnt` int(10) unsigned DEFAULT 0,
  `fsvc_cnt` int(10) unsigned DEFAULT 0,
  `data_cnt` int(10) unsigned DEFAULT 0,
  `scnt` int(10) unsigned DEFAULT 0,
  `fcnt` int(10) unsigned DEFAULT 0,
  `udate` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`task`,`lvl`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 테이블 aqtdb.ttcppacket 구조 내보내기
CREATE TABLE IF NOT EXISTS `ttcppacket` (
  `pkey` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `cmpid` int(10) unsigned NOT NULL DEFAULT 0,
  `tcode` varchar(50) CHARACTER SET utf8 NOT NULL,
  `appid` varchar(50) CHARACTER SET utf8 NOT NULL DEFAULT '',
  `o_stime` datetime(6) NOT NULL COMMENT 'org 송신시간',
  `stime` datetime(6) NOT NULL COMMENT '송신시간',
  `rtime` datetime(6) NOT NULL COMMENT '수신시간',
  `svctime` double(22,3) GENERATED ALWAYS AS (time_to_sec(timediff(`rtime`,`stime`))) VIRTUAL,
  `elapsed` double(22,3) NOT NULL DEFAULT time_to_sec(timediff(`rtime`,`stime`)) COMMENT '소요시간',
  `srcip` varchar(30) CHARACTER SET utf8 DEFAULT NULL COMMENT '소스ip',
  `srcport` int(10) unsigned DEFAULT NULL COMMENT '소스port',
  `o_dstip` varchar(30) CHARACTER SET utf8 DEFAULT NULL COMMENT '목적지ip',
  `dstip` varchar(30) CHARACTER SET utf8 DEFAULT NULL COMMENT '목적지ip',
  `o_dstport` int(10) unsigned DEFAULT NULL COMMENT '목적지port',
  `dstport` int(10) unsigned DEFAULT NULL COMMENT '목적지port',
  `proto` char(1) CHARACTER SET utf8 DEFAULT '0' COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"',
  `origin` char(1) DEFAULT '0' COMMENT '''0'':로그에서자동생성(tloaddata) ''1'':수작업 ',
  `method` varchar(20) CHARACTER SET utf8 DEFAULT NULL COMMENT 'method',
  `uri` varchar(512) CHARACTER SET utf8 DEFAULT NULL,
  `seqno` int(10) unsigned DEFAULT NULL,
  `ackno` int(10) unsigned DEFAULT NULL,
  `rcode` int(10) unsigned DEFAULT 0 COMMENT 'return code',
  `sflag` char(1) GENERATED ALWAYS AS (if(`rcode` > 399,'2',if(`rcode` > 0,'1','0'))) VIRTUAL,
  `rhead` varchar(8192) DEFAULT NULL COMMENT 'response header',
  `errinfo` varchar(200) DEFAULT NULL,
  `slen` int(10) unsigned DEFAULT NULL COMMENT '송신데이터길이',
  `rlen` int(10) unsigned DEFAULT NULL COMMENT '수신데이터길이',
  `params` varchar(2000) DEFAULT NULL,
  `headers` varchar(5000) DEFAULT NULL,
  `sdata` mediumblob DEFAULT NULL COMMENT '송신데이터',
  `rdata` mediumblob DEFAULT NULL COMMENT '수신데이터',
  `cdate` datetime(6) DEFAULT current_timestamp(6) COMMENT '생성일시',
  `col1` varchar(100) GENERATED ALWAYS AS (cast('칼럼1' as char(20) charset utf8mb4)) VIRTUAL,
  `col2` varchar(100) CHARACTER SET utf8 GENERATED ALWAYS AS (cast('ttt' as char(100) charset utf8mb4)) VIRTUAL,
  PRIMARY KEY (`pkey`),
  KEY `cmpid` (`cmpid`),
  KEY `tcode` (`tcode`,`o_stime`) USING BTREE,
  KEY `codesvc` (`tcode`,`uri`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=COMPRESSED;

-- 내보낼 데이터가 선택되어 있지 않습니다.

-- 함수 aqtdb.uf_getapp 구조 내보내기
DELIMITER //
CREATE FUNCTION `uf_getapp`(`in_ip` VARCHAR(50),
	`in_port` INT
) RETURNS varchar(50) CHARSET utf8
BEGIN

	DECLARE V_APPID VARCHAR(50) ;
	
	SET V_APPID = '';
	
	SELECT APPID INTO V_APPID FROM tapphosts WHERE THOST = in_ip AND ( tport = in_port OR tport = 0 ) ;
	
	RETURN V_APPID ;
	
END//
DELIMITER ;

-- 뷰 aqtdb.vpacket 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `vpacket` (
	`pkey` INT(10) UNSIGNED NOT NULL,
	`cmpid` INT(10) UNSIGNED NOT NULL,
	`tcode` VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	`appid` VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	`o_stime` DATETIME(6) NOT NULL COMMENT 'org 송신시간',
	`stime` DATETIME(6) NOT NULL COMMENT '송신시간',
	`rtime` DATETIME(6) NOT NULL COMMENT '수신시간',
	`svctime` DOUBLE(22,3) NULL,
	`elapsed` DOUBLE(22,3) NOT NULL COMMENT '소요시간',
	`srcip` VARCHAR(30) NULL COMMENT '소스ip' COLLATE 'utf8_general_ci',
	`srcport` INT(10) UNSIGNED NULL COMMENT '소스port',
	`o_dstip` VARCHAR(30) NULL COMMENT '목적지ip' COLLATE 'utf8_general_ci',
	`dstip` VARCHAR(30) NULL COMMENT '목적지ip' COLLATE 'utf8_general_ci',
	`o_dstport` INT(10) UNSIGNED NULL COMMENT '목적지port',
	`dstport` INT(10) UNSIGNED NULL COMMENT '목적지port',
	`proto` CHAR(1) NULL COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"' COLLATE 'utf8_general_ci',
	`origin` CHAR(1) NULL COMMENT '\'0\':로그에서자동생성(tloaddata) \'1\':수작업 ' COLLATE 'utf8mb4_general_ci',
	`method` VARCHAR(20) NULL COMMENT 'method' COLLATE 'utf8_general_ci',
	`uri` VARCHAR(512) NULL COLLATE 'utf8_general_ci',
	`seqno` INT(10) UNSIGNED NULL,
	`ackno` INT(10) UNSIGNED NULL,
	`rcode` INT(10) UNSIGNED NULL COMMENT 'return code',
	`sflag` CHAR(1) NULL COLLATE 'utf8mb4_general_ci',
	`rhead` VARCHAR(8192) NULL COMMENT 'response header' COLLATE 'utf8mb4_general_ci',
	`errinfo` VARCHAR(200) NULL COLLATE 'utf8mb4_general_ci',
	`slen` INT(10) UNSIGNED NULL COMMENT '송신데이터길이',
	`rlen` INT(10) UNSIGNED NULL COMMENT '수신데이터길이',
	`params` VARCHAR(2000) NULL COLLATE 'utf8mb4_general_ci',
	`headers` VARCHAR(5000) NULL COLLATE 'utf8mb4_general_ci',
	`sdata` MEDIUMBLOB NULL COMMENT '송신데이터',
	`rdata` MEDIUMBLOB NULL COMMENT '수신데이터',
	`cdate` DATETIME(6) NULL COMMENT '생성일시',
	`col1` VARCHAR(100) NULL COLLATE 'utf8mb4_general_ci',
	`col2` VARCHAR(100) NULL COLLATE 'utf8_general_ci',
	`msgid` INT(1) NOT NULL
) ENGINE=MyISAM;

-- 뷰 aqtdb.vtcase 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `vtcase` (
	`tcode` VARCHAR(20) NOT NULL COLLATE 'utf8mb4_general_ci',
	`type` CHAR(1) NULL COMMENT '0.배치테스트 1.실시간' COLLATE 'utf8mb4_general_ci',
	`lvl` CHAR(1) NULL COMMENT '0.ORIGIN 1.단위  2.통합테스트 3.정합성' COLLATE 'utf8mb4_general_ci',
	`desc1` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`tdate` DATE NULL COMMENT '테스트시작일',
	`endDate` DATE NULL COMMENT '테스트종료일',
	`tdir` VARCHAR(80) NULL COLLATE 'utf8mb4_general_ci',
	`tuser` VARCHAR(20) NULL COLLATE 'utf8mb4_general_ci',
	`appid` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`thost` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`tport` INT(10) UNSIGNED NOT NULL,
	`encval` VARCHAR(100) NULL COMMENT 'encoding' COLLATE 'utf8mb4_general_ci',
	`pro` CHAR(1) NULL COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"' COLLATE 'utf8mb4_general_ci',
	`svc_cnt` INT(10) UNSIGNED NULL,
	`fsvc_cnt` INT(10) UNSIGNED NULL,
	`data_cnt` INT(10) UNSIGNED NULL,
	`scnt` INT(10) UNSIGNED NULL,
	`fcnt` INT(10) UNSIGNED NULL
) ENGINE=MyISAM;

-- 뷰 aqtdb.vtcppacket 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `vtcppacket` (
	`pkey` INT(10) UNSIGNED NOT NULL,
	`cmpid` INT(10) UNSIGNED NOT NULL,
	`tcode` VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	`appid` VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	`o_stime` DATETIME(6) NOT NULL COMMENT 'org 송신시간',
	`stime` DATETIME(6) NOT NULL COMMENT '송신시간',
	`rtime` DATETIME(6) NOT NULL COMMENT '수신시간',
	`svctime` DOUBLE(22,3) NULL,
	`elapsed` DOUBLE(22,3) NOT NULL COMMENT '소요시간',
	`srcip` VARCHAR(30) NULL COMMENT '소스ip' COLLATE 'utf8_general_ci',
	`srcport` INT(10) UNSIGNED NULL COMMENT '소스port',
	`o_dstip` VARCHAR(30) NULL COMMENT '목적지ip' COLLATE 'utf8_general_ci',
	`dstip` VARCHAR(30) NULL COMMENT '목적지ip' COLLATE 'utf8_general_ci',
	`o_dstport` INT(10) UNSIGNED NULL COMMENT '목적지port',
	`dstport` INT(10) UNSIGNED NULL COMMENT '목적지port',
	`proto` CHAR(1) NULL COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"' COLLATE 'utf8_general_ci',
	`method` VARCHAR(20) NULL COMMENT 'method' COLLATE 'utf8_general_ci',
	`uri` VARCHAR(512) NULL COLLATE 'utf8_general_ci',
	`seqno` INT(10) UNSIGNED NULL,
	`ackno` INT(10) UNSIGNED NULL,
	`rcode` INT(10) UNSIGNED NULL COMMENT 'return code',
	`sflag` CHAR(1) NULL COLLATE 'utf8mb4_general_ci',
	`rhead` VARCHAR(8192) NULL COMMENT 'response header' COLLATE 'utf8mb4_general_ci',
	`errinfo` VARCHAR(200) NULL COLLATE 'utf8mb4_general_ci',
	`slen` INT(10) UNSIGNED NULL COMMENT '송신데이터길이',
	`rlen` INT(10) UNSIGNED NULL COMMENT '수신데이터길이',
	`params` VARCHAR(2000) NULL COLLATE 'utf8mb4_general_ci',
	`headers` VARCHAR(5000) NULL COLLATE 'utf8mb4_general_ci',
	`sdata` MEDIUMBLOB NULL COMMENT '송신데이터',
	`rdata` MEDIUMBLOB NULL COMMENT '수신데이터',
	`cdate` DATETIME(6) NULL COMMENT '생성일시',
	`col1` VARCHAR(100) NULL COLLATE 'utf8mb4_general_ci',
	`col2` VARCHAR(100) NULL COLLATE 'utf8_general_ci',
	`msgid` INT(1) NOT NULL,
	`type` CHAR(1) NULL COMMENT '0.배치테스트 1.실시간' COLLATE 'utf8mb4_general_ci',
	`lvl` CHAR(1) NULL COMMENT '0.ORIGIN 1.단위  2.통합테스트 3.정합성' COLLATE 'utf8mb4_general_ci',
	`desc1` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`tdate` DATE NULL COMMENT '테스트시작일',
	`endDate` DATE NULL COMMENT '테스트종료일',
	`tdir` VARCHAR(80) NULL COLLATE 'utf8mb4_general_ci',
	`tuser` VARCHAR(20) NULL COLLATE 'utf8mb4_general_ci',
	`thost` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`tport` INT(10) UNSIGNED NOT NULL,
	`encval` VARCHAR(100) NULL COMMENT 'encoding' COLLATE 'utf8mb4_general_ci',
	`pro` CHAR(1) NULL COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"' COLLATE 'utf8mb4_general_ci',
	`svc_cnt` INT(10) UNSIGNED NULL,
	`fsvc_cnt` INT(10) UNSIGNED NULL,
	`data_cnt` INT(10) UNSIGNED NULL,
	`scnt` INT(10) UNSIGNED NULL,
	`fcnt` INT(10) UNSIGNED NULL
) ENGINE=MyISAM;

-- 뷰 aqtdb.vtloaddata 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `vtloaddata` (
	`pkey` INT(10) UNSIGNED NOT NULL,
	`tcode` VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	`o_stime` DATETIME(6) NOT NULL COMMENT 'org 송신시간',
	`stime` DATETIME(6) NOT NULL COMMENT '송신시간',
	`rtime` DATETIME(6) NOT NULL COMMENT '수신시간',
	`elapsed` DOUBLE(22,3) NOT NULL COMMENT '소요시간',
	`svctime` DOUBLE(22,3) NULL,
	`srcip` VARCHAR(30) NULL COMMENT '소스ip' COLLATE 'utf8_general_ci',
	`srcport` INT(10) UNSIGNED NULL COMMENT '소스port',
	`dstip` VARCHAR(30) NULL COMMENT '목적지ip' COLLATE 'utf8_general_ci',
	`dstport` INT(10) UNSIGNED NULL COMMENT '목적지port',
	`proto` CHAR(1) NULL COMMENT '0:"tcp",1:"http",2:"udp",3:"tmax"' COLLATE 'utf8_general_ci',
	`method` VARCHAR(20) NULL COMMENT 'method' COLLATE 'utf8_general_ci',
	`uri` VARCHAR(512) NULL COLLATE 'utf8_general_ci',
	`seqno` INT(10) UNSIGNED NULL,
	`ackno` INT(10) UNSIGNED NULL,
	`rcode` INT(10) UNSIGNED NULL COMMENT 'return code',
	`sflag` CHAR(1) NULL COLLATE 'utf8_general_ci',
	`rhead` VARCHAR(8192) NULL COMMENT 'response header' COLLATE 'utf8mb4_general_ci',
	`params` VARCHAR(2000) NULL COLLATE 'utf8mb4_general_ci',
	`headers` VARCHAR(5000) NULL COLLATE 'utf8mb4_general_ci',
	`errinfo` VARCHAR(200) NULL COLLATE 'utf8mb4_general_ci',
	`slen` INT(10) UNSIGNED NULL COMMENT '송신데이터길이',
	`rlen` INT(10) UNSIGNED NULL COMMENT '수신데이터길이',
	`sdata` MEDIUMBLOB NULL COMMENT '송신데이터',
	`rdata` MEDIUMBLOB NULL COMMENT '수신데이터',
	`cdate` DATETIME(6) NULL COMMENT '생성일시',
	`APPID` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci'
) ENGINE=MyISAM;

-- 뷰 aqtdb.vtrxdetail 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `vtrxdetail` (
	`pkey` INT(1) NOT NULL,
	`tcode` VARCHAR(20) NOT NULL COLLATE 'utf8mb4_general_ci',
	`svcid` VARCHAR(60) NOT NULL COLLATE 'utf8mb4_general_ci',
	`scrno` VARCHAR(60) NOT NULL COLLATE 'utf8mb4_general_ci',
	`svckor` VARCHAR(60) NOT NULL COLLATE 'utf8mb4_general_ci',
	`tcnt` INT(1) NOT NULL,
	`avgt` DECIMAL(4,2) NOT NULL,
	`scnt` INT(1) NOT NULL,
	`fcnt` INT(1) NOT NULL,
	`cumcnt` INT(1) NOT NULL
) ENGINE=MyISAM;

-- 뷰 aqtdb.vtrxlist 구조 내보내기
-- VIEW 종속성 오류를 극복하기 위해 임시 테이블을 생성합니다.
CREATE TABLE `vtrxlist` (
	`tcode` VARCHAR(20) NOT NULL COLLATE 'utf8mb4_general_ci',
	`type` CHAR(1) NULL COMMENT '0.배치테스트 1.실시간' COLLATE 'utf8mb4_general_ci',
	`lvl` CHAR(1) NULL COMMENT '0.ORIGIN 1.단위  2.통합테스트 3.정합성' COLLATE 'utf8mb4_general_ci',
	`desc1` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`tdate` DATE NULL COMMENT '테스트시작일',
	`endDate` DATE NULL COMMENT '테스트종료일',
	`tdir` VARCHAR(80) NULL COLLATE 'utf8mb4_general_ci',
	`tuser` VARCHAR(20) NULL COLLATE 'utf8mb4_general_ci',
	`thost` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`tport` INT(10) UNSIGNED NOT NULL,
	`encval` VARCHAR(100) NULL COMMENT 'encoding' COLLATE 'utf8mb4_general_ci',
	`appid` VARCHAR(50) NULL COLLATE 'utf8mb4_general_ci',
	`svc_cnt` DECIMAL(10,0) NOT NULL,
	`fsvc_cnt` DECIMAL(10,0) NOT NULL,
	`data_cnt` DECIMAL(10,0) NOT NULL,
	`scnt` DECIMAL(10,0) NOT NULL,
	`fcnt` DECIMAL(10,0) NOT NULL,
	`spct` DECIMAL(17,4) NOT NULL,
	`tot_svccnt` DECIMAL(10,0) NOT NULL
) ENGINE=MyISAM;

-- 뷰 aqtdb.aqt_business_tb 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `aqt_business_tb`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `aqt_business_tb` AS SELECT appid app_id, appnm, manager main_mgr, hostIp HOST_IP, hostPort HOST_PORT, gubun, scnt, CRT_ID, CRT_DT, UDT_ID, UDT_DT
	FROM tapplication ;

-- 뷰 aqtdb.aqt_project_tb 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `aqt_project_tb`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `aqt_project_tb` AS SELECT id PRJ_ID, pjtnm PRJ_NM, TCODE, encval ENC_VAL, proto PROTO_COL, diffc DIFFC_COND,  compr COMPR_YN, COL1 VIRT_COL1, COL2 VIRT_COL2
	FROM tconfig ;

-- 뷰 aqtdb.aqt_service_tb 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `aqt_service_tb`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `aqt_service_tb` AS SELECT pkey svc_id, svcid svc_uri, appid app_id, svckor svc_kr_nm, svceng svc_en_nm, svckind svc_kind,
	 task, manager svc_mgr, cumcnt,crt_id,crt_dt,udt_id,udt_dt
	FROM tservice ;

-- 뷰 aqtdb.vpacket 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `vpacket`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vpacket` AS SELECT *, 0 AS msgid
FROM ttcppacket ;

-- 뷰 aqtdb.vtcase 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `vtcase`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vtcase` AS SELECT CODE AS tcode, `type`, lvl, desc1, tdate, endDate, tdir, tuser, appid, thost, tport, tenv AS encval, pro, svc_cnt, fsvc_cnt, data_cnt, scnt, fcnt
FROM tmaster ;

-- 뷰 aqtdb.vtcppacket 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `vtcppacket`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vtcppacket` AS SELECT t.*, 
   m.type, lvl, desc1,  tdate, endDate, tdir, tuser, thost, tport, encval, pro, svc_cnt, fsvc_cnt, data_cnt, scnt, fcnt
   FROM vpacket t JOIN vtcase m ON (t.tcode = m.tcode ) ;

-- 뷰 aqtdb.vtloaddata 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `vtloaddata`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vtloaddata` AS SELECT t.*,B.APPID APPID FROM TLOADDATA t , VTCASE B WHERE b.TCODE = 'Q002'and t.TCODE = 'Q002' ;

-- 뷰 aqtdb.vtrxdetail 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `vtrxdetail`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vtrxdetail` AS SELECT 1 pkey, CAST('' as VARCHAR(20)) tcode,  CAST('' as VARCHAR(60)) svcid,  CAST('' as VARCHAR(60)) scrno,   
							CAST('' as VARCHAR(60)) svckor , 1 tcnt, 99.99 avgt , 1 scnt , 1 fcnt, 1 cumcnt ;

-- 뷰 aqtdb.vtrxlist 구조 내보내기
-- 임시 테이블을 제거하고 최종 VIEW 구조를 생성
DROP TABLE IF EXISTS `vtrxlist`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vtrxlist` AS SELECT      t.tcode, `type`, t.lvl, desc1,  tdate, endDate, tdir, tuser, thost, tport, encval,appid,
				ifnull(t.svc_cnt, 0) svc_cnt,
				ifnull(t.fsvc_cnt, 0) fsvc_cnt,
            ifnull(t.data_cnt, 0) data_cnt,
            ifnull(t.scnt, 0) scnt,
            ifnull(t.fcnt, 0) fcnt,
            IFNULL(t.scnt * 100 / (t.scnt+t.fcnt) ,0.0)  spct,
            IFNULL(l.svc_cnt,0) tot_svccnt
from vtcase t left JOIN tlevel l ON (t.lvl = l.lvl) 
-- WHERE t.lvl > '0' ;

-- --------------------------------------------------------
-- 호스트:                          MySQL
-- 서버 버전:                        10.5.9-MariaDB - mariadb.org binary distribution
-- 서버 OS:                        Win64
-- HeidiSQL 버전:                  11.0.0.5919
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;

-- 테이블 데이터 aqtdb.tapplication:~7 rows (대략적) 내보내기
/*!40000 ALTER TABLE `tapplication` DISABLE KEYS */;
INSERT INTO `tapplication` (`appid`, `appnm`, `manager`, `hostIp`, `hostPort`, `gubun`, `scnt`, `CRT_ID`, `CRT_DT`, `UDT_ID`, `UDT_DT`) VALUES
	('AP001', '업무명지정요', 'ANYBODY', NULL, 0, 0, 0, '', '2026-05-21 14:55:38', '', '2026-05-21 14:55:38');

-- 테이블 데이터 aqtdb.taqtprog:~4 rows (대략적) 내보내기
/*!40000 ALTER TABLE `taqtprog` DISABLE KEYS */;
INSERT INTO `taqtprog` (`progno`, `pgb`, `pgkind`, `nm`, `src`) VALUES
	(1, '2', 1, '시간수정', 'if (fargs.seq) fargs.seq++ ;\nconsole.log("요청전처리", xargs.pkey ,xargs.dstip , fargs.seq ) ;'),
	(2, '1', 1, '테스트시작전 작업', 'console.log("테스트 전 작업 " );\nreturn {seq:100};\n'),
	(3, '3', 1, '오류분류', 'console.log("응답후",xargs.pkey, xargs.rtime.toLocaleString(\'lt\'));'),
	(4, '4', 1, '테스트완료후 작업', 'console.log("테스트 완료 후!!", fargs.seq );');
/*!40000 ALTER TABLE `taqtprog` ENABLE KEYS */;

-- 테이블 데이터 aqtdb.taqtuser:~4 rows (대략적) 내보내기
/*!40000 ALTER TABLE `taqtuser` DISABLE KEYS */;
INSERT INTO `taqtuser` (`pkey`, `Host`, `usrid`, `usrdesc`, `pass1`, `admin`, `apps`, `lastin`, `lcnt`, `regdt`) VALUES
	(1, '%', 'testadmin', '관리자1', password('aqtadmin!'), 1, '.*', '2024-04-30 17:29:15', 0, '2023-08-29 09:20:50'),
	(2, '%', 'AQTUSR1', '관리자1', password('aqtuser!'), 0, '.*', '2024-04-30 17:29:15', 0, '2023-08-29 09:20:50');
/*!40000 ALTER TABLE `taqtuser` ENABLE KEYS */;

-- 테이블 데이터 aqtdb.tconfig:~1 rows (대략적) 내보내기
/*!40000 ALTER TABLE `tconfig` DISABLE KEYS */;
INSERT INTO `tconfig` (`id`, `pass1`, `TCODE`, `encval`, `proto`, `diffc`, `pjtnm`, `compr`, `COL1`, `COL2`) VALUES
	(1, '', '', 'euckr', '0', '(a.rcode <> b.rcode )', 'PJT 중장기 IT인프라 최적화 ', '0', '칼럼명1', NULL);
/*!40000 ALTER TABLE `tconfig` ENABLE KEYS */;

-- 테이블 데이터 aqtdb.tlevel:~2 rows (대략적) 내보내기
/*!40000 ALTER TABLE `tlevel` DISABLE KEYS */;
INSERT INTO `tlevel` (`lvl`, `lvl_nm`, `svc_cnt`, `data_cnt`, `scnt`) VALUES
	('1', '0', 412, 5651, 3254);
INSERT INTO `tlevel` (`lvl`, `lvl_nm`, `svc_cnt`, `data_cnt`, `scnt`) VALUES
	('2', '0', 281, 2032, 1);
/*!40000 ALTER TABLE `tlevel` ENABLE KEYS */;

/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IF(@OLD_FOREIGN_KEY_CHECKS IS NULL, 1, @OLD_FOREIGN_KEY_CHECKS) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;


/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IF(@OLD_FOREIGN_KEY_CHECKS IS NULL, 1, @OLD_FOREIGN_KEY_CHECKS) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
