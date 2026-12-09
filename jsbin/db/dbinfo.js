const configs = {
    local: { // localhost
      host: 'localhost',
      port: process.env.AQTDBPORT  ||'3306',
      user: process.env.AQTDBUSER || 'aqtusr',
      password: process.env.AQTDBPASS || 'Dawinit1!',
      database: process.env.AQTDBNAME || 'aqtdb',
      socketPath: '\\\\.\\pipe\\mysql',
      validationQuery : 'select 1', 
      testWhileIdle : true,
      bigIntAsNumber: true,
      insertIdAsNumber : true,
      decimalAsNumber : true,
      dateStrings : true ,
      timeBetweenEvictionRunsMillis : 3600000    },
    real: { // real server db info
      host: process.env.AQTDBIP  ?? '10.232.178.75',
      port: process.env.AQTDBPORT  ||'3306',
      user: process.env.AQTDBUSER || 'aqtusr',
      password: process.env.AQTDBPASS || 'Dawinit1!',
      database: process.env.AQTDBNAME || 'aqtdb',
      validationQuery : 'select 1', 
      testWhileIdle : true,
      bigIntAsNumber: true,
      insertIdAsNumber : true,
      decimalAsNumber : true,
      dateStrings : true ,
      supportBigNumbers: true,
      timeBetweenEvictionRunsMillis : 3600000
    },
    dev: { // dev server db info
      host: process.env.AQTDBIP  || '10.232.178.75',
      port: process.env.AQTDBPORT  ||'3306',
      user: process.env.AQTDBUSER || 'aqtusr',
      password: process.env.AQTDBPASS || 'Dawinit1!',
      database: process.env.AQTDBNAME || 'aqtdb',
      validationQuery : 'select 1', 
      testWhileIdle : true,
      bigIntAsNumber: true,
      insertIdAsNumber : true,
      decimalAsNumber : true,
      dateStrings : true ,
      timeBetweenEvictionRunsMillis : 3600000
    }
  };

let config = configs.real ;
if ( process.env.AQTMODE === 'dev')  {
  config = onfigs.dev ;
} else if ( process.env.AQTMODE === 'local')  {
  config = configs.local ;
} ;

module.exports = config ;