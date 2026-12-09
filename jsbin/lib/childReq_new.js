/*
  { tcode, loop , cond, limit, dbskip, interval,jobId }
*/

"use strict";
const { fork } = require('child_process');
const logLabel = { label: 'childReq' };
let logger;
class childReq {
  constructor(param) {
    logger = param.logger;
    this.aqttype = param.aqttype;
    this.cnt = 0, this.ucnt = 0, this.ecnt = 0;
    this.childs = [];
    this.startix = 0;
    if (this.aqttype === 'TCP')
      this.TYPEF = '/tcpRequest3.js';
    else if (this.aqttype === 'UDP')
      this.TYPEF = '/udpRequest3.js';
    else
      this.TYPEF = '/httpRequest3.js';
  }
  nsleep(ms) {
    const endt = process.hrtime.bigint() + BigInt(ms * 1_000_000);
    while (process.hrtime.bigint() < endt) { };
  }

  sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
  isReady() {
    return this.childs.length;
  }

  async child_send(sdata) {
    while (this.childs.length > 0) {
      this.startix = (this.startix == 0 ? -1 : 0 );
      const ix = this.childs.findIndex(t => t.busy == 0  , this.startix);
      if (ix > -1) {
        const th = this.childs[ix];
        th.busy = 1;
        this.cnt++;
        th.wkthread.send(sdata);
        return;
      }
      await this.sleep(0);
    }
  }
  getcnt() {
    return { cnt: this.cnt, ecnt: this.ecnt, ucnt: this.ucnt };
  }
  childs_start (param) {
    logger.info(`childReq start `,logLabel);
    //      logger.info(`tnum : ${param.tnum}`) ;

    if (param.tnum < 1) param.tnum = 1;
    for (let i = 0; i < param.tnum; i++) {

      const wkthread = fork(__dirname + this.TYPEF, [JSON.stringify(param)]) ;
      wkthread.on('close', () => {
          const i = this.childs.findIndex(w => w.wkthread == wkthread);
          if (i !== -1) this.childs.splice(i, 1);

          // console.log(PGNM, i, `Thread exiting, ${childs.length} running...`);
          if (this.childs.length == 0) {
            logger.info(`${this.aqttype} ${this.cnt} read, ${this.ecnt} error`,logLabel);
          }
        });
      wkthread.on('error', async (err) => {
        logger.info(`${this.aqttype} child error: ${err}`,logLabel);
      });
      wkthread.on('message', (dat) => {
        // console.log(PGNM, "Thread data ", dat);
        if (dat?.svCook) {
          this.childs.forEach(t => t.wkthread.send(dat));
          return;
        }
        dat?.ok && this.ucnt++;
        dat?.err && this.ecnt++;
        for (const w of this.childs) { if (w.id == wkthread.pid ) { w.busy = 0; break; } }
      });
      wkthread.on('disconnect',  () => {
        logger.info(`${this.aqttype} child disconnect: ${wkthread.pid}`,logLabel);
      });

      this.childs.push({ id: wkthread.pid, busy: 1, wkthread });
    }
    logger.info(`${this.aqttype} childs: ${this.childs.length} start`,logLabel);

  }

  async childs_end () {

    for (let i = 0; i < 8; i++) {
        for (const v of this.childs) { 
          try {
          if (!v.busy)  v.wkthread.send('shutdown');
          } catch (e) {
            logger.error(e,logLabel);
          }
        }
        await this.sleep(500);
    }
    
    await this.sleep(10000);

    for (const v of this.childs) { 
      try {
        v.wkthread.send('shutdown');
        v.wkthread.kill('SIGKILL') ;
      } catch (e) {
        logger.error(e,logLabel);
      }
    }
    
  }
}

module.exports = childReq;