
"use strict";

const Net = require('net');
const { once } = require('events') ;
const cParser = require('./cookParser');
const logger = require('./logs/aqtLogger');
const { getCon } = require('../db/db_con1');
let con, dbchk;
const logLabel = { label: 'tcpRequest' };

process.on('SIGTERM', () => endProc() );
process.on('uncaughtException', (err) => { logger.error(err, logLabel) });

(async () => {
  con = await getCon();
  logger.info('TCP Request Ready', logLabel);
  process.send({ ready: 1 });
  dbchk = setInterval(() => con.ping(), 20 * 60_000);
})();

const param = JSON.parse(process.argv[2]);
const funcBefore = param.func2 ? new Function('xargs', param.func2) : null;
const funcAfter = param.func3 ? new Function('xargs', param.func3) : null;
const funcArg = JSON.parse(param.func1res || '{}');
let cliE = {};
let ckexists = 0;
// logger.info( param);

function endProc() {
  logger.info('종료처리 시작',logLabel);
  if (con) con.end();
  if (dbchk > 0) clearInterval(dbchk);
  Object.keys(cliE).forEach( k => k?.client?.end() );
  process.exit(0);
}

process.on('message', async (pkey) => {
  if (pkey?.svCook) {
    cParser.saveCookie(pkey.svCook, pkey.svKey);
    ckexists = 1;
    return;
  }
  if (pkey === 'shutdown') endProc() ;
  
  if (!con) con = await getCon();
  con.ping();

  con.query(`SELECT t.tcode, cmpid, t.pkey,o_stime,t.appid, if( ifnull(thost,'')>'',thost ,dstip) dstip,
         if (t.tcode LIKE 'MS%', (SELECT PORT FROM tmcaport WHERE syscd = SUBSTR(t.sdata,198,3) AND proto = '0' limit 1),tport) mcaport,
         if(IFNULL(tport,0)>0, tport, dstport) dstport,uri,sdata, slen 
      FROM ttcppacket t LEFT JOIN vtcase m ON (t.tcode = m.tcode)  where t.pkey = ? `, [pkey])
    .then(rdata => {
      if (rdata[0].dstport === 42000 || rdata[0].dstip == '10.232.62.13')
        dataHandleE(rdata[0]) ;
      else
        dataHandle(rdata[0]);
    })
    .catch(err => {
      logger.error(`select error:${pkey} ${err}`, logLabel);
      process.send({ err: 1 });
    });

});

