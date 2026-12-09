#!/usr/bin/env node


const { parseArgs } = require('node:util');

// 1. 옵션 정의
const options = {
  help: {
    type: 'boolean',
    short: 'h', // 단축 옵션 (-h)
  },
  port: {
    type: 'string',
    short: 'p', // 단축 옵션 (-p)
  },
  output: {
    type: 'string',
    multiple: true, // 여러 번 지정 가능 (--output a --output b)
  },
};

// 2. 파싱 수행
try {
    
    const { values, positionals } = parseArgs({
      options,
      allowPositionals: true, // 일반 인자 허용
      args: process.argv.slice(2), // 명령어 뒤의 인자만 추출
    });
    
    console.log('Values:', values);
    console.log('Positionals:', positionals);
} catch (error) {
    console.log(error.message);
    process.exit(1);
}


const {getCon} = require('./db/db_con1'); 
function sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
}
async function main() {
    const con = await getCon() ;
    let cc=0;
    const row = await con.query("select pkey, sdata from tloaddata where slen > 700 limit 1");

    console.log( Buffer.isBuffer(row[0].sdata )) ;
    row[0].sdata.write('XX',0);
    console.log(  row[0].sdata.subarray(0,10).toString() ) ;
    const cmd = `SELECT t.pkey,o_stime 
     FROM tloaddata t join tmaster c on (t.tcode = c.code )  limit 10` ;
    const func = async (x) => {return babo(x)} ;

    for await (const row of con.queryStream(cmd,{ highWaterMark: 100 })) {
//		setImmediate( () => { console.log(row); con.resume()} );
    
        babo(++cc);
        console.log("### ", row.pkey, row.o_stime) ;
	}
    await babo(999) ;
    await func(888);
	con.end();
    console.log('th end');
}
function babo(c){
    console.debug("I am babo!!",c) ;
}
main() ;

/*
const { networkInterfaces } = require('os');

const nets = networkInterfaces();

for (const name of Object.keys(nets)) {
    for (const net of nets[name]) {
        // Skip over non-IPv4 and internal (i.e. 127.0.0.1) addresses
        if (net.family === 'IPv4' && !net.internal) {
            console.log(name ,net.address);
        }
    }
};

const tobj = JSON.parse(process.argv[2]) ;
console.log(tobj) ;
*/