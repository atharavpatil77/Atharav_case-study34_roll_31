// ─────────────────────────────────────────────────────────────────────────────
// formatters.js — transforms raw OpenWeatherMap responses into clean,
// Flutter-friendly JSON structures. No unnecessary fields are passed through.
// ─────────────────────────────────────────────────────────────────────────────

'use strict';

const { openWeather } = require('../config/config');

// ── Icon URL helper ───────────────────────────────────────────────────────────

const iconUrl = (code) =>
  `${openWeather.iconBaseUrl}/${code}@2x.png`;

// ── Wind degree → compass direction ──────────────────────────────────────────

const windDirection = (deg) => {
  if (deg == null) return 'N/A';
  const directions = ['N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
                      'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW', 'N'];
  return directions[Math.round(deg / 22.5) % 16];
};

// ── Unix timestamp → "HH:MM" (local time using city timezone offset) ──────────

const toTimeStr = (unix, timezoneOffsetSec) => {
  const utcMs = unix * 1000;
  const local = new Date(utcMs + timezoneOffsetSec * 1000);
  const hh = String(local.getUTCHours()).padStart(2, '0');
  const mm = String(local.getUTCMinutes()).padStart(2, '0');
  return `${hh}:${mm}`;
};

// ── Round to 1 decimal place ──────────────────────────────────────────────────

const round1 = (n) => Math.round(n * 10) / 10;

// ─────────────────────────────────────────────────────────────────────────────
// formatCurrentWeather(owmJson) → clean current-weather object
// ─────────────────────────────────────────────────────────────────────────────

function formatCurrentWeather(owm) {
  const { main, wind, weather, sys, visibility, dt, timezone } = owm;
  const w = weather[0];

  return {
    city:        owm.name,
    country:     sys.country,
    lat:         owm.coord?.lat ?? null,
    lon:         owm.coord?.lon ?? null,
    temperature: round1(main.temp),
    feelsLike:   round1(main.feels_like),
    tempMin:     round1(main.temp_min),
    tempMax:     round1(main.temp_max),
    humidity:    main.humidity,
    pressure:    main.pressure,
    windSpeed:   round1(wind.speed),
    windDeg:     wind.deg ?? 0,
    windDir:     windDirection(wind.deg),
    visibility:  visibility ?? 0,
    condition:   w.main,
    description: w.description,
    icon:        w.icon,
    iconUrl:     iconUrl(w.icon),
    sunrise:     sys.sunrise,
    sunriseTime: toTimeStr(sys.sunrise, timezone),
    sunset:      sys.sunset,
    sunsetTime:  toTimeStr(sys.sunset, timezone),
    timestamp:   dt,
    timezone:    timezone,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// formatForecast(owmJson) → array of DailyForecast objects
//
// OWM free tier provides 3-hour intervals for 5 days (≤40 data points).
// We group them by local calendar day, compute min/max, and pick the
// noon-closest slot as the representative for that day.
// ─────────────────────────────────────────────────────────────────────────────

function formatForecast(owm) {
  const city    = owm.city;
  const tz      = city.timezone; // seconds offset from UTC
  const rawList = owm.list;

  // ── Group 3-hour slots by local calendar date (YYYY-MM-DD) ─────────────────
  const grouped = {};
  for (const slot of rawList) {
    // Compute local date string for this slot
    const localMs   = slot.dt * 1000 + tz * 1000;
    const localDate = new Date(localMs);
    const key = `${localDate.getUTCFullYear()}-`
              + `${String(localDate.getUTCMonth() + 1).padStart(2, '0')}-`
              + `${String(localDate.getUTCDate()).padStart(2, '0')}`;
    if (!grouped[key]) grouped[key] = [];
    grouped[key].push(slot);
  }

  // ── Skip today; build up to 7 daily summaries ──────────────────────────────
  const nowLocalMs = Date.now() + tz * 1000;
  const todayKey   = (() => {
    const d = new Date(nowLocalMs);
    return `${d.getUTCFullYear()}-`
         + `${String(d.getUTCMonth() + 1).padStart(2, '0')}-`
         + `${String(d.getUTCDate()).padStart(2, '0')}`;
  })();

  const sortedKeys = Object.keys(grouped).sort();
  const dailies    = [];

  for (const dateKey of sortedKeys) {
    if (dateKey === todayKey) continue;

    const slots = grouped[dateKey];

    // Representative slot: closest hour to 12:00 local time
    const rep = slots.reduce((best, cur) => {
      const bestLocalH = new Date(best.dt * 1000 + tz * 1000).getUTCHours();
      const curLocalH  = new Date(cur.dt  * 1000 + tz * 1000).getUTCHours();
      return Math.abs(curLocalH - 12) < Math.abs(bestLocalH - 12) ? cur : best;
    });

    const minTemp = Math.min(...slots.map((s) => s.main.temp_min));
    const maxTemp = Math.max(...slots.map((s) => s.main.temp_max));
    const avgHum  = Math.round(slots.reduce((s, x) => s + x.main.humidity, 0) / slots.length);
    const w       = rep.weather[0];

    const dayDate = new Date(rep.dt * 1000 + tz * 1000);

    dailies.push({
      timestamp:   rep.dt,
      date:        dateKey,
      dayName:     dayDate.toLocaleDateString('en-US', { weekday: 'long', timeZone: 'UTC' }),
      dayShort:    dayDate.toLocaleDateString('en-US', { weekday: 'short', timeZone: 'UTC' }),
      tempMin:     round1(minTemp),
      tempMax:     round1(maxTemp),
      temp:        round1(rep.main.temp),
      humidity:    avgHum,
      windSpeed:   round1(rep.wind.speed),
      windDeg:     rep.wind.deg ?? 0,
      windDir:     windDirection(rep.wind.deg),
      condition:   w.main,
      description: w.description,
      icon:        w.icon,
      iconUrl:     iconUrl(w.icon),
    });

    if (dailies.length === 7) break;
  }

  return {
    city:     city.name,
    country:  city.country,
    timezone: tz,
    forecast: dailies,
  };
}

module.exports = { formatCurrentWeather, formatForecast };