async function dataHandle(rdata) {
  // logger.info(`sdata:[${rdata.pkey}]`,logLabel);
  if (funcBefore) funcBefore(rdata, funcArg);

  let recvData = Buffer.from('');
  const stimem = performance.now();
  const stime = (new Date()).getTime() / 1000;

  if (rdata.sdata.length > 221 ) rdata.sdata.write(getStrDate(stime),205) ; // = rdata.sdata.substring(0,205) + getStrDate(stime) + rdata.sdata.substring(222) ;
  // Create a new TCP client.

  const client = new Net.Socket();
  // Send a connection request to the server.
  if (/^MS/.test(rdata.tcode) && rdata.mcaport ) rdata.dstport = rdata.mcaport ; // mca 시스템별 port
  if (param.saup !== undefined && param.saup.localip)
    client.connect({ port: param.saup.port, host: param.saup.hostip, localAddress: param.saup.localip, noDelay: true });
  else
    client.connect({ port: rdata.dstport, host: rdata.dstip, noDelay: true });

  client.setTimeout(+param.aqttimeout);
  client.on('timeout', () => {
    client.destroy();
    // console.log(PGNM,'socket timeout');
    // client.errorocu = true;
    // client.emit('error', new Error('Socket timeout')) ;
  });
  client.on('data', function (chunk) {
    if (chunk.length === 0) client.end();
    recvData = Buffer.concat([recvData, chunk]);
    const len = Number(recvData.subarray(0, 8));
    if (recvData.length >= len + 8)      client.end();

  });
  client.on('close', function () {
    if (client?.errorocu) return;
    // console.log('Requested an end to the TCP connection');
    if (param.dbskip) {
      process.send({ ready: 1 });
      return;
    }
    const rtimem = performance.now();
    const svctime = (rtimem - stimem) / 1000;
    const rtime = stime + svctime;
    logger.debug(`1:${recvData}`,logLabel);
    while (true) {
      const len = Number(recvData.subarray(0, 8));
      if (recvData.length >= len + 8) {
        if (len > 600 && recvData[475] === 75 ) {   // 'K'인지 확인
          recvData = recvData.subarray( len + 8 ) ;
          continue ;
        }
      }
      break ;
    }
    logger.debug(`2:${recvData}`,logLabel);

    const rsz = recvData.length;
    let rcd = 1;
    if (rsz > 6 && recvData.readUInt16BE() == 0x4142 && recvData.readUInt8(4) == 4) {
      rcd = recvData.readUInt16BE(5);
      ajp_parser(recvData);
    } 
    rdata.rdata = recvData;
    rdata.rtime = new Date(rtime * 1000);
    rdata.rcode = rcd;
    if (funcAfter) funcAfter(rdata, funcArg);
    con.query(`INSERT INTO tresult
                (pkey, jobid, tlabel,cmpid, stime, rtime, elapsed,  rcode,  rdata, errinfo, rlen) 
                values (?,?,?,?,from_unixtime(?),from_unixtime(?),?,?,?,'',?)
                on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)
                  ,rcode=1,rdata=values(rdata),errinfo=values(errinfo),rlen=values(rlen),cmpid=values(cmpid),sflag='1' `,
      [rdata.pkey, param.jobId, rdata.dstip,rdata.cmpid, stime, rtime, svctime, rcd, recvData, rsz])
      .catch(err => {
        logger.error(`insert tresult: ${rdata.pkey} ${err.message}`, logLabel);
      });

    con.query(`UPDATE vpacket SET 
                      rdata = ?,  stime = from_unixtime(?), rtime = from_unixtime(?),  elapsed = ?, rcode = ? ,rlen = ?  where pkey = ? `
      , [recvData, stime, rtime, svctime, rcd, rsz, rdata.pkey])
      .catch(err => {
        logger.error(`update error: ${rdata.pkey} ${err.message}`, logLabel);
        process.send({ err: 1 });
      })
      .then(() => {
        if (process.send && process.connected )
          process.send({ ok: 1 }) 
        else {
          logger.error('IPC chnnel disconnected!!');
          process.exit(1);
        }
      });
  });
  client.on('error', (e) => { err_proc(e); return ;} );

  if (ckexists && rdata.slen > 40 && rdata.sdata.readUInt16BE() == 0x1234 && rdata.sdata.readUInt8(4) == 2) {

    let sHead = rdata.sdata.subarray(0, rdata.sdata.readUInt16BE(2) + 4);
    let sData2 = rdata.sdata.subarray(rdata.sdata.readUInt16BE(2) + 4,);
    let sz = sHead.readUInt16BE(6);
    let p1 = 8 + sz + 1;
    let p2 = (sHead.readUInt16BE(p1) + 3 + p1);
    // console.log('p1-1:',p2, 'ckval.length',ckval.length , ckvalstr ) ;
    let p3 = (sHead.readUInt16BE(p2) + 3 + p2);
    // console.log('p1-2:',p3) ;
    let p4 = p3 + 2;
    // console.log('p1-3:',p4) ;
    let p5 = (sHead.readUInt16BE(p4) + 3 + p4);
    // console.log('p1-4:',p5) ;
    let p6 = p5 + 3
    // console.log('p1-4:',p6) ;
    let hcnt = sHead.readUInt16BE(p6);
    // console.log('hcnt:',hcnt) ;
    p6 += 2;
    let hnm;
    if (p6 < 1355)
      for (let i = 0; i < hcnt;) {
        let p7 = p6 + 2;
        //    console.log(p6,p7) ;
        if (p7 > 1355) break;

        sz = sHead.readUInt8(p6);
        if (sz == 0xA0) {
          i++;
          hnm = sHead.subarray(p6, p7);
          sz = sHead.readUInt16BE(p7);
          // console.log(hnm,sz) ;
          if (hnm.readUInt16BE() == 0xA009) {
            //                 console.log(sz,'[[',sHead.subarray(p7+2,p7+2+sz).toString(),']]' ) ;
            let sa009 = Buffer.from(cParser.change_cookie(sHead.subarray(p7 + 2, p7 + 2 + sz).toString(),
              rdata.dstip + ":" + rdata.dstport, rdata.uri)
            );
            sa009 = Buffer.concat([sHead.subarray(p6, p6 + 4), sa009], sa009.length + 5);
            sa009.writeUInt16BE(sa009.length - 5, 2);
            //                              console.log('(',sa009.toString(),')');
            sHead = Buffer.concat([sHead.subarray(0, p6), sa009, sHead.subarray(p6 + 5 + sz,)]);
            //              console.log('len:',sHead.length, sHead.subarray(sHead.length -4,sHead.length) ) ;
            sHead.writeUInt16BE(sHead.length - 4, 2);
            rdata.sdata = Buffer.concat([sHead, sData2]);
            break;
          } else {
            p6 += (sz + 5);
          }
        } else if (sz === 0xFF) {
          break;
        } else {
          sz = sHead.readUInt16BE(p6);
          p6 += (sz + 3);
        }
      }

  }

  //  client.write(rdata.sdata);
  //  writeData(client, rdata.sdata) ;
  logger.debug(rdata.sdata.slice(0,222).toString(),logLabel);
  if (client.write(rdata.sdata) === false) {
    await once(client,'drain');
  }
  

  // client.end();

  /*
  function writeData(sock, data) {
    let ret = !sock.write(data) ;
    if (!ret) {
      (function(sock,data){
        sock.once('drain', function() {
          writeData(sock,data) ;
        });
      })(sock,data) ;
    }
  }
*/

  function err_proc(e) {
  // logger.error(`${rdata.pkey}: ${e.code} : ${e.message}`);
  if (e.code === 'ECONNRESET') {
    client.destroy();
    return;
  }
  if (param.dbskip) {
    process.send({ err: 1 });
    return;
  }

  client.errorocu = true;
  client.removeAllListeners('close');
  const rtimem = performance.now();
  const svctime = (rtimem - stimem) / 1000;
  const rtime = stime + svctime;

  con.query(`INSERT INTO tresult
                (pkey, jobid, tlabel,cmpid, stime, rtime, elapsed,  rcode,  errinfo) 
                values (?,?,?,?,from_unixtime(?),from_unixtime(?),?,?,?)
                on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)
                  ,rcode=999,errinfo=values(errinfo),cmpid=values(cmpid),sflag='2' `,
    [rdata.pkey, param.jobId, rdata.dstip,rdata.cmpid, stime, rtime, svctime, 999, e.message])
    .catch(err => {
      logger.error(`insert tresult: ${rdata.pkey} ${err.message}`, logLabel);
    });

  con.query(`UPDATE vpacket SET \
                    stime = from_unixtime(?), rtime = from_unixtime(?),  elapsed = ?, rcode = ? , errinfo = ?  where pkey = ? `
    , [stime, rtime, svctime, 999, e.message, rdata.pkey])
    .catch(err => {
      logger.error(`update error: ${rdata.pkey} ${err.message} `, logLabel);
    });

  process.send({ err: 1 });
  // client.destroy();
  }

  function ajp_parser(ajpd) {
    if (!(ajpd.readUInt16BE() == 0x4142 && ajpd.readUInt16BE(2) > 11 && ajpd.readUInt8(4) == 4)) return;
    let p1 = ajpd.readUInt16BE(7) + 1 + 9; // status msg 위치 9부터 길이만큼
    let hcnt = ajpd.readUInt16BE(p1);
    p1 += 2;
    console.log('ajp parser hcnt:', hcnt);
    for (let ii = 1; ii < hcnt; ii++) {
      if (ajpd.readUInt8(p1) != 0xA0) {
        p1 += (ajpd.readUInt16BE(p1) + 3);
        continue;
      }
      let hnm = ajpd.subarray(p1, p1 + 2);
      let hsz = ajpd.readUInt16BE(p1 + 2);
      //        console.log(hnm,hsz,p1) ;
      if (hnm.readUInt16BE() == 0xA007) {
        process.send({ svCook: ajpd.subarray(p1 + 4, p1 + 4 + hsz).toString(), svKey: rdata.dstip + ":" + rdata.dstport });
        //              console.log({ svCook: ajpd.subarray(p1+4, p1+4+hsz).toString(), svKey: rdata.dstip+":"+rdata.dstport});
        break;
      } else {
        p1 += (hsz + 5);
      }
    }
  }

}

