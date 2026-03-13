// ─────────────────────────────────────────────────────────────────────────────
// weatherRoutes.js — defines all /api/* route bindings.
// ─────────────────────────────────────────────────────────────────────────────

'use strict';

const { Router } = require('express');
const {
  getCurrentWeather,
  getForecast,
  getWeatherFull,
} = require('../controllers/weatherController');

const router = Router();

// ─────────────────────────────────────────────────────
// GET /api/weather?city=London
//   → current conditions for a city
// ─────────────────────────────────────────────────────
router.get('/weather', getCurrentWeather);

// ─────────────────────────────────────────────────────
// GET /api/forecast?city=London
//   → daily forecast (up to 7 days) for a city
// ─────────────────────────────────────────────────────
router.get('/forecast', getForecast);

// ─────────────────────────────────────────────────────
// GET /api/weather/full?city=London
//   → current + forecast in a single request
//   Used by Flutter to reduce round trips
// ─────────────────────────────────────────────────────
router.get('/weather/full', getWeatherFull);

module.exports = router;
