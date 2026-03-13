// ─────────────────────────────────────────────────────────────────────────────
// WeatherModel — parses the /weather endpoint response from OpenWeatherMap.
// ─────────────────────────────────────────────────────────────────────────────

class WeatherData {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final int windDegree;
  final int visibility;     // metres
  final String condition;   // e.g. "Clear", "Clouds", "Rain"
  final String description; // e.g. "clear sky"
  final String iconCode;    // e.g. "01d"
  final int sunrise;        // Unix UTC
  final int sunset;         // Unix UTC
  final int timestamp;      // Unix UTC
  final int timezone;       // Shift from UTC in seconds

  const WeatherData({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDegree,
    required this.visibility,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.sunrise,
    required this.sunset,
    required this.timestamp,
    required this.timezone,
  });

  // ── JSON deserialization ────────────────────────────────────────────────────
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final weather = json['weather'][0] as Map<String, dynamic>;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;
    final sys = json['sys'] as Map<String, dynamic>;

    return WeatherData(
      cityName: json['name'] as String? ?? 'Unknown',
      country: sys['country'] as String? ?? '--',
      temperature: _toDouble(main['temp']),
      feelsLike: _toDouble(main['feels_like']),
      tempMin: _toDouble(main['temp_min']),
      tempMax: _toDouble(main['temp_max']),
      humidity: (main['humidity'] as num).toInt(),
      pressure: (main['pressure'] as num).toInt(),
      windSpeed: _toDouble(wind['speed']),
      windDegree: (wind['deg'] as num?)?.toInt() ?? 0,
      visibility: (json['visibility'] as num?)?.toInt() ?? 0,
      condition: weather['main'] as String? ?? 'Clear',
      description: weather['description'] as String? ?? '',
      iconCode: weather['icon'] as String? ?? '01d',
      sunrise: (sys['sunrise'] as num).toInt(),
      sunset: (sys['sunset'] as num).toInt(),
      timestamp: (json['dt'] as num).toInt(),
      timezone: (json['timezone'] as num?)?.toInt() ?? 0,
    );
  }


  // ── JSON deserialization — Node.js backend ──────────────────────────────────
  /// Parses the [data] block returned by GET /api/weather?city=...
  ///   Backend envelope: { "success": true, "data": { ... } }
  factory WeatherData.fromBackendJson(Map<String, dynamic> data) {
    return WeatherData(
      cityName:    data['city']        as String? ?? 'Unknown',
      country:     data['country']     as String? ?? '--',
      temperature: _toDouble(data['temperature']),
      feelsLike:   _toDouble(data['feelsLike']),
      tempMin:     _toDouble(data['tempMin']),
      tempMax:     _toDouble(data['tempMax']),
      humidity:    (data['humidity']   as num).toInt(),
      pressure:    (data['pressure']   as num).toInt(),
      windSpeed:   _toDouble(data['windSpeed']),
      windDegree:  (data['windDeg']    as num?)?.toInt() ?? 0,
      visibility:  (data['visibility'] as num?)?.toInt() ?? 0,
      condition:   data['condition']   as String? ?? 'Clear',
      description: data['description'] as String? ?? '',
      iconCode:    data['icon']        as String? ?? '01d',
      sunrise:     (data['sunrise']    as num).toInt(),
      sunset:      (data['sunset']     as num).toInt(),
      timestamp:   (data['timestamp']  as num).toInt(),
      timezone:    (data['timezone']   as num?)?.toInt() ?? 0,
    );
  }

  // ── Computed helpers ────────────────────────────────────────────────────────
  String get iconUrl =>
      'https://openweathermap.org/img/wn/$iconCode@2x.png';

  int get temperatureInt => temperature.round();

  /// Wind direction as a cardinal compass label.
  String get windDirection {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW', 'N'];
    return directions[((windDegree + 22.5) / 45).floor() % 8];
  }

  static double _toDouble(dynamic value) => (value as num).toDouble();
}
