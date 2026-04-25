'use strict';

const request = require('supertest');
const app = require('../../src/app');

describe('Unit: Health Routes', () => {
  test('GET /health returns healthy status with required fields', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('healthy');
    expect(res.body).toHaveProperty('service');
    expect(res.body).toHaveProperty('version');
    expect(res.body).toHaveProperty('timestamp');
  });

  test('GET /health/ready returns ready status with checks object', async () => {
    const res = await request(app).get('/health/ready');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('ready');
    expect(res.body.checks).toHaveProperty('server', true);
    expect(res.body.checks).toHaveProperty('memory');
  });

  test('GET /health/live returns alive status', async () => {
    const res = await request(app).get('/health/live');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('alive');
  });
});
