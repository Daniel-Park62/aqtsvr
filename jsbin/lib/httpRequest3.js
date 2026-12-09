"use strict";

const iconv = require('iconv-lite');
// const { http } = require('follow-redirects');
const {getCon} = require('../db/db_con1');

const logger = require('./logs/aqtLogger');

const logLabel = { label: 'httpRequest' };
let con, dbchk;
process.on('SIGTERM', () => endProc() );
process.on('uncaughtException', (err) => { logger.error(`${process.pid} - ${err}`, logLabel) });
(async () => {
  con = await getCon();
  logger.info(`HTTP Request Ready ,pid:${process.pid}`, logLabel);
  process.send({ ready: 1 });
  dbchk = setInterval(() => con.ping() , 20 * 60_000) ;
})();
const ckMap = new Map();

const param = JSON.parse(process.argv[2]);
//  console.log("### param func2: ", param.func2) ;
//  console.log("### param func3: ", param.func3) ;
const funcBefore = param.func2 ? new Function('xargs', 'fargs', param.func2) : null;
const funcAfter = param.func3 ? new Function('xargs', 'fargs', param.func3) : null;

const funcArg = param.func1res || {};

function endProc() {
  if (con) con.end();
  if (dbchk > 0) clearInterval(dbchk);
  process.exit(0);
}

process.on('message', async (pkey) => {
  if (pkey?.svCook) {
    saveCookie(pkey.svCook, pkey.svKey);
    return;
  }
  if (pkey === 'shutdown') { endProc() ; return;}
  if (!con) con = await getCon();
  con.ping();
  try {
    const row = await con.query(`SELECT t.tcode,t.appid, t.pkey, cmpid,o_stime, if( IFNULL(thost,'')>'',thost ,dstip) dstip,
      if (t.tcode rlike '^[ML]S%', (SELECT PORT FROM tmcaport WHERE syscd = SUBSTR(t.sdata,198,3) AND proto = '1' limit 1),tport) mcaport,
      if( IFNULL(tport,0)>0, tport, dstport) dstport,uri,method,params, headers, o_sdata sdata, rlen , 
      ifnull(encval,'') encval 
     FROM vtcppacket t  where t.pkey = ? `, [pkey]) ;
     if (row) {
        dataHandle(row[0]) ;
     } else {
      logger.error(`Not Found : ${pkey} `,logLabel);
      process.send({ err: 1 });
     }
  } catch (err) {
    logger.error(`error: ${pkey} - ${err}`, logLabel);
    process.send({ err: 1 });
  }

});

