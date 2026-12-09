#!/usr/bin/env node
"use strict";
const net = require("net");
const childs = require("./lib/childReq_new");
const logger = require('./lib/logs/aqtLogger');
const logLabel = { label: 'resend' };
const path = require("path");
const { spawn } = require('child_process');
const aqttimeout = Number(process.env.AqtTimeOut) || 3000;
const child_tcp = new childs({ logger: logger, aqttype: 'TCP' });
const child_http = new childs({ logger: logger, aqttype: 'HTTP' });
const { parseArgs } = require('node:util');
const mdb = require('./db/db_con1');

let tcli, tmax_c, HOST, PORT, tnum = 3, delay = 3, aqttype = '013';
let con;
let cnt = 0, sendLen = 16;

async function main() {
  const options = {
    help: { type: 'boolean', short: 'h' },
    aqttype: { type: 'string', short: 'k' },
    delay: { type: 'string', short: 'd' },
    tnum: { type: 'string', short: 'p' }, // process 갯수
    HOST: { type: 'string' }, // c send 프로그램 
    PORT: { type: 'string' }, // c send 프로그램 
  };
  try {
    const { values, posi } = parseArgs({
      options,
      allowPositionals: true, // 일반 인자 허용
      args: process.argv.slice(2), // 명령어 뒤의 인자만 추출
    });
    aqttype = values.aqttype ?? '013';
    delay = values.delay ? +values.delay : 3;
    if (values.tnum) tnum = +values.tnum;
    HOST = values.HOST ?? 'localhost';
    PORT = values.PORT ? +values.PORT : 5981;
    const wdata = { dbskip: false, aqttimeout, tnum , jobId:0 };
    logger.info(`start Resend check ${delay} 초 단위`, logLabel);
    console.log(aqttype, wdata, "v:", values);
    if (/0/.test(aqttype))
      await child_tcp.childs_start(wdata);
    if (/1/.test(aqttype))
      await child_http.childs_start(wdata);
    if (/3/.test(aqttype))
      tcli = await tmax();
  } catch (error) {
    logger.error(error.message, logLabel);
    process.exit(1);
  }

  // con = await mdb.getCon();
  logger.info('ready', logLabel);
  // const sendhttp = require('./lib/sendHttp') ;
  setInterval(async () => {
    try {
      con = await mdb.getCon();
      // await con.ping() ;
      const rows = await con.query(`SELECT pkey, proto, jobid FROM trequest order by reqDt  `);

      if (rows.length)
        for await (const row of rows) {
          if (row.proto == '0') await child_tcp.child_send(row.pkey);
          else if (row.proto == '1') await child_http.child_send(row.pkey);
          else if (row.proto == '2') await child_udp.child_send(row.pkey);
          else if (row.proto == '3') await new Promise((resolve,reject) => { 
                                        tcli.write(row.pkey.toString().padEnd(sendLen), (e) => {
                                                                                  if (e) { logger.error(e,logLabel); reject() } 
                                                                                  else resolve() } ) ;
                                      });
          con.query("DELETE FROM trequest where pkey = ? ", [row.pkey]);
          await con.commit();
          cnt++;
        };
      con.end();
    } catch (error) {
      logger.info(`DB 오류 : ${error.message}`, logLabel);
      // process.kill(process.pid, 'SIGTERM');
    }

  }, delay * 1000);

}
function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

async function tmax(HOST = 'localhost', PORT = 5981) {
  const execf = path.join(process.env.AQTHOME, "cbin",);
  const opts = [`-p${tnum}`,PORT];
  tmax_c = spawn('aqt_sendS_new', opts, { detached: true, cwd: execf, stdio: ['ignore', 'pipe', 'pipe'] });
  
  tmax_c.unref();
  tmax_c.on('error', (e) => console.error(e));
  tmax_c.stdout.on('data', (data) => {
    logger.info(data.toString().trim(), logLabel);
  });
  tmax_c.stderr.on('data', (data) => {
    logger.error(data.toString().trim(), logLabel);
  });
  await sleep(3000);

  const client = net.createConnection({ port: PORT, host: HOST }, () => {
    logger.info(`${HOST}:${PORT} 서버에 연결됨`, logLabel);
    //  client.setNoDelay(true);
  });

  client.on("data", (data) => {
    sendLen = +data;
    logger.info(`tmax:[${sendLen}]`, logLabel);
  });

  client.on("end", () => {
    logger.info("연결종료", logLabel);
  });

  return client;

}

process.on('SIGTERM', async () => {
  if (con) con.end();
  if (tcli) { tcli.end(); tmax_c.kill();}
  await Promise.all([child_tcp.childs_end(),child_http.childs_end()]) ;

  logger.info(`resend stop : ${cnt} 건 수행`, logLabel);
  process.exit(0);
});

process.on('SIGINT', () => {
  process.kill(process.pid, 'SIGTERM');
});

process.on('uncaughtException', (err) => {
  logger.info(`uncaughtException:${err.message}`, logLabel);
  process.kill(process.pid, 'SIGTERM');
});

(async () => await main())();