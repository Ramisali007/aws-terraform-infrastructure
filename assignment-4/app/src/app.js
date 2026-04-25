'use strict';

const express = require('express');
const healthRoutes = require('./routes/health');
const { validateInput } = require('./utils/validator');
const { appConfig } = require('./config');

const app = express();

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logging middleware
app.use((req, _res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path}`);
  next();
});

// Routes
app.use('/health', healthRoutes);

// GET /api/status
app.get('/api/status', (_req, res) => {
  res.json({
    service: appConfig.serviceName,
    version: appConfig.version,
    environment: appConfig.env,
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
  });
});

// POST /api/echo
app.post('/api/echo', (req, res) => {
  const { message } = req.body;
  const result = validateInput(message);
  if (!result.valid) {
    return res.status(400).json({ error: result.error });
  }
  return res.json({ echo: message, timestamp: new Date().toISOString() });
});

// 404 handler
app.use((_req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

// Global error handler
// eslint-disable-next-line no-unused-vars
app.use((err, _req, res, _next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Internal server error' });
});

module.exports = app;
