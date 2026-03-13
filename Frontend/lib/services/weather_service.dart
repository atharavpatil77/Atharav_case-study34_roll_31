import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../utils/constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Custom exception types for precise error handling in the UI layer.
// ─────────────────────────────────────────────────────────────────────────────

class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);
  @override
  String toString() => message;
}

class CityNotFoundException extends WeatherException {
  const CityNotFoundException(String city)
      : super('City "$city" was not found. Please check the spelling.');
}

class InvalidApiKeyException extends WeatherException {
  const InvalidApiKeyException()
      : super(
            'Invalid API key. Please set a valid OpenWeatherMap key in constants.dart.');
}

class RateLimitException extends WeatherException {
  const RateLimitException()
      : super('API rate limit exceeded. Please try again later.');
}

class NoInternetException extends WeatherException {
  const NoInternetException()
      : super('No internet connection. Please check your network settings.');
}

class RequestTimeoutException extends WeatherException {
  const RequestTimeoutException()
      : super('Request timed out. Please try again.');
}

// ─────────────────────────────────────────────────────────────────────────────
// WeatherService — handles all network calls to OpenWeatherMap.
// ─────────────────────────────────────────────────────────────────────────────

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 10);

  // ── Current weather ─────────────────────────────────────────────────────────
  Future<WeatherData> getCurrentWeather(String city) async {
    if (AppConstants.useBackend) {
      final uri = Uri.parse('${AppConstants.backendBaseUrl}/weather')
          .replace(queryParameters: {'city': city.trim()});
      final envelope = await _get(uri, city);
      _assertBackendSuccess(envelope, city);
      return WeatherData.fromBackendJson(
          envelope['data'] as Map<String, dynamic>);
    }

    // Direct OWM call
    final uri = Uri.parse(AppConstants.currentWeatherEndpoint).replace(
      queryParameters: {
        'q': city.trim(),
        'appid': AppConstants.apiKey,
        'units': AppConstants.units,
      },
    );
    final response = await _get(uri, city);
    return WeatherData.fromJson(response);
  }

  // ── 5-day / 3-hour forecast ─────────────────────────────────────────────────
  Future<ForecastData> getForecast(String city) async {
    if (AppConstants.useBackend) {
      final uri = Uri.parse('${AppConstants.backendBaseUrl}/forecast')
          .replace(queryParameters: {'city': city.trim()});
      final envelope = await _get(uri, city);
      _assertBackendSuccess(envelope, city);
      return ForecastData.fromBackendJson(
          envelope['data'] as Map<String, dynamic>);
    }

    // Direct OWM call
    final uri = Uri.parse(AppConstants.forecastEndpoint).replace(
      queryParameters: {
        'q': city.trim(),
        'appid': AppConstants.apiKey,
        'units': AppConstants.units,
        'cnt': '40', // 5 days × 8 slots
      },
    );
    final response = await _get(uri, city);
    return ForecastData.fromJson(response);
  }

  // ── Shared GET helper ───────────────────────────────────────────────────────
  Future<Map<String, dynamic>> _get(Uri uri, String city) async {
    try {
      final response =
          await _client.get(uri).timeout(_timeout);

      switch (response.statusCode) {
        case 200:
          return json.decode(response.body) as Map<String, dynamic>;
        case 401:
          throw const InvalidApiKeyException();
        case 404:
          throw CityNotFoundException(city);
        case 429:
          throw const RateLimitException();
        default:
          throw WeatherException(
            'Server error (${response.statusCode}). Please try again later.',
          );
      }
    } on SocketException {
      throw const NoInternetException();
    } on HttpException {
      throw const NoInternetException();
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on WeatherException {
      rethrow;
    } catch (e) {
      throw WeatherException('Unexpected error: $e');
    }
  }

  // ── Backend error translator ────────────────────────────────────────────────
  /// The backend always returns { success, code, message } on errors.
  /// HTTP status codes are already handled by [_get]; this covers 200
  /// responses that contain success:false (shouldn't normally happen but
  /// provides a defensive fallback).
  void _assertBackendSuccess(Map<String, dynamic> envelope, String city) {
    if (envelope['success'] == true) return;
    final code    = envelope['code']    as String? ?? '';
    final message = envelope['message'] as String? ?? 'Backend error';
    switch (code) {
      case 'CITY_NOT_FOUND':
        throw CityNotFoundException(city);
      case 'INVALID_API_KEY':
        throw const InvalidApiKeyException();
      case 'RATE_LIMIT_EXCEEDED':
        throw const RateLimitException();
      default:
        throw WeatherException(message);
    }
  }

  void dispose() => _client.close();
}
