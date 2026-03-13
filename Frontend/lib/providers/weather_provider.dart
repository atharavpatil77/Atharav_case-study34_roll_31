import 'package:flutter/foundation.dart';

import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../utils/constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// WeatherProvider — ChangeNotifier that drives the entire UI state.
// ─────────────────────────────────────────────────────────────────────────────

enum WeatherStatus { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  WeatherProvider() {
    _service = WeatherService();
    // Auto-load default city on startup.
    fetchWeather(AppConstants.defaultCity);
  }

  late final WeatherService _service;

  WeatherStatus _status = WeatherStatus.initial;
  WeatherData? _currentWeather;
  ForecastData? _forecast;
  String _errorMessage = '';
  String _currentCity = AppConstants.defaultCity;

  // ── Getters ─────────────────────────────────────────────────────────────────
  WeatherStatus get status => _status;
  WeatherData? get currentWeather => _currentWeather;
  ForecastData? get forecast => _forecast;
  String get errorMessage => _errorMessage;
  String get currentCity => _currentCity;

  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _status == WeatherStatus.loaded;
  bool get hasError => _status == WeatherStatus.error;

  // ── Fetch weather + forecast for a city ────────────────────────────────────
  Future<void> fetchWeather(String city) async {
    if (city.trim().isEmpty) {
      _errorMessage = 'Please enter a city name.';
      _status = WeatherStatus.error;
      notifyListeners();
      return;
    }

    _status = WeatherStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      // Fire both requests concurrently for speed.
      final results = await Future.wait([
        _service.getCurrentWeather(city),
        _service.getForecast(city),
      ]);

      _currentWeather = results[0] as WeatherData;
      _forecast = results[1] as ForecastData;
      _currentCity = city.trim();
      _status = WeatherStatus.loaded;
    } on WeatherException catch (e) {
      _errorMessage = e.message;
      _status = WeatherStatus.error;
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      _status = WeatherStatus.error;
    }

    notifyListeners();
  }

  // ── Refresh current city ────────────────────────────────────────────────────
  Future<void> refresh() => fetchWeather(_currentCity);

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
