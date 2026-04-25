'use strict';

const request = require('supertest');
const app = require('../../src/app');

describe('Integration: Health & Status Endpoint Contract', () => {
  let server;

  beforeAll((done) => { server = app.listen(0, done); });
  afterAll((done) => { server.close(done); });

  test('GET /api/status matches expected schema', async () => {
    const res = await request(server).get('/api/status');
    expect(res.statusCode).toBe(200);
    expect(res.body).toMatchObject({
      service:     expect.any(String),
      version:     expect.any(String),
      environment: expect.any(String),
      uptime:      expect.any(Number),
      timestamp:   expect.any(String),
    });
  });

  test('timestamp in /health response is a valid ISO date', async () => {
    const res = await request(server).get('/health');
    expect(res.statusCode).toBe(200);
    const ts = new Date(res.body.timestamp);
    expect(ts.toString()).not.toBe('Invalid Date');
  });
});
