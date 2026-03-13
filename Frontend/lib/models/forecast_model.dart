// ─────────────────────────────────────────────────────────────────────────────
// ForecastModel — parses the /forecast endpoint response from OpenWeatherMap.
// The free API returns 5-day data in 3-hour intervals (up to 40 data points).
// We aggregate them into daily summaries.
// ─────────────────────────────────────────────────────────────────────────────

class ForecastItem {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final double temp;
  final int humidity;
  final double windSpeed;
  final String condition;
  final String description;
  final String iconCode;

  const ForecastItem({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.temp,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.description,
    required this.iconCode,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    final weather = json['weather'][0] as Map<String, dynamic>;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;

    return ForecastItem(
      date: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] as num).toInt() * 1000,
        isUtc: true,
      ).toLocal(),
      tempMin: _toDouble(main['temp_min']),
      tempMax: _toDouble(main['temp_max']),
      temp: _toDouble(main['temp']),
      humidity: (main['humidity'] as num).toInt(),
      windSpeed: _toDouble(wind['speed']),
      condition: weather['main'] as String? ?? 'Clear',
      description: weather['description'] as String? ?? '',
      iconCode: weather['icon'] as String? ?? '01d',
    );
  }

  String get iconUrl =>
      'https://openweathermap.org/img/wn/$iconCode@2x.png';

  int get tempInt => temp.round();
  int get tempMinInt => tempMin.round();
  int get tempMaxInt => tempMax.round();

  static double _toDouble(dynamic value) => (value as num).toDouble();
}

// ─────────────────────────────────────────────────────────────────────────────

class DailyForecast {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String condition;
  final String description;
  final String iconCode;
  final int humidity;
  final double windSpeed;

  const DailyForecast({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
  });

  String get iconUrl =>
      'https://openweathermap.org/img/wn/$iconCode@2x.png';

  int get tempMinInt => tempMin.round();
  int get tempMaxInt => tempMax.round();

  // ── Backend deserialization ─────────────────────────────────────────────────
  /// Parses one item from the backend forecast array:
  ///   { timestamp, tempMin, tempMax, humidity, windSpeed, condition, description, icon }
  factory DailyForecast.fromBackendJson(Map<String, dynamic> json) {
    return DailyForecast(
      date:        DateTime.fromMillisecondsSinceEpoch(
                     (json['timestamp'] as num).toInt() * 1000).toLocal(),
      tempMin:     _toDouble(json['tempMin']),
      tempMax:     _toDouble(json['tempMax']),
      condition:   json['condition']   as String? ?? 'Clear',
      description: json['description'] as String? ?? '',
      iconCode:    json['icon']        as String? ?? '01d',
      humidity:    (json['humidity']   as num).toInt(),
      windSpeed:   _toDouble(json['windSpeed']),
    );
  }

  static double _toDouble(dynamic v) => (v as num).toDouble();
}

// ─────────────────────────────────────────────────────────────────────────────

class ForecastData {
  final String cityName;
  final String country;
  final List<ForecastItem> items; // raw 3-hour slots (empty when using backend)

  // Pre-aggregated dailies supplied by the backend (skips client-side aggregation).
  final List<DailyForecast>? _precomputedDailies;

  ForecastData({
    required this.cityName,
    required this.country,
    required this.items,
    List<DailyForecast>? precomputedDailies,
  }) : _precomputedDailies = precomputedDailies;

  factory ForecastData.fromJson(Map<String, dynamic> json) {
    final city = json['city'] as Map<String, dynamic>;
    final rawList = json['list'] as List<dynamic>;

    return ForecastData(
      cityName: city['name'] as String? ?? 'Unknown',
      country: city['country'] as String? ?? '--',
      items: rawList
          .map((e) => ForecastItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Returns one [DailyForecast] per calendar day, from tomorrow onward.
  /// When data came from the backend, returns pre-aggregated dailies directly.
  List<DailyForecast> get dailyForecasts {
    // Backend pre-computed path — skip client-side aggregation
    if (_precomputedDailies != null) return _precomputedDailies!;
    final Map<String, List<ForecastItem>> grouped = {};

    for (final item in items) {
      final key =
          '${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-'
          '${item.date.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final today = DateTime.now();
    final todayKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';

    final daily = <DailyForecast>[];

    final sortedKeys = grouped.keys.toList()..sort();

    for (final key in sortedKeys) {
      if (key == todayKey) continue; // skip today — shown in current card

      final slots = grouped[key]!;

      // Representative slot: prefer the one closest to 12:00
      ForecastItem representative = slots.reduce((a, b) {
        final aDiff = (a.date.hour - 12).abs();
        final bDiff = (b.date.hour - 12).abs();
        return aDiff <= bDiff ? a : b;
      });

      final minTemp =
          slots.map((s) => s.tempMin).reduce((a, b) => a < b ? a : b);
      final maxTemp =
          slots.map((s) => s.tempMax).reduce((a, b) => a > b ? a : b);

      daily.add(DailyForecast(
        date: representative.date,
        tempMin: minTemp,
        tempMax: maxTemp,
        condition: representative.condition,
        description: representative.description,
        iconCode: representative.iconCode,
        humidity: representative.humidity,
        windSpeed: representative.windSpeed,
      ));

      if (daily.length == 7) break; // cap at 7 days
    }

    return daily;
  }
  // ── Backend deserialization ─────────────────────────────────────────────────
  /// Parses the [data] block returned by GET /api/forecast?city=...
  ///   Backend envelope: { "success": true, "data": { city, country, forecast: [...] } }
  factory ForecastData.fromBackendJson(Map<String, dynamic> data) {
    final rawForecast = data['forecast'] as List<dynamic>;
    return ForecastData(
      cityName: data['city']    as String? ?? 'Unknown',
      country:  data['country'] as String? ?? '--',
      items:    const [],
      precomputedDailies: rawForecast
          .map((e) => DailyForecast.fromBackendJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

}
