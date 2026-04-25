'use strict';

const request = require('supertest');
const app = require('../../src/app');

describe('Integration: Full API Flow', () => {
  let server;

  beforeAll((done) => { server = app.listen(0, done); });
  afterAll((done) => { server.close(done); });

  test('health → ready → live lifecycle passes', async () => {
    const h = await request(server).get('/health');
    expect(h.statusCode).toBe(200);
    expect(h.body.status).toBe('healthy');

    const r = await request(server).get('/health/ready');
    expect(r.statusCode).toBe(200);
    expect(r.body.status).toBe('ready');

    const l = await request(server).get('/health/live');
    expect(l.statusCode).toBe(200);
    expect(l.body.status).toBe('alive');
  });

  test('echo validates and reflects input correctly', async () => {
    const valid = await request(server).post('/api/echo').send({ message: 'integration test' });
    expect(valid.statusCode).toBe(200);
    expect(valid.body.echo).toBe('integration test');

    const invalid = await request(server).post('/api/echo').send({ message: '' });
    expect(invalid.statusCode).toBe(400);
    expect(invalid.body).toHaveProperty('error');
  });
});
