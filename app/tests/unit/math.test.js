'use strict';

const { add, subtract, multiply, divide, clamp } = require('../../src/utils/math');

describe('Unit: Math Utils', () => {
  describe('add()', () => {
    test('adds two positive numbers', () => expect(add(2, 3)).toBe(5));
    test('adds negative numbers', () => expect(add(-1, -1)).toBe(-2));
    test('throws TypeError for non-numbers', () => expect(() => add('a', 1)).toThrow(TypeError));
  });

  describe('subtract()', () => {
    test('subtracts correctly', () => expect(subtract(10, 4)).toBe(6));
    test('throws TypeError for non-numbers', () => expect(() => subtract(null, 1)).toThrow(TypeError));
  });

  describe('multiply()', () => {
    test('multiplies two numbers', () => expect(multiply(3, 4)).toBe(12));
    test('multiplies by zero', () => expect(multiply(5, 0)).toBe(0));
    test('throws TypeError for non-numbers', () => expect(() => multiply('x', 2)).toThrow(TypeError));
  });

  describe('divide()', () => {
    test('divides correctly', () => expect(divide(10, 2)).toBe(5));
    test('throws on division by zero', () => expect(() => divide(5, 0)).toThrow('Division by zero'));
    test('throws TypeError for non-numbers', () => expect(() => divide('a', 2)).toThrow(TypeError));
  });

  describe('clamp()', () => {
    test('clamps above max', () => expect(clamp(15, 0, 10)).toBe(10));
    test('clamps below min', () => expect(clamp(-5, 0, 10)).toBe(0));
    test('keeps value in range', () => expect(clamp(5, 0, 10)).toBe(5));
  });
});
