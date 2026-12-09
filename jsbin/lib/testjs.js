// const { getCon } = require('../db/db_con1');
const aqtdb = require('../db/db_con');

function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}
async function nsleep(ms) {
  const endt = process.hrtime.bigint() + BigInt(ms * 1_000_000);
  while (process.hrtime.bigint() < endt) { };
}

async function main() {
    const con = await aqtdb.getConnection() ;
    const rows = con.query(`SELECT t.pkey,stime,proto FROM ttcppacket t  limit 20000`) ; 
    // console.log('length', rows.length);
    // const intconR = setInterval(async () => {
    //   try {
    //     await con.ping();
    //   } catch (err) {
    //     console.error(`Ping failed: ${err.message}`);
    //   }
    // }, 3 * 1000);
    let cnt=0;
    console.time('Etrace');
    try {
      for await (const row of rows) {
        cnt++;
        await sleep(100);
        console.info(row.pkey, cnt);
      };
    } catch (err) {
      console.error(`Processing error: ${err.message}`);
      console.timeEnd('Etrace') ;
    }
    finally {
      // clearInterval(intconR);
      con.end();
    }
  }

  (async () => await main())() ;
