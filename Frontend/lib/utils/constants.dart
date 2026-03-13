// ─────────────────────────────────────────────────────────────────────────────
// API Configuration
// ─────────────────────────────────────────────────────────────────────────────
//
// DIRECT MODE (useBackend = false):
//   1. Go to https://openweathermap.org/api and create a free account.
//   2. Replace 'YOUR_API_KEY_HERE' below with your actual API key.
//
// BACKEND MODE (useBackend = true):
//   1. Start the Node.js backend (cd Backend && npm install && npm run dev).
//   2. Set backendBaseUrl to match your runtime environment:
//      • iOS Simulator / same-WiFi device : 'http://<YOUR_LAN_IP>:4569/api'
//      • Android Emulator                 : 'http://10.0.2.2:4569/api'
//      • iOS Simulator on same Mac        : 'http://localhost:4569/api'
//   3. Flip useBackend to true below.
//
// ─────────────────────────────────────────────────────────────────────────────

class AppConstants {
  // ── Backend toggle ──────────────────────────────────────────────────────────
  /// Set to [true] to route all requests through the Node.js backend instead
  /// of calling OpenWeatherMap directly. No API key needed on the Flutter side.
  static const bool useBackend = true;

  // ── Backend base URLs ───────────────────────────────────────────────────────
  static const String backendBaseUrl        = 'http://localhost:4569/api';
  static const String backendBaseUrlAndroid = 'http://10.0.2.2:4569/api';

  // ── OpenWeatherMap direct API (used when useBackend = false) ────────────────
  static const String apiKey      = 'YOUR_API_KEY_HERE';
  static const String baseUrl     = 'https://api.openweathermap.org/data/2.5';
  static const String iconBaseUrl = 'https://openweathermap.org/img/wn';
  static const String units       = 'metric'; // 'imperial' for Fahrenheit

  // ── Direct endpoints ─────────────────────────────────────────────────────────
  static const String currentWeatherEndpoint = '$baseUrl/weather';
  static const String forecastEndpoint       = '$baseUrl/forecast';

  // ── Icon URL helper ─────────────────────────────────────────────────────────
  static String getIconUrl(String iconCode) =>
      '$iconBaseUrl/$iconCode@2x.png';

  // ── Default City ────────────────────────────────────────────────────────────
  static const String defaultCity = 'London';

  // ── Asset Icon Mapping ──────────────────────────────────────────────────────
  // Maps OpenWeatherMap icon codes to local asset files.
  // Add PNG files to assets/icons/ with the names below.
  static String getLocalIcon(String iconCode) {
    switch (iconCode) {
      case '01d':
        return 'assets/icons/clear_day.png';
      case '01n':
        return 'assets/icons/clear_night.png';
      case '02d':
      case '03d':
        return 'assets/icons/partly_cloudy_day.png';
      case '02n':
      case '03n':
        return 'assets/icons/partly_cloudy_night.png';
      case '04d':
      case '04n':
        return 'assets/icons/cloudy.png';
      case '09d':
      case '09n':
        return 'assets/icons/shower_rain.png';
      case '10d':
        return 'assets/icons/rain_day.png';
      case '10n':
        return 'assets/icons/rain_night.png';
      case '11d':
      case '11n':
        return 'assets/icons/thunderstorm.png';
      case '13d':
      case '13n':
        return 'assets/icons/snow.png';
      case '50d':
      case '50n':
        return 'assets/icons/mist.png';
      default:
        return 'assets/icons/cloudy.png';
    }
  }

  // ── Gradient Colors per Condition ──────────────────────────────────────────
  static List<String> getConditionColors(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return ['#1565C0', '#42A5F5'];
      case 'clouds':
        return ['#455A64', '#90A4AE'];
      case 'rain':
      case 'drizzle':
        return ['#1A237E', '#5C6BC0'];
      case 'thunderstorm':
        return ['#212121', '#4A148C'];
      case 'snow':
        return ['#78909C', '#B0BEC5'];
      case 'mist':
      case 'fog':
      case 'haze':
        return ['#546E7A', '#90A4AE'];
      default:
        return ['#1565C0', '#42A5F5'];
    }
  }
}
