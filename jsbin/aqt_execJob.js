#!/usr/bin/env node

const { fork } = require('child_process');
const {getCon} = require('./db/db_con1');

const logger = require('./lib/logs/aqtLogger');
const logLabel = {label:'execjob'} ;
if (process.argv.length < 3 ) {
    logger.info(" Job Id 를 지정하세요.",logLabel);
    process.exit(1);
}
const jobid = process.argv[2] ;
(async () => {
  let childid ;
  const con = await getCon() ;
  logger.info( `* start Execute Job [${jobid}] `, logLabel) ;
  
  try {
    const rows = await con.query(`select pkey, jobkind, tcode, tnum,dbskip, exectype,etc,in_file, 
                reqnum, repnum, limits, reqstartdt,tcnt,thost,tport, jobg from texecjob 
              WHERE pkey = ?  `,[jobid] ) ;
      if (rows.length == 0) return;
      
      await con.query("INSERT INTO texecing (pkey,pidv) values (?,?) on duplicate key update pidv=values(pidv),ccnt=0,ecnt=0 "
                      , [rows[0].pkey, process.pid]) ;

      if (rows[0].jobkind != 9)
        dumpData(rows[0]);
      else {
        await sendData(rows[0]);
      }

  } catch (err) {
    logger.error( JSON.stringify(err) ,logLabel) ;
  }
 
  async function dumpData(row) {
    childid = fork('./aqt_dumpToDb',[row.pkey, JSON.stringify(row)] );
    childid.on('error',(err) => logger.error(`fork error: ${err.message}`,logLabel) ) ;
    childid.on('exit',()=>{logger.info(`child end: ${childid.pid}`,logLabel); endprog();}) ;
  }

  async function sendData(row) {

    con.query(`SELECT GROUP_CONCAT(distinct PRO SEPARATOR '') pro,
              GROUP_CONCAT(distinct IF(PRO='3',if(? = 2,THOST_ASIS,THOST),NULL)) thost
               FROM vtcase WHERE TCODE IN (select tc_id from aqt_scenariotestcase_tb where sio_id = ?) `, [row.jobg,row.tcode])
      .then( dat => {
        childid = fork('./lib/sendMain_new');
        logger.info( `child pid=> ${childid.pid} `,logLabel );
        childid.on('close',()=>{
          logger.info(`child end: ${childid.pid}`,logLabel) ; 
          endprog();
        }) ;

        let param = {
          tcode: row.tcode, thost:dat[0].thost,cond: row.etc, tnum: row.tnum, aqttype: dat[0].pro, exectype: row.exectype
          ,reqDt: row.reqstartdt ,tcnt: row.tcnt, limit: row.limits, interval: row.reqnum, loop: row.repnum, jobg: row.jobg
          ,dbskip: row.dbskip == '1', jobId: row.pkey
        };

        if (row.thost > '') {
          param.thost = row.thost ;
          param.tport = row.tport ;
        }
        childid.send(param) ;
      })
      .catch(err => {
        logger.info( err,logLabel);
        con.query("UPDATE texecjob set resultstat = 3, msg = concat(now(),' ',?,'\r\n',msg ), endDt = now() where pkey = ?", [err.message, row.pkey]);
      });
  }

  async function endprog() {
    logger.info( "## Exec job program End",logLabel);
    if (childid) childid.kill() ;
    if (con) {
/*       if (jobid) {
         logger.info( "## Update Job Result");
         await con.query(`UPDATE texecjob x join texecing y on x.pkey = y.pkey set resultstat = 9,
                      msg = concat(now(),' ',y.ccnt,' 건 처리','\r\n',msg ),endDt = now() 
                      where x.pkey = ?; commit;` , [jobid]);
      }  */
      con.end();
    }
    process.exit(0);
  }

  process.on('SIGINT', () => { process.kill(process.pid, 'SIGTERM'); } );
  process.on('SIGTERM', endprog);
  process.on('uncaughtException', (err) => { logger.error( err, logLabel); });
  })() ;
