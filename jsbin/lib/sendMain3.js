/*
  { tcode, loop , cond, limit, dbskip, interval,jobId }
*/

"use strict";
const childs = require("./childReq");
const {getCon} = require('../db/db_con1') ;
const logger = require('./logs/aqtLogger').child({label:'sendMain3'});

const MAX_RESP_LEN = 1024 * 32;

const { fork } = require('child_process');

const aqttimeout = Number(process.env.AqtTimeOut) || 30000;

let con = null;
let conR = null;
let dbskip = false;
let cnt = 0;
let startt;
const threads = new Array();
const func = [] ;
process.on('SIGTERM', () => {
  con.end(); conR.end();
  logger.info( "stop process");
  process.exit(0);
});

process.on('message', (param) => {
  main(param);
});

async function main(param) {
  con = await getCon() ; // param.conn;
  conR = await getCon() ; // param.conn;
  if (!param.loop) param.loop = 1;
  let tcnt = param.tcnt || 0;

  let condi = param.cond > ' ' ? "and (" + param.cond + ")" : "";
  let vlimit = param.limit > ' ' ? ' LIMIT ' + param.limit : "";
  let orderby = param.tcode.substr(0, 1) === 'Z' ? ' order by rand() ' : ' order by o_stime ';

  dbskip = param.dbskip;
  await funcCreate(param.jobId);
<<<<<<< HEAD
  if (func[1]) {
    param.func1res = func[1]() ;
  } 
  // if (func[1]) func[1]() ;
  thread_start(param);
  let reqdt = new Date(param.reqDt) ;
  const leftsec =  (reqdt.getTime() - Date.now()) ;
  if (leftsec > 0) {
    logger.info( `Scheduled start at ${reqdt.toLocaleString('lt')} `);
    await sleep(leftsec);
  } 
=======
  
  thread_start(param);
console.log( "main thread started ", func[1], func[2]) ;
  if (func[1]) func[1]() ;

>>>>>>> a56b740163e18507235fa3e34566586ed8c89bb0
  while (param.loop-- > 0) {
    let sv_time;
    let delay = 0;
    const rows = conR.queryStream("SELECT t.pkey,o_stime FROM vpacket t  " +
      "where t.tcode = ? " + condi + orderby + vlimit, [param.tcode]);
    
    logger.info("Start 테스트id(%s) 작업수(%d) cond(%s) limit(%s) data건수(%d) pid(%d)"
            , param.tcode, param.tnum, condi, vlimit, tcnt, process.pid);

    startt = performance.now();
    for await (const row of rows) {
      cnt++;
      delay = param.interval;
      if (param.exectype == '1') {
        if (sv_time) delay = (new Date(row.o_stime)) - (new Date(sv_time));
        else delay = 0;
        sv_time = row.o_stime;
        if (delay > param.interval) delay = param.interval;
      }

      if (delay) nsleep(delay);

      while (threads.length > 0) {
        const ix = threads.findIndex(t => t.busy == 0);
        if (ix > -1) {
          const th = threads.splice(ix, 1)[0];
          //  logger.info('loop',th, cnt) ;
          if (th) {
            threads.push(th);
            th.busy = 1;
            th.wkthread.send(row.pkey);
            break;
          }
        }
        await sleep(0);
        // if (delay > 50)  delay -= 50 ; else delay = 0;
      };

      if (threads.length == 0) break;

    };
  }
   logger.info( param.tcode, "Count:", cnt, "*Jobid:" + param?.jobId, "*** read ended ***");

  const ival = setInterval(async () => {
    for (const v of threads) { if (!v.busy) await v.wkthread.kill() }
    
    if (threads.length == 0) {
      clearInterval(ival);
        if (param.hasOwnProperty('jobId'))
        await con.query("UPDATE texecjob x,texecing y set resultstat = 9, x.tcnt= y.tcnt,x.ccnt=y.ccnt,x.ecnt=y.ccnt," +
<<<<<<< HEAD
          "x.msg = concat(x.msg,now(),' ',y.ccnt,'건 처리\r\n' ), endDt = now() where x.pkey = ? and x.pkey = y.pkey",
          [param.jobId]);
       
      if (!dbskip)     await con.query('call sp_summary(?)', [param.tcode]);
      if (func[4]) func[4](param.func1res) ;
=======
          "msg = concat(msg,now(),' ',y.ccnt,'건 처리\r\n' ), endDt = now() where x.pkey = ? and x.pkey = y.pkey",
          [param.jobId]);
       
      if (!dbskip)     await con.query('call sp_summary(?)', [param.tcode]);
      if (func[4]) func[4]() ;
>>>>>>> a56b740163e18507235fa3e34566586ed8c89bb0
      con.end();
      conR.end();
      logger.info( `${cnt} read`);
      process.exit(0);
    }
  }, 500);

}

