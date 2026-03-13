// ─────────────────────────────────────────────────────────────────────────────
// weatherService.js — all outbound HTTP calls to OpenWeatherMap.
// Translates Axios/HTTP errors into typed AppErrors.
// ─────────────────────────────────────────────────────────────────────────────

'use strict';

const axios = require('axios');
const config = require('../config/config');
const {
  CityNotFoundError,
  InvalidApiKeyError,
  RateLimitError,
  NetworkError,
  AppError,
} = require('../middleware/errorHandler');

// ── Axios instance pre-configured for OWM ────────────────────────────────────

const owmClient = axios.create({
  baseURL: config.openWeather.baseUrl,
  timeout: 10_000,
  params: {
    appid: config.openWeather.apiKey,
    units: config.openWeather.units,
  },
});

// ── Shared error translator ───────────────────────────────────────────────────

function translateAxiosError(err, city) {
  if (err.response) {
    const status = err.response.status;

    if (status === 401) throw new InvalidApiKeyError();
    if (status === 404) throw new CityNotFoundError(city);
    if (status === 429) throw new RateLimitError();

    throw new AppError(
      `OpenWeatherMap returned an unexpected error (HTTP ${status}).`,
      502,
      'UPSTREAM_ERROR'
    );
  }

  if (err.request) {
    // Request was made but no response received (network issue / timeout)
    throw new NetworkError();
  }

  // Something else went wrong building the request
  throw new AppError(err.message, 500, 'REQUEST_BUILD_ERROR');
}

// ─────────────────────────────────────────────────────────────────────────────
// fetchCurrentWeather(city) → raw OWM /weather response body
// ─────────────────────────────────────────────────────────────────────────────

async function fetchCurrentWeather(city) {
  try {
    const { data } = await owmClient.get('/weather', {
      params: { q: city.trim() },
    });
    return data;
  } catch (err) {
    translateAxiosError(err, city);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// fetchForecast(city) → raw OWM /forecast response body (5-day / 3-hour)
// ─────────────────────────────────────────────────────────────────────────────

async function fetchForecast(city) {
  try {
    const { data } = await owmClient.get('/forecast', {
      params: {
        q:   city.trim(),
        cnt: 40, // maximum = 5 days × 8 three-hour slots
      },
    });
    return data;
  } catch (err) {
    translateAxiosError(err, city);
  }
}

module.exports = { fetchCurrentWeather, fetchForecast };