async function dataHandleE(rdata) {
  // logger.info(`sdata:[${rdata.pkey}]`,logLabel);
  if (funcBefore) funcBefore(rdata, funcArg);

  let recvData = Buffer.from('');
  const stimem = performance.now();
  const stime = (new Date()).getTime() / 1000;

  let client ;
  if (cliE[rdata.dstip] === undefined) {
    client = new Net.Socket();
    // Send a connection request to the server.
    if (/^MS/.test(rdata.tcode) && rdata.mcaport) rdata.dstport = rdata.mcaport; // mca 시스템별 port
    if (param.saup !== undefined && param.saup.localip)
      client.connect({ port: param.saup.port, host: param.saup.hostip, localAddress: param.saup.localip, noDelay: true });
    else
      client.connect({ port: rdata.dstport, host: rdata.dstip, noDelay: true });

    client.setTimeout(0);

    client.setKeepAlive(true,60000);
    cliE[rdata.dstip] = { client:client } ;
    console.log(`new socket: ${cliE[rdata.dstip].client}: ${cliE[rdata.dstip].client.readyState}`)
    client.on('timeout', () => {
      logger.info('timeout 발생',logLabel) ;
    });
    client.on('data', function (chunk) {
      if (chunk.length === 0) return ; // client.end();
      recvData = Buffer.concat([recvData, chunk]);
      const len = Number(recvData.slice(9, 13));
      if (recvData.length >= len + 13) recvProcess(client, recvData);
    });
    client.on('close', function () {
      if (client?.errorocu) return;
      delete cliE[rdata.dstip] ;
      logger.info('Requested an end to the TCP connection',logLabel);
      if (param.dbskip) {
        process.send({ ready: 1 });
        return;
      }
    });

    function recvProcess(client, recvData) {
      const rtimem = performance.now();
      const svctime = (rtimem - stimem) / 1000;
      const rtime = stime + svctime;
      logger.debug(`1:${recvData}`, logLabel);
      while (true) {
        const len = Number(recvData.subarray(9, 13));
        if (recvData.length >= len + 13) {
          if (len > 600 && recvData[475] === 75) {   // 'K'인지 확인
            recvData = recvData.subarray(len + 8);
            continue;
          }
        }
        break;
      }

      const rsz = recvData.length;
      let rcd = 1;

      rdata.rdata = recvData;
      rdata.rtime = new Date(rtime * 1000);
      rdata.rcode = rcd;
      if (funcAfter) funcAfter(rdata, funcArg);
      con.query(`INSERT INTO tresult
                (pkey, jobid, tlabel,cmpid, stime, rtime, elapsed,  rcode,  rdata, errinfo, rlen) 
                values (?,?,?,?,from_unixtime(?),from_unixtime(?),?,?,?,'',?)
                on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)
                  ,rcode=1,rdata=values(rdata),errinfo='',rlen=values(rlen),cmpid=values(cmpid),sflag='1'`,
        [rdata.pkey, param.jobId, rdata.dstip, rdata.cmpid, stime, rtime, svctime, rcd, recvData, rsz])
        .catch(err => {
          logger.error(`insert tresult: ${rdata.pkey} ${err.message}`, logLabel);
        });

      con.query(`UPDATE vpacket SET 
                    rdata = ?,  stime = from_unixtime(?), rtime = from_unixtime(?),  elapsed = ?, rcode = ? ,rlen = ? ,errinfo=''
                  where pkey = ?  `
        , [recvData, stime, rtime, svctime, rcd, rsz, rdata.pkey])
        .catch(err => {
          logger.error(`update error: ${rdata.pkey} ${err.message}`, logLabel);
          process.send({ err: 1 });
        })
        .then(() => {
          con.commit();
          if (process.send && process.connected)
            process.send({ ok: 1 })
          else {
            logger.error('IPC chnnel disconnected!!');
            process.exit(1);
          }
        });
    }
    client.on('error', (e) => err_proc(e));
    
  } else {
    client = cliE[rdata.dstip].client;
    logger.info(`socket상태: ${client.readyState},${client.destroyed}`) ;
  }
  //  client.write(rdata.sdata);
  //  writeData(client, rdata.sdata) ;
  logger.debug(rdata.sdata.slice(0, 222).toString(), logLabel);
  
  const wsts = client.write(rdata.sdata) ;
  if (!wsts) await once(client, 'drain');

  try {
    await con.query(`INSERT INTO tresult
                (pkey, jobid, tlabel,cmpid, stime, rtime, elapsed,  rcode,   rlen) 
                values (?,?,?,?,from_unixtime(?),from_unixtime(?),?,?,?)
                on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)
                  ,rcode=1,rlen=values(rlen),cmpid=values(cmpid)`,
        [rdata.pkey, param.jobId, rdata.dstip, rdata.cmpid, stime, stime, 0, 3, 0]) ;

    await con.query(`UPDATE vpacket SET 
                    rdata = null,  stime = from_unixtime(?), rtime = from_unixtime(?),  elapsed = ?, rcode = ? ,rlen = ? ,errinfo=''
                  where pkey = ?  `
        , [ stime, stime, 0, 3, 0, rdata.pkey]) ;
    await con.commit() ;
    if (process.send && process.connected)
      process.send({ ok: 1 })
    else {
      logger.error('IPC chnnel disconnected!!');
      process.exit(1);
    }
    } catch (err) {
          logger.error(`update error: ${rdata.pkey} ${err.message}`, logLabel);
          process.send({ err: 1 });
    } 

  function err_proc(e) {
  // logger.error(`${rdata.pkey}: ${e.code} : ${e.message}`);
  if (e.code === 'ECONNRESET') {
    logger.error(e, logLabel);
    return;
  }
  if (param.dbskip) {
    process.send({ err: 1 });
    return;
  }

  client.errorocu = true;
  const rtimem = performance.now();
  const svctime = (rtimem - stimem) / 1000;
  const rtime = stime + svctime;

  con.query(`INSERT INTO tresult
                (pkey, jobid, tlabel,cmpid, stime, rtime, elapsed,  rcode,  errinfo) 
                values (?,?,?,?,from_unixtime(?),from_unixtime(?),?,?,?)
                on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)
                  ,rcode=999,errinfo=values(errinfo),cmpid=values(cmpid),sflag='2' `,
    [rdata.pkey, param.jobId, rdata.dstip,rdata.cmpid, stime, rtime, svctime, 999, e.message])
    .catch(err => {
      logger.error(`insert tresult: ${rdata.pkey} ${err.message}`, logLabel);
    });

  con.query(`UPDATE vpacket SET \
                    stime = from_unixtime(?), rtime = from_unixtime(?),  elapsed = ?, rcode = ? , errinfo = ?  where pkey = ? `
    , [stime, rtime, svctime, 999, e.message, rdata.pkey])
    .catch(err => {
      logger.error(`update error: ${rdata.pkey} ${err.message} `, logLabel);
    });

  process.send({ err: 1 });
  // client.destroy();
  }
}



function getStrDate(stime) {
    const date = new Date();
    const pad = (num) => String(num).padStart(2, '0');
    const ms = String(date.getMilliseconds()).padStart(3, '0');
    const formatted = `${date.getFullYear()}${pad(date.getMonth() + 1)}${pad(date.getDate())}${pad(date.getHours())}${pad(date.getMinutes())}${pad(date.getSeconds())}${ms}`;
    return formatted ;
}

