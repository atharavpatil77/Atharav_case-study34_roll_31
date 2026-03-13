// ─────────────────────────────────────────────────────────────────────────────
// config.js — centralises all environment-variable access.
// All other files import from here; they never call process.env directly.
// ─────────────────────────────────────────────────────────────────────────────

'use strict';

require('dotenv').config();

function required(key) {
  const value = process.env[key];
  if (!value || value === 'YOUR_API_KEY_HERE') {
    console.warn(
      `\x1b[33m[CONFIG] WARNING: "${key}" is not set. ` +
      `Set it in your .env file before making real API calls.\x1b[0m`
    );
  }
  return value || '';
}

const config = {
  // ── Server ──────────────────────────────────────────────────────────────────
  port: parseInt(process.env.PORT, 10) || 5000,
  nodeEnv: process.env.NODE_ENV || 'development',
  isDev: (process.env.NODE_ENV || 'development') === 'development',

  // ── OpenWeatherMap ──────────────────────────────────────────────────────────
  openWeather: {
    apiKey: required('OPENWEATHER_API_KEY'),
    baseUrl: process.env.OPENWEATHER_BASE_URL || 'https://api.openweathermap.org/data/2.5',
    units: process.env.UNITS || 'metric',
    iconBaseUrl: 'https://openweathermap.org/img/wn',
  },

  // ── CORS ────────────────────────────────────────────────────────────────────
  corsOrigin: process.env.CORS_ORIGIN || '*',

  // ── Rate limiting ───────────────────────────────────────────────────────────
  rateLimit: {
    windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS, 10) || 15 * 60 * 1000,
    max: parseInt(process.env.RATE_LIMIT_MAX, 10) || 100,
  },
};

module.exports = config;
