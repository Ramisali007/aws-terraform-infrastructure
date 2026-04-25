'use strict';

const express = require('express');
const { appConfig } = require('../config');

const router = express.Router();

// GET /health
router.get('/', (_req, res) => {
  res.json({
    status: 'healthy',
    service: appConfig.serviceName,
    version: appConfig.version,
    timestamp: new Date().toISOString(),
  });
});

// GET /health/ready
router.get('/ready', (_req, res) => {
  const memUsed = process.memoryUsage().heapUsed;
  const memLimit = 500 * 1024 * 1024; // 500 MB
  res.json({
    status: 'ready',
    checks: {
      server: true,
      memory: memUsed < memLimit,
    },
  });
});

// GET /health/live
router.get('/live', (_req, res) => {
  res.json({ status: 'alive' });
});

module.exports = router;