function dataHandle(rdata) {
  if (funcBefore) funcBefore(rdata, funcArg);
  // let sdataStr = rdata?.encval > " " ? iconv.decode(rdata.sdata, rdata.encval).toString() : rdata.sdata.toString();
  let sdataStr =  rdata?.sdata || Buffer.from('');

  logger.debug(`check buffer:${Buffer.isBuffer(sdataStr)}`, logLabel) ;

  /* let uri = /^(GET|POST|DELETE|PUT|PATCH)\s+(\S+)\s/s.exec(sdataStr)[2]; */
  let uri = rdata.uri;
  if (uri.indexOf('%') == -1) uri = encodeURI(uri);
  /* 
    if (/[^a-z0-9\:\/\?\#\[\]\@\!\$\&\'\(\)\*\+\,\;\=\.\-\_\~\%]/i.test(uri)) {
      rdata.encval = 'euc-kr';
      sdataStr = iconv.decode(rdata.sdata, 'EUC-KR').toString();
      uri = /^(GET|POST|DELETE|PUT|PATCH)\s+(\S+)\s/s.exec(sdataStr)[2];
      uri = encodeURI(iconv.encode(uri, 'EUC-KR'));
    }
   */
  if (/[^a-z0-9\:\/\?\#\[\]\@\!\$\&\'\(\)\*\+\,\;\=\.\-\_\~\%]/i.test(uri)) {

    logger.warn(`${rdata.tcode} ** inValid URI : ${uri} , uid=${rdata.pkey}`, logLabel);
    process.send({ ready: 1 });
    return;
  }
  const options = {
    method: rdata.method,
    signal: AbortSignal.timeout(param.aqttimeout) ,
    headers: {
      // connection: "keep-alive",
    },
  };
  const shead = rdata.headers;

  const shead2 = shead.split('\r\n');
  let new_shead = "";
  for (const v of shead2) {
    const kv = v.split(':');
    // if (/(Content-Type|Referer|upgrade-Insecure-Requests|Accept|Cookie)/.test(kv[0])) {
    if (! /^(GET|POST|DELETE|PUT|PATCH|Host)\b/i.test(kv[0])) {
      let val = kv.slice(1).join(':').trim();
      if (/^Cookie/i.test(kv[0])) val = change_cookie(val);
      if (/^X-WebLogic-Force-JVMID/i.test(kv[0])) {
        const sv_ck = ckMap.get(rdata.dstip + ":" + rdata.dstport);
        TOPL: for (const k in sv_ck) {
          const re = new RegExp("^" + k);
          if (!re.test(uri)) continue;
          for (const k2 in sv_ck[k]) {
            if (/jsessionid|user\.info/i.test(k2)) {
              const lval = sv_ck[k][k2].split('!')[1];
              val = lval || val;
              break TOPL;
            }
          }
        }
      }
      if (/^Referer/i.test(kv[0])) {
        const re = new RegExp("(https?://).*?/");
        val = val.replace(re, "$1" + rdata.dstip + ':' + rdata.dstport + '/');
      }
      if (kv[0]?.length > 0) {
        options.headers[kv[0]] = val;
        new_shead += kv[0] + ': ' + val + '\r\n';
      }
    }
  };
  // if (rdata.method !== 'GET') options.headers['Content-Length'] = Buffer.byteLength(sdataStr);
  // logger.info(`content-length:${options.headers['Content-Length']} `,logLabel);
  const stimem = performance.now();
  const stime = (new Date()).getTime() / 1000;
  const stimefl = getStrDate(stime);
  if (sdataStr?.length > 0) {
    if (sdataStr.length > 221 && uri === '/' && /\d{8}/.test(sdataStr.toString().substr(0,8)) ) 
      options.body = Buffer.concat([ sdataStr.slice(0,205) , Buffer.from(stimefl) , sdataStr.slice(222)]) ;
    else {
      options.body = sdataStr.toString().replace(/(?<="TLM_REQ_DTM":")\d*?(?=")/,stimefl);
      if (rdata?.encval > " " ) options.body = iconv.encode(options.body,rdata.encval);
      
    }
  }
  if (/^[LM]S/.test(rdata.tcode) && rdata.mcaport ) rdata.dstport = rdata.mcaport ; // mca 시스템별 port
  let auri = `http://${rdata.dstip}:${rdata.dstport}${uri}`;
  if (rdata.params?.length > 0) auri += `?${rdata.params}`;
  logger.info(`uri : ${rdata.method} ${auri}  id=${rdata.pkey} `, logLabel);
  // logger.info(`${JSON.stringify(options.headers)}`,logLabel) ;
  fetch(auri, options)
    .then(async (res) => {
      let resHs = '' ;  // `HTTP/1.1 ${res.status} ${res.statusText}\r\n`;
      // logger.info(`Res : ${res.headers.get("content-type")}  `);
      /*
          if (res.getHeader("set-cookie") && res.getHeader("set-cookie").length > 0) {
              process.send({ svCook: res.getHeader("set-cookie") , svKey: rdata.dstip + ":" + rdata.dstport });
          } */
      res.headers.forEach((value, key) => {
        resHs += key + ': ' + value + '\r\n';
      });
      const contentType = res.headers.get('content-type');
      let recvData, rDatas;
      // application/x-msdownload 또는 바이너리 파일인 경우
      if (res.ok) {
        recvData = await res.arrayBuffer();
        rDatas = Buffer.from(recvData) ;
        /*
        if (contentType === 'application/json') {
          recvData = await res.json();
          rDatas = Buffer.from(JSON.stringify(recvData));
        } else {
          recvData = await res.text();
          rDatas = Buffer.from(recvData) ;
        }
          */
      }
      // res.setEncoding('utf8');
      let errtext = res.ok ? '' : res.statusText;
      // res.once('readable', () => {
      //   stime = moment() ;
      // }) ;
      if (param.dbskip) {
        process.send({ ready: 1 });
        return ;
      }
      const rtimem = performance.now();
      const svctime = (rtimem - stimem) / 1000;
      const rtime = stime + svctime;
      
      rdata.rlen = res.headers['content-length'] ?? rDatas?.length ?? 0 ;
      //         logger.info(` ${stime.toSqlfmt()} ${rtime.toSqlfmt()} ${svctime} id=${rdata.pkey} Recv len=${rsz} ` );
      rdata.rdata = rDatas;
      rdata.rtime = new Date(rtime * 1000);
      rdata.rcode = res.status;
      if (funcAfter) funcAfter(rdata, funcArg);
      con.query(`INSERT INTO tresult
                  (pkey, jobid, tlabel, cmpid, stime, rtime, elapsed,  rcode,  rdata, errinfo, rlen,rhead) 
                  values (?,?,?,?,from_unixtime(?),from_unixtime(?),?,?,?,'',?,?)
                  on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed),cmpid=values(cmpid)
                    ,rcode=values(rcode),rdata=values(rdata),errinfo=values(errinfo),rlen=values(rlen),rhead=values(rhead)
                    ,sflag=${res.status>399 ? '2':'1'}`,
        [rdata.pkey, param.jobId, rdata.dstip,rdata.cmpid, stime, rtime, svctime, res.status, rDatas, rdata.rlen, resHs])
        .catch(err => {
          logger.error(`insert tresult: ${rdata.pkey} ${err.message}`, logLabel);
        });

      con.query(`UPDATE vpacket SET 
                    rdata = ?, headers = ?, stime = from_unixtime(?), rtime = from_unixtime(?), 
                     elapsed = ?, rcode = ? ,errinfo=?,rhead = ?, rlen = ?  where pkey = ? `
        , [rDatas, new_shead, stime, rtime, svctime, res.status, res.statusText, resHs, rdata.rlen, rdata.pkey])
        .catch(err => {
          logger.error(`update error:${rdata.pkey} ${err.message}`, logLabel);
          process.send({ err: 1 });
        })
      .then(() => {
        if (process.send && process.connected )
          process.send({ ok: 1 }) 
        else {
          logger.error('IPC chnnel disconnected!!',logLabel);
          process.exit(1);
        }
      });

    })
    .catch((e) => {
      logger.error(`${e.message} id:${rdata.pkey} uri:${auri}`, logLabel);
      logger.error(e,logLabel);
      const rtimem = performance.now();
      const svctime = (rtimem - stimem) / 1000;
      const rtime = stime + svctime;

    con.query(`INSERT INTO tresult
                  (pkey, jobid, tlabel, cmpid, stime, rtime, elapsed,  rcode,  errinfo, sflag) 
                  values (?,?,?,?,from_unixtime(?),from_unixtime(?),?,?,left(?,198),'2')
                  on duplicate key update stime=values(stime),rtime=values(rtime),elapsed=values(elapsed)
                    ,rcode=values(rcode),errinfo=values(errinfo),sflag='2'`,
      [rdata.pkey, param.jobId, rdata.dstip,rdata.cmpid, stime, rtime, svctime, 999, e.name === 'TimeoutError' ? 'Time Out.': e.message])
      .catch(err => {
        logger.error(`insert tresult: ${rdata.pkey} ${err.message}`, logLabel);
      });

      con.query(`UPDATE vpacket SET 
                    headers = ?,  stime = from_unixtime(?), rtime = from_unixtime(?),  elapsed = ?,
                    rcode = ? , errinfo = left(?,198)  where pkey = ?`
        , [new_shead, stime, rtime, svctime, 999, e.message, rdata.pkey])
        .catch(err => logger.error(`update error: ${rdata.pkey} ${err.message}`, logLabel));
      if (process.send && process.connected )
        process.send({ err: 1 }) 
      else {
        logger.error('IPC chnnel disconnected!!');
        process.exit(1);
      }
    });

  function change_cookie(odata) {
    const ckData = parseCookies(odata);
    const sv_ck = ckMap.get(rdata.dstip + ":" + rdata.dstport);
    for (const k in sv_ck) {
      const re = new RegExp("^" + k);
      // console.log("###", k, uri);
      if (!re.test(uri)) continue;
      for (const k2 in sv_ck[k]) {
        if (/Expires|path|HttpOnly|Max-Age|Domain|SameSite/i.test(k2)) continue;
        if (ckData[k2]) ckData[k2] = sv_ck[k][k2];
      }
    }
    let newVal = '';
    for (const [k, v] of Object.entries(ckData)) newVal += k + '=' + v + ';';
    return newVal;
  }
}
function parseCookies(cookie = '') {
  // console.log("cookie : ",cookie);
  return cookie
    .split(';')
    .map(v => v.split('='))
    .map(([k, ...vs]) => [k, vs.join('=')])
    .reduce((acc, [k, v]) => {
      acc[k.trim()] = v; // decodeURIComponent(v);
      return acc;
    }, {});
}
function saveCookie(cook, svkey) {
  if (typeof cook !== 'string') return;
  const ckData = parseCookies(cook);
  const path = ckData.Path || '/';
  let sv_ckData = ckMap.get(svkey) || {};
  let xdata = sv_ckData[path] || {};
  for (const k in ckData) {
    if (/Path|HttpOnly|Secure/.test(k)) continue;
    xdata[k] = ckData[k];
  }
  sv_ckData[path] = xdata;
  ckMap.set(svkey, sv_ckData);
}

function getStrDate(stime) {
    const date = new Date();
    const pad = (num) => String(num).padStart(2, '0');
    const ms = String(date.getMilliseconds()).padStart(3, '0');
    const formatted = `${date.getFullYear()}${pad(date.getMonth() + 1)}${pad(date.getDate())}${pad(date.getHours())}${pad(date.getMinutes())}${pad(date.getSeconds())}${ms}`;
    return formatted ;
}
