'use strict';

const { validateInput, validateEmail, sanitizeString } = require('../../src/utils/validator');

describe('Unit: Validator Utils', () => {
  describe('validateInput()', () => {
    test('returns invalid for null', () => expect(validateInput(null).valid).toBe(false));
    test('returns invalid for undefined', () => expect(validateInput(undefined).valid).toBe(false));
    test('returns invalid for empty string', () => expect(validateInput('').valid).toBe(false));
    test('returns invalid for whitespace-only string', () => expect(validateInput('   ').valid).toBe(false));
    test('returns invalid for non-string (number)', () => expect(validateInput(123).valid).toBe(false));
    test('returns invalid for string over 1000 chars', () => expect(validateInput('a'.repeat(1001)).valid).toBe(false));
    test('returns valid for normal string', () => expect(validateInput('hello world').valid).toBe(true));
    test('error message present on invalid', () => expect(validateInput(null).error).toBeDefined());
  });

  describe('validateEmail()', () => {
    test('validates correct email', () => expect(validateEmail('test@example.com')).toBe(true));
    test('rejects email without @', () => expect(validateEmail('notanemail')).toBe(false));
    test('rejects email without domain', () => expect(validateEmail('test@')).toBe(false));
  });

  describe('sanitizeString()', () => {
    test('removes < and > characters', () => expect(sanitizeString('<script>')).toBe('script'));
    test('removes single quotes', () => expect(sanitizeString("it's")).toBe('its'));
    test('trims whitespace', () => expect(sanitizeString('  hello  ')).toBe('hello'));
    test('returns empty string for non-string input', () => expect(sanitizeString(null)).toBe(''));
    test('returns empty string for number input', () => expect(sanitizeString(42)).toBe(''));
  });
});
