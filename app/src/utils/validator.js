'use strict';

/**
 * Input validation and sanitisation utilities.
 */

function validateInput(input) {
  if (input === null || input === undefined) return { valid: false, error: 'Input is required' };
  if (typeof input !== 'string') return { valid: false, error: 'Input must be a string' };
  if (input.trim().length === 0) return { valid: false, error: 'Input cannot be empty' };
  if (input.length > 1000) return { valid: false, error: 'Input exceeds maximum length of 1000 characters' };
  return { valid: true };
}

function validateEmail(email) {
  const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return re.test(email);
}

function sanitizeString(str) {
  if (typeof str !== 'string') return '';
  return str.replace(/[<>'"]/g, '').trim();
}

module.exports = { validateInput, validateEmail, sanitizeString };
