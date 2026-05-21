
const {getCon} = require('./db/db_con1'); 
function sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
}
async function main() {
    const con = await getCon() ;
    let cc=0;
    con.query("select code from tmaster").then(row => console.log(row[0])) ;
    const cmd = "SELECT t.pkey,o_stime " +
<<<<<<< HEAD
    "FROM ttcppacket t join tmaster c on (t.tcode = c.code ) left join thostmap m on (t.tcode = m.tcode and t.appid = m.appid ) limit 1000" ;
    const func = async (x) => {return babo(x)} ;

    for await (const row of con.queryStream(cmd,{ highWaterMark: 100 })) {
=======
    "FROM ttcppacket t join tmaster c on (t.tcode = c.code ) left join thostmap m on (t.tcode = m.tcode and t.appid = m.appid ) limit 100" ;
    const func = async (x) => {return babo(x)} ;

    for await (const row of con.queryStream(cmd)) {
>>>>>>> a56b740163e18507235fa3e34566586ed8c89bb0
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