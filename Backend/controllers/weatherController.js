// ─────────────────────────────────────────────────────────────────────────────
// weatherController.js — request handlers for /api/weather and /api/forecast.
//
// Each handler:
//   1. Validates the incoming request
//   2. Calls the service layer
//   3. Transforms the response via formatters
//   4. Sends clean JSON back to the Flutter client
//   5. Passes any errors to the global error handler via next()
// ─────────────────────────────────────────────────────────────────────────────

'use strict';

const { fetchCurrentWeather, fetchForecast } = require('../services/weatherService');
const { formatCurrentWeather, formatForecast } = require('../utils/formatters');
const { MissingParamError } = require('../middleware/errorHandler');

// ── Helper: send a success envelope ──────────────────────────────────────────

const ok = (res, data, statusCode = 200) =>
  res.status(statusCode).json({ success: true, data });

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/weather?city=London
//
// Response:
//   { success: true, data: { city, country, temperature, humidity, ... } }
// ─────────────────────────────────────────────────────────────────────────────

async function getCurrentWeather(req, res, next) {
  try {
    const city = (req.query.city || '').trim();
    if (!city) throw new MissingParamError('city');

    const rawData     = await fetchCurrentWeather(city);
    const formattedData = formatCurrentWeather(rawData);

    ok(res, formattedData);
  } catch (err) {
    next(err);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/forecast?city=London
//
// Response:
//   { success: true, data: { city, country, forecast: [ DailyForecast, ... ] } }
// ─────────────────────────────────────────────────────────────────────────────

async function getForecast(req, res, next) {
  try {
    const city = (req.query.city || '').trim();
    if (!city) throw new MissingParamError('city');

    const rawData       = await fetchForecast(city);
    const formattedData = formatForecast(rawData);

    ok(res, formattedData);
  } catch (err) {
    next(err);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/weather/full?city=London   (current + forecast in one round trip)
//
// Fires both requests concurrently to reduce latency.
// ─────────────────────────────────────────────────────────────────────────────

async function getWeatherFull(req, res, next) {
  try {
    const city = (req.query.city || '').trim();
    if (!city) throw new MissingParamError('city');

    const [rawCurrent, rawForecast] = await Promise.all([
      fetchCurrentWeather(city),
      fetchForecast(city),
    ]);

    ok(res, {
      current:  formatCurrentWeather(rawCurrent),
      forecast: formatForecast(rawForecast),
    });
  } catch (err) {
    next(err);
  }
}

module.exports = { getCurrentWeather, getForecast, getWeatherFull };
