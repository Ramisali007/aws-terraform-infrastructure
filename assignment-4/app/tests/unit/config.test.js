'use strict';

const { appConfig } = require('../../src/config');

describe('Unit: App Config', () => {
  test('serviceName is a non-empty string', () => {
    expect(typeof appConfig.serviceName).toBe('string');
    expect(appConfig.serviceName.length).toBeGreaterThan(0);
  });

  test('version is a non-empty string', () => {
    expect(typeof appConfig.version).toBe('string');
    expect(appConfig.version.length).toBeGreaterThan(0);
  });

  test('port is a positive integer', () => {
    expect(typeof appConfig.port).toBe('number');
    expect(appConfig.port).toBeGreaterThan(0);
    expect(Number.isInteger(appConfig.port)).toBe(true);
  });

  test('env is a string', () => {
    expect(typeof appConfig.env).toBe('string');
  });

  test('logLevel is a string', () => {
    expect(typeof appConfig.logLevel).toBe('string');
  });
});
