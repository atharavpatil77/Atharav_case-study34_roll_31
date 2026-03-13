// ─────────────────────────────────────────────────────────────────────────────
// errorHandler.js — global Express error-handling middleware.
//
// All errors thrown (or passed to next()) end up here, so every error
// response has a consistent JSON shape:
//   { success: false, message: "...", code: "..." }
// ─────────────────────────────────────────────────────────────────────────────

'use strict';

const { isDev } = require('../config/config');

// ── Named error types used throughout the codebase ────────────────────────────

class AppError extends Error {
  constructor(message, statusCode = 500, code = 'INTERNAL_ERROR') {
    super(message);
    this.statusCode = statusCode;
    this.code = code;
    this.isOperational = true;
  }
}

class CityNotFoundError extends AppError {
  constructor(city) {
    super(`City "${city}" was not found. Please check the spelling.`, 404, 'CITY_NOT_FOUND');
  }
}

class InvalidApiKeyError extends AppError {
  constructor() {
    super(
      'Invalid API key. Set a valid OPENWEATHER_API_KEY in your .env file.',
      401,
      'INVALID_API_KEY'
    );
  }
}

class RateLimitError extends AppError {
  constructor() {
    super('OpenWeatherMap API rate limit exceeded. Try again later.', 429, 'RATE_LIMIT_EXCEEDED');
  }
}

class NetworkError extends AppError {
  constructor() {
    super('Unable to reach the weather service. Check your internet connection.', 503, 'NETWORK_ERROR');
  }
}

class MissingParamError extends AppError {
  constructor(param) {
    super(`Missing required query parameter: "${param}".`, 400, 'MISSING_PARAM');
  }
}

// ── Global error handler ──────────────────────────────────────────────────────

// eslint-disable-next-line no-unused-vars
function errorHandler(err, req, res, next) {
  const statusCode = err.statusCode || 500;
  const code       = err.code       || 'INTERNAL_ERROR';
  const message    = err.isOperational
    ? err.message
    : 'An unexpected server error occurred.';

  // In development, log the full stack
  if (isDev) {
    console.error('\x1b[31m[ERROR]\x1b[0m', err.stack || err.message);
  }

  res.status(statusCode).json({
    success: false,
    code,
    message,
    ...(isDev && !err.isOperational && { stack: err.stack }),
  });
}

// ── 404 handler (must be registered AFTER all routes) ─────────────────────────

function notFoundHandler(req, res) {
  res.status(404).json({
    success: false,
    code: 'NOT_FOUND',
    message: `Route ${req.method} ${req.originalUrl} does not exist.`,
  });
}

module.exports = {
  errorHandler,
  notFoundHandler,
  AppError,
  CityNotFoundError,
  InvalidApiKeyError,
  RateLimitError,
  NetworkError,
  MissingParamError,
};
