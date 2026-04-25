'use strict';

/**
 * Math utility functions used across the application.
 */

function add(a, b) {
  if (typeof a !== 'number' || typeof b !== 'number') throw new TypeError('Arguments must be numbers');
  return a + b;
}

function subtract(a, b) {
  if (typeof a !== 'number' || typeof b !== 'number') throw new TypeError('Arguments must be numbers');
  return a - b;
}

function multiply(a, b) {
  if (typeof a !== 'number' || typeof b !== 'number') throw new TypeError('Arguments must be numbers');
  return a * b;
}

function divide(a, b) {
  if (typeof a !== 'number' || typeof b !== 'number') throw new TypeError('Arguments must be numbers');
  if (b === 0) throw new Error('Division by zero');
  return a / b;
}

function clamp(value, min, max) {
  return Math.min(Math.max(value, min), max);
}

module.exports = { add, subtract, multiply, divide, clamp };