function nsleep(ms) {
  const endt = process.hrtime.bigint() + BigInt(ms * 1_000_000);
  while (process.hrtime.bigint() < endt) { };
}

function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

function thread_start(param) {
  let ucnt = 0, ecnt = 0, sv_cnt = 0;

  let TYPEF;
  // if (process.env.AQTTYPE === 'TCP')
  if (param.aqttype === 'TCP')
    TYPEF = '/tcpRequest3.js';
  else if (param.aqttype === 'UDP')
    TYPEF = '/udpRequest3.js';
  else
    TYPEF = '/httpRequest3.js';

<<<<<<< HEAD
  const wdata = { dbskip: param.dbskip, func1res: param.func1res, func2: func[2], func3: func[3] , aqttimeout };
  // const wdata2 = {  func2: func[2], func3: func[3] } ;

=======
  const wdata = { dbskip: param.dbskip, aqttimeout };
  if (func[2]) wdata.func2 = func[2];
  if (func[3]) wdata.func3 = func[3];
>>>>>>> a56b740163e18507235fa3e34566586ed8c89bb0
  if (param.tnum < 1) param.tnum = 1;
  for (let i = 0; i < param.tnum; i++) {

    const wkthread = fork(__dirname + TYPEF, [JSON.stringify(wdata)])
      .on('exit', () => {
        const i = threads.findIndex(w => w.wkthread == wkthread);
        if (i !== -1) threads.splice(i, 1);

        logger.info(`Thread exiting, ${threads.length} running...`);
        if (threads.length == 0) {
           logger.info( 'child all ended !!')
        }
      });
    wkthread.on('error', async (err) => {
       logger.info( "child error ", err);
      if (param.hasOwnProperty('jobId'))
        await con.query("UPDATE texecjob x,texecing y set resultstat = 3, x.tcnt= y.tcnt,x.ccnt=y.ccnt,x.ecnt=y.ccnt," +
          "x.msg = concat(x.msg,now(),':',y.ccnt,'건 수행\r\n' ), endDt = now() where x.pkey = ? and x.pkey = y.pkey",
          [param.jobId]);
    });
    wkthread.on('message', (dat) => {
      // console.log(PGNM, "Thread data ", dat);
      if (dat?.svCook) {
        threads.forEach(t => t.wkthread.send(dat));
        return;
      }
      dat?.ok && ucnt++;
      dat?.err && ecnt++;
      for (const w of threads) { if (w.wkthread == wkthread) { w.busy = 0; break; } }
      const elapsed = (performance.now() - startt) / 1000;
      if (param.hasOwnProperty('jobId') && sv_cnt !== cnt) {
        con.query("update texecing set ccnt = ?, ecnt= ?,elaps=? where pkey = ?", [cnt, ecnt, elapsed, param.jobId]);
        sv_cnt = cnt;
      }
    });

    threads.push({ id: wkthread.threadId, wkthread });

    // wkthread.postMessage(wdata) ;

  }
   logger.info( "threads:", threads.length, wdata);

}
async function funcCreate(jobid) {
  const rows = await con.query(`SELECT  y.pgb, y.src  FROM texecprog x JOIN taqtprog y ON x.progno = y.progno 
<<<<<<< HEAD
                            where x.pkey = ? and y.pgkind = '1' ORDER BY y.pgb`,[jobid]  ); 
=======
                            where x.pkey = ? ORDER BY y.pgb`,[jobid]  ); 
>>>>>>> a56b740163e18507235fa3e34566586ed8c89bb0
  for (const row of rows) {
    console.log("###", row.pgb, row.src) ;
    if (row.pgb === '2' || row.pgb === '3') 
      func[row.pgb] = row.src ;
    else
<<<<<<< HEAD
      func[row.pgb] = new Function('fargs' , row.src);
=======
      func[row.pgb] = new Function('xargs' , row.src);
>>>>>>> a56b740163e18507235fa3e34566586ed8c89bb0
  }                                     
}
process.on('uncaughtException', (err) => { logger.error(err) });