# Weather Forecast App — Project Report

---

## 1. Problem Understanding

### Case Study
The objective of this project is to develop a **Weather Forecast Mobile Application** using Flutter that fetches real-time weather data from the OpenWeatherMap API. The application enables users to search for any city in the world and instantly retrieve current weather conditions along with a 7-day forecast.

### Objective
- Build a fully functional cross-platform Flutter mobile application.
- Integrate a live weather API (OpenWeatherMap) through a custom Node.js backend proxy.
- Apply clean architecture patterns (MVC, Provider state management) for maintainable and scalable code.
- Deliver a visually rich UI with animated gradients, glassmorphism cards, and responsive layouts.
- Handle all error states gracefully (invalid city, no internet, API errors).

### Problem Being Solved
Users need a simple, fast, and visually clear way to check real-time weather and plan ahead using a weekly forecast — without dealing with raw API complexity. The app abstracts all that behind a clean search interface.

---

## 2. Application Design

### UI Layout

The app consists of a **single-screen architecture** with dynamic content sections:

```
┌──────────────────────────────────┐
│         App Bar                  │
│   [Weather Forecast]  🔍         │
├──────────────────────────────────┤
│         Search Bar               │
│   [ Enter city name...  ] [Go]   │
├──────────────────────────────────┤
│      Current Weather Card        │
│   City, Country                  │
│   🌤  28°C                       │
│   Feels like 26°C                │
│   Condition: Partly Cloudy       │
│   H: 31°  L: 24°                 │
├──────────────────────────────────┤
│      Weather Details Row         │
│  💧 Humidity  💨 Wind            │
│  👁 Visibility 🌡 Pressure       │
├──────────────────────────────────┤
│      Weekly Forecast             │
│  [Mon][Tue][Wed][Thu][Fri][Sat]  │
│  Each card: Day, Icon, Min/Max   │
└──────────────────────────────────┘
```

### States / Screens

| State | Description |
|-------|-------------|
| **Initial** | App opens with default city (London) loading |
| **Loading** | Spinner shown while fetching data |
| **Loaded** | Full weather + forecast displayed |
| **Error** | Context-aware error card with icon and message |

### Navigation Flow

```
App Launch
    │
    ▼
Home Screen (loads default city: London)
    │
    ├── Search Bar ──► User types city ──► Tap "Go" ──► Fetch weather
    │                                                        │
    │                                              ┌─────────┴──────────┐
    │                                              ▼                     ▼
    │                                         Loaded State          Error State
    │                                        (show data)         (show error card)
    │
    └── Pull to Refresh ──► Re-fetches current city data
```

### Color / Theme Design

| Weather Condition | Background Gradient |
|-------------------|---------------------|
| Clear / Sunny | Orange → Deep Orange |
| Clouds | Blue Grey → Grey |
| Rain / Drizzle | Indigo → Blue Grey |
| Thunderstorm | Dark Grey → Deep Purple |
| Snow | Light Blue → Teal |
| Mist / Fog | Grey → Blue Grey |

---

## 3. Implementation

### Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart) |
| State Management | Provider (`ChangeNotifier`) |
| Backend | Node.js + Express.js |
| HTTP Client (Flutter) | `http` package |
| HTTP Client (Backend) | `axios` |
| Weather Data Source | OpenWeatherMap API |
| Security (Backend) | `helmet`, `cors`, `express-rate-limit` |

### Project Structure

