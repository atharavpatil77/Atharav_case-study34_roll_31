# Weather Icons — Setup Guide

Place PNG icon files in this directory with the exact filenames below.
The app's `WeatherIconWidget` will load local files first, and automatically
fall back to OpenWeatherMap's hosted icons if a local file is missing.

## Required Filenames

| Filename                  | Condition              | OWM Icon Code |
|---------------------------|------------------------|---------------|
| clear_day.png             | Clear sky (day)        | 01d           |
| clear_night.png           | Clear sky (night)      | 01n           |
| partly_cloudy_day.png     | Few/scattered clouds   | 02d, 03d      |
| partly_cloudy_night.png   | Few/scattered clouds   | 02n, 03n      |
| cloudy.png                | Broken/overcast clouds | 04d, 04n      |
| shower_rain.png           | Shower rain            | 09d, 09n      |
| rain_day.png              | Rain (day)             | 10d           |
| rain_night.png            | Rain (night)           | 10n           |
| thunderstorm.png          | Thunderstorm           | 11d, 11n      |
| snow.png                  | Snow                   | 13d, 13n      |
| mist.png                  | Mist / Fog / Haze      | 50d, 50n      |

## Where to get icons

Option A — Official OWM icons (free):
  Download from https://openweathermap.org/weather-conditions
  (PNG format, any resolution — 128×128 or larger recommended)

Option B — Flaticon / Icons8 (free with attribution):
  Search for "weather icons" and download the set.

Option C — Skip local icons entirely:
  If no local file exists the app will automatically use the OWM-hosted
  icon URL, so the app works out of the box with no extra assets.
