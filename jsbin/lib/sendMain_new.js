/*
  { tcode, loop , cond, limit, dbskip, interval,jobId }
*/

const net = require("net");
const child = require("./childReq_new");
const { getCon } = require('../db/db_con1');
const logger = require('./logs/aqtLogger');
const logLabel = { label: 'sendMain' };
const path = require("path");
const { spawn } = require('child_process');

const aqttimeout = Number(process.env.AqtTimeOut) || 3000;

const child_tcp = new child({ logger: logger, aqttype: 'TCP' });
const child_http = new child({ logger: logger, aqttype: 'HTTP' });
const child_udp = new child({ logger: logger, aqttype: 'UDP' });

let con = null;
let conR = null;
let dbskip = false;
let cnt = 0, ecnt = 0;
let _jobId = 0;
let sendLen = 16;
let startt;
let tcli, tmax_c;
const threads = new Array();
const func = [];
process.on('SIGINT', () => {
  process.kill(process.pid, 'SIGTERM');
});

process.on('SIGTERM', async () => {
  con.end(); conR.end();
  child_tcp.childs_end();
  child_http.childs_end();
  child_udp.childs_end();
  if (tcli) tmax_c.kill(); 

  logger.info("stop process", logLabel);
  process.exit(0);
});

process.on('message', (param) => {
  main(param);
});

async function main(param) {
  con = await getCon(); // param.conn;
  conR = await getCon(); // param.conn;
  if (!param.loop) param.loop = 1;
  let tcnt = param.tcnt || 0;

  let condi = param.cond > ' ' ? "and (" + param.cond + ")" : "";
  let vlimit = param.limit > ' ' ? ' LIMIT ' + param.limit : "";
  let orderby = param.tcode.substr(0, 1) === 'Z' ? ' order by rand() ' : ' order by o_stime ';


  dbskip = param.dbskip;
  await funcCreate(param.jobId);
  if (func[1]) {
    param.func1res = func[1]();
  }
  const wdata = {
    dbskip, aqttimeout, jobId: param.jobId, tnum: param.tnum, thost:param.thost, tport:param.tport,
    func1res: param.func1res, func2: func[2], func3: func[3]
  };

  if (/0/.test(param.aqttype))
    await child_tcp.childs_start(wdata);
  if (/1/.test(param.aqttype))
    await child_http.childs_start(wdata);
  if (/2/.test(param.aqttype))
    await child_udp.childs_start(wdata);
  if (/3/.test(param.aqttype))
    tcli = await tmax(param);
  await sleep(500);
  let reqdt = new Date(param.reqDt);
  const leftsec = (reqdt.getTime() - Date.now());
  if (leftsec > 0) {
    logger.info(`Scheduled start at ${reqdt.toLocaleString('lt')} `, logLabel);
    await sleep(leftsec);
  }
  con.query("update texecjob set startdt=now() where pkey = ?", [param.jobId]);
  while (param.loop-- > 0) {
    let sv_time;
    let delay = 0;
    const rows = conR.queryStream(`SELECT t.pkey,stime,proto FROM texecdata t  
                                    where t.jobid = ? ORDER BY ORD,stime`, [param.jobId]);

    logger.info(`Start 테스트id(${param.tcode}) 작업수(${param.tnum}) data건수(${tcnt}) pid(${process.pid})`, logLabel);

/*     const intconR = setInterval(async () => {
      try {
        await conR.ping();
      } catch (err) {
        logger.error(`Ping failed: ${err.message}`);
      }
    }, 3 * 1000);
 */    
    startt = performance.now();
    try {
      for await (const row of rows) {
        cnt++;
        delay = param.interval;
        if (param.exectype == '1') {
          if (sv_time) delay = (new Date(row.stime)) - (new Date(sv_time));
          else delay = 0;
          if (delay < 0) delay = 0;
          sv_time = row.stime;
          if (delay > param.interval && param.interval > 0) delay = param.interval;
        }

        const elapsed = (performance.now() - startt) / 1000;
        ecnt = child_tcp.getcnt().ecnt + child_http.getcnt().ecnt + child_udp.getcnt().ecnt;

        if (delay) await sleep(delay);
        await con.query("update texecing set ccnt = ?, ecnt= ?,elaps=? where pkey = ?", [cnt, ecnt, elapsed, param.jobId]);

        if (row.proto == '0') await child_tcp.child_send(row.pkey);
        else if (row.proto == '1') await child_http.child_send(row.pkey);
        else if (row.proto == '2') await child_udp.child_send(row.pkey);
        else if (row.proto == '3') await new Promise((resolve) => { tcli.write(row.pkey.toString().padEnd(sendLen), resolve) });
      };
    } catch (err) {
      logger.error(`Processing error: ${err.message}`, logLabel);
    }

    await sleep(5000);
    // finally {
    //   clearInterval(intconR);
    // }
  }
  logger.info(`${param.tcode} Count:${cnt} *Jobid:${param.jobId} *** read ended ***`, logLabel);

  if (/0/.test(param.aqttype))
    await child_tcp.childs_end();
  if (/1/.test(param.aqttype))
    await child_http.childs_end();
  if (/2/.test(param.aqttype))
    await child_udp.childs_end();
  if (tcli) tmax_c.kill(); 
  if (tcli?.readyState === 'open') await waitForTmax(); 
  await con.ping();
  await con.query(`UPDATE texecjob x,texecing y set resultstat = 9, x.tcnt= y.tcnt,x.ccnt=y.ccnt,x.ecnt=y.ccnt,
    x.msg = concat(now(),' ',format(y.ccnt,0),' 건 처리\r\n',x.msg ), endDt = now() where x.pkey = ? and x.pkey = y.pkey `,
    [param.jobId]);
  await con.query(`UPDATE texecing set rport = 0 where pkey = ? `,    [param.jobId]);
  if (func[4]) func[4](param.func1res);
  await sleep(aqttimeout);
  if (!dbskip) {
    con.query('call sp_summary2(?)', [param.tcode]);
    if(param.jobg !== 2) con.query('call sp_summintf(?)', [param.jobId]);
  }

  con.end();
  conR.end();
  logger.info(`Jobid:${param.jobId} end`, logLabel);
  process.exit(0);

}