```
Weather Forecast/
├── Frontend/                        # Flutter App
│   ├── lib/
│   │   ├── main.dart                # Entry point, theme, orientation lock
│   │   ├── models/
│   │   │   ├── weather_model.dart   # WeatherData with fromJson/fromBackendJson
│   │   │   └── forecast_model.dart  # ForecastItem, DailyForecast, ForecastData
│   │   ├── services/
│   │   │   └── weather_service.dart # API calls, dual-mode (direct/backend)
│   │   ├── providers/
│   │   │   └── weather_provider.dart# WeatherStatus enum, ChangeNotifier
│   │   ├── screens/
│   │   │   └── home_screen.dart     # Main screen, animated gradient
│   │   ├── widgets/
│   │   │   ├── current_weather_card.dart  # Glassmorphism main card
│   │   │   ├── weather_detail_row.dart    # 4-tile grid (humidity etc.)
│   │   │   ├── weekly_forecast_card.dart  # Horizontal forecast scroll
│   │   │   ├── forecast_item_card.dart    # Per-day forecast tile
│   │   │   ├── weather_icon_widget.dart   # Asset + network icon fallback
│   │   │   ├── weather_search_bar.dart    # Animated search input
│   │   │   └── error_display_widget.dart  # Context-aware error UI
│   │   └── utils/
│   │       └── constants.dart       # API keys, base URLs, icon maps, colors
│   └── assets/icons/                # 11 PNG weather icons
│
└── Backend/                         # Node.js REST API
    ├── server.js                    # Express entry, middleware, routes
    ├── config/config.js             # Env config, validation
    ├── routes/weatherRoutes.js      # GET /weather, /forecast, /weather/full
    ├── controllers/weatherController.js # Request handlers
    ├── services/weatherService.js   # Axios OWM calls, error translation
    ├── middleware/errorHandler.js   # Typed AppError classes
    └── utils/formatters.js          # JSON transformation, forecast aggregation
```

### Key Features Implemented

#### Feature 1 — Weather API Integration
- Flutter connects to the Node.js backend at `http://localhost:4569/api`
- Backend calls OpenWeatherMap `/data/2.5/weather` and `/data/2.5/forecast`
- Toggle `AppConstants.useBackend = true/false` to switch between direct OWM and backend proxy

#### Feature 2 — JSON Parsing
- `WeatherData.fromBackendJson()` parses flat backend response
- `ForecastData.fromBackendJson()` parses aggregated daily forecasts
- `DailyForecast` aggregates 3-hour OWM slots into day-level min/max/humidity

#### Feature 3 — Stateful UI Updates
- `WeatherProvider extends ChangeNotifier` manages `WeatherStatus` enum
- `Consumer<WeatherProvider>` in `HomeScreen` rebuilds UI on every state change
- `Future.wait([getCurrentWeather, getForecast])` fires both API calls concurrently

#### Feature 4 — City Search TextField
- `WeatherSearchBar` widget with `TextEditingController`
- Animated clear (×) button appears when text is entered
- Submits on keyboard "Done" or "Go" button tap
- Calls `provider.searchCity(cityName)` which triggers full data refresh

#### Feature 5 — Weather Icons from Assets
- 11 PNG icons stored in `assets/icons/` (downloaded from OWM CDN)
- `WeatherIconWidget` tries local asset first via `Image.asset()`
- `errorBuilder` automatically falls back to `Image.network(iconUrl)` if local missing
- `AppConstants.getLocalIcon(iconCode)` maps OWM icon codes to local file paths

#### Feature 6 — Weekly Forecast UI
- `WeeklyForecastCard` renders a horizontal scrollable list
- `ForecastItemCard` shows: Day label (Today/Tomorrow/Mon...), date, icon, condition, min/max temp
- Min temp shown in blue, max temp in orange for quick visual scanning
- Backend aggregates 40 raw 3-hour OWM slots into up to 7 clean daily forecasts

#### Feature 7 — Error Handling (5 Typed Errors)

| Exception | Trigger | UI Icon |
|-----------|---------|---------|
| `CityNotFoundException` | City name not found in OWM | Location icon |
| `InvalidApiKeyException` | Invalid/expired API key | Key icon |
| `RateLimitException` | Too many API requests | Block icon |
| `NoInternetException` | No network connection | WiFi off icon |
| `RequestTimeoutException` | Request took > 10 seconds | Timer icon |

#### Feature 8 — Pull to Refresh
- `RefreshIndicator` wraps the main scroll view
- Calls `provider.refresh()` which re-fetches the current city
- White spinner with custom stroke width

#### Feature 9 — Animated Background
- `AnimatedContainer` with `duration: 800ms` and `curve: Curves.easeInOut`
- Background `LinearGradient` transitions smoothly when weather condition changes
- 7 different gradient pairs mapped to weather conditions

#### Feature 10 — Glassmorphism UI
- Current weather card uses `Colors.white.withValues(alpha: 0.12)` fill
- White border at 30% opacity creates frosted glass look
- Rounded corners (`BorderRadius.circular(24)`)

---

## 4. Screenshots / Demonstration

> **Note:** Run the app at `http://localhost:8888` after starting both backend and Flutter.

### Screen States to Demonstrate:

