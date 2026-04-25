'use strict';

const app = require('./app');
const { appConfig } = require('./config');

const PORT = appConfig.port;

const server = app.listen(PORT, () => {
  console.log(`[${appConfig.serviceName}] v${appConfig.version} running on port ${PORT} [${appConfig.env}]`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received – shutting down gracefully');
  server.close(() => process.exit(0));
});

module.exports = server;