function waitForTmax() {
  return new Promise((resolve) => {
    const check = setInterval(() => {
      if ( tcli.destroyed ) {
        clearInterval(check);
        resolve();            
      }
    }, 500); 
  });
}

async function nsleep(ms) {
  const endt = process.hrtime.bigint() + BigInt(ms * 1_000_000);
  while (process.hrtime.bigint() < endt) { };
}

function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

async function funcCreate(jobid) {
  const rows = await con.query(`SELECT  y.pgb, y.src  FROM texecprog x JOIN taqtprog y ON x.progno = y.progno 
                            where x.pkey = ? and y.pgkind = '1' ORDER BY y.pgb`, [jobid]);
  for (const row of rows) {
    console.log("###", row.pgb, row.src);
    if (row.pgb === '2' || row.pgb === '3')
      func[row.pgb] = row.src;
    else
      func[row.pgb] = new Function('fargs', row.src);
  }
}

async function tmax(parms, HOST = 'localhost', PORT = 5982) {
  for (PORT=5983; PORT<6000;PORT++) {
    const row = await con.query(`select 1 from texecing where rport = ? and pkey != ? `,[PORT,parms.jobId]) ;
    if (row.length == 0)  break ;
  }
  await con.query('update texecing set rport = ? where pkey = ?', [PORT, parms.jobId]) ;
  const execf = path.join(process.env.AQTHOME, "cbin",);
  const opts = [`-t${parms.thost}`, `-p${parms.tnum}`] ;
  if (parms.dbskip) opts.push('-d') ;
  if ( parms.jobId) opts.push(`-j${parms.jobId}`) ;
  opts.push(PORT) ;
  logger.info(opts,logLabel);
  tmax_c = spawn('aqt_sendS_new', opts, { detached: true, cwd: execf, stdio: ['ignore', 'pipe', 'pipe'] });

  tmax_c.unref();
  let tdata = false;
  tmax_c.on('error', (e) => {
    logger.error(`aqt_sendS_new spawn error: ${e}`, logLabel);
    tmax_c.kill() ;
    return null;
  });
  tmax_c.stdout.on('data', (data) => {
    logger.info(data.toString().trim(), logLabel);
    if (/Waiting for/.test(data.toString()))  tdata = true ;
  });
  tmax_c.stderr.on('data', (data) => {
    logger.error(data.toString().trim(), logLabel);
  });
  await waitForTcp() ;

  const client = net.createConnection({ port: PORT, host: HOST }, () => {
    logger.info(`${HOST}:${PORT} 서버에 연결됨`, logLabel);
    //  client.setNoDelay(true);
  });

  client.on("data", (data) => {
    logger.info(`received data:${data}`,logLabel);
    if (data === 'Ended') {
      client.end();
      return ;
    }
    sendLen = +data;
    logger.info(`tmax:[${sendLen}]`, logLabel);
  });

  client.on("end", () => {
    logger.info("\n 연결종료", logLabel);
  });

  client.on('error', (err) => {
    logger.error(`${HOST} ${PORT} Error:${err}`, logLabel);
    client.destroy();
  });
  return client;

  function waitForTcp() {
    return new Promise((resolve) => {
      let count=0;
      const check = setInterval(() => {
        count++;
        if ( tdata || count > 50 ) {
          clearInterval(check);
          resolve();            
        }
      }, 500); 
    });
  }

}

process.on('uncaughtException', (err) => { logger.error(err, logLabel); });