1. **Loading State** — App launch, spinner visible while fetching London weather
2. **Loaded State — Clear Weather** — Orange gradient, sun icon, full data cards
3. **Loaded State — Cloudy Weather** — Blue-grey gradient, cloud icon
4. **City Search** — Type a city name, tap Go, data updates
5. **Weekly Forecast** — Scroll right on forecast cards to see all 7 days
6. **Error State** — Search invalid city (e.g. "xyzabc") to see error card
7. **Pull to Refresh** — Drag down to reload current city data

### How to Run for Screenshots:

```bash
# Terminal 1 — Start Backend
cd "/Users/atharavpatil/Desktop/Weather Forecast/Backend"
node server.js

# Terminal 2 — Start Flutter
cd "/Users/atharavpatil/Desktop/Weather Forecast/Frontend"
flutter run -d chrome --web-port 8888

# Open browser at: http://localhost:8888
```

---

## 5. Documentation — Application Workflow

### Data Flow

```
User types city → Search Bar
        │
        ▼
WeatherProvider.searchCity(city)
        │
        ▼
WeatherService.getCurrentWeather(city)   WeatherService.getForecast(city)
        │                                         │
        └────────── Future.wait ─────────────────┘
                         │
                         ▼
              HTTP GET /api/weather?city=
              HTTP GET /api/forecast?city=
                         │
                         ▼
                 Node.js Express Backend
                  (port 4569)
                         │
                         ▼
              OpenWeatherMap REST API
              api.openweathermap.org
                         │
                         ▼
              Backend formats + returns JSON
               { success: true, data: {...} }
                         │
                         ▼
        WeatherData.fromBackendJson()
        ForecastData.fromBackendJson()
                         │
                         ▼
        WeatherProvider notifyListeners()
                         │
                         ▼
        Consumer<WeatherProvider> rebuilds UI
```

### State Management Workflow

```
WeatherStatus.initial
      │  (on construction, auto-load default city)
      ▼
WeatherStatus.loading
      │  (notifyListeners → spinner shown)
      ▼
WeatherStatus.loaded   ──(on error)──► WeatherStatus.error
      │                                       │
      ▼                                       ▼
Full UI rendered                   ErrorDisplayWidget shown
```

### Backend Workflow

```
Express Server (port 4569)
│
├── GET /health            → { status: "ok" }
│
└── /api
    ├── GET /weather?city= → getCurrentWeather controller
    │       │
    │       ├── validate city param
    │       ├── call weatherService.fetchCurrentWeather(city)
    │       ├── format with formatters.formatCurrentWeather(owmData)
    │       └── respond { success: true, data: {...} }
    │
    ├── GET /forecast?city= → getForecast controller
    │       │
    │       ├── validate city param
    │       ├── call weatherService.fetchForecast(city)
    │       ├── aggregate 3-hour slots → daily forecasts
    │       └── respond { success: true, data: { days: [...] } }
    │
    └── Error Middleware
            ├── CityNotFoundError  → 404
            ├── InvalidApiKeyError → 401
            ├── RateLimitError     → 429
            ├── NetworkError       → 503
            └── MissingParamError  → 400
```

### Features Summary Table

| # | Feature | File(s) | Status |
|---|---------|---------|--------|
| 1 | Live weather API integration | `weather_service.dart`, `weatherService.js` | Done |
| 2 | JSON parsing (current + forecast) | `weather_model.dart`, `forecast_model.dart` | Done |
| 3 | Stateful UI with Provider | `weather_provider.dart`, `home_screen.dart` | Done |
| 4 | City search with TextField | `weather_search_bar.dart` | Done |
| 5 | Weather icons from local assets | `assets/icons/`, `weather_icon_widget.dart` | Done |
| 6 | 7-day weekly forecast | `weekly_forecast_card.dart`, `forecast_item_card.dart` | Done |
| 7 | Typed error handling (5 types) | `weather_service.dart`, `error_display_widget.dart` | Done |
| 8 | Pull to refresh | `home_screen.dart` | Done |
| 9 | Animated gradient background | `home_screen.dart` | Done |
| 10 | Glassmorphism card design | `current_weather_card.dart` | Done |
| 11 | Node.js backend proxy | `server.js`, `weatherController.js` | Done |
| 12 | Rate limiting + CORS + Helmet | `server.js` | Done |

---

*Report prepared for Flutter Mobile Application Development — Weather Forecast Case Study.*
