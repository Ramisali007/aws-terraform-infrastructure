'use strict';

const request = require('supertest');
const app = require('../../src/app');

describe('Unit: API Middleware & Routes', () => {
  test('returns 404 for unknown GET route', async () => {
    const res = await request(app).get('/no-such-route');
    expect(res.statusCode).toBe(404);
    expect(res.body).toHaveProperty('error');
  });

  test('GET /api/status returns all required fields', async () => {
    const res = await request(app).get('/api/status');
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('service');
    expect(res.body).toHaveProperty('version');
    expect(res.body).toHaveProperty('environment');
    expect(res.body).toHaveProperty('uptime');
    expect(res.body).toHaveProperty('timestamp');
  });

  test('POST /api/echo returns echoed message', async () => {
    const res = await request(app).post('/api/echo').send({ message: 'hello world' });
    expect(res.statusCode).toBe(200);
    expect(res.body.echo).toBe('hello world');
    expect(res.body).toHaveProperty('timestamp');
  });

  test('POST /api/echo rejects empty message with 400', async () => {
    const res = await request(app).post('/api/echo').send({ message: '' });
    expect(res.statusCode).toBe(400);
    expect(res.body).toHaveProperty('error');
  });

  test('POST /api/echo rejects null message with 400', async () => {
    const res = await request(app).post('/api/echo').send({ message: null });
    expect(res.statusCode).toBe(400);
  });
});
