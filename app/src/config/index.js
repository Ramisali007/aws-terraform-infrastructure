'use strict';

const appConfig = {
  serviceName: process.env.SERVICE_NAME || 'devops-app',
  version:     process.env.APP_VERSION  || '1.0.0',
  env:         process.env.NODE_ENV     || 'development',
  port:        parseInt(process.env.PORT, 10) || 3000,
  logLevel:    process.env.LOG_LEVEL    || 'info',
};

module.exports = { appConfig };
