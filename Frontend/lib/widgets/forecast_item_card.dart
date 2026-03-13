// ─────────────────────────────────────────────────────────────────────────────
// ForecastItemCard — one card in the horizontal weekly forecast list.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/forecast_model.dart';
import 'weather_icon_widget.dart';

class ForecastItemCard extends StatelessWidget {
  final DailyForecast forecast;
  final List<Color> cardGradient;

  const ForecastItemCard({
    super.key,
    required this.forecast,
    required this.cardGradient,
  });

  @override
  Widget build(BuildContext context) {
    final dayLabel = _dayLabel(forecast.date);
    final dateLabel = DateFormat('d MMM').format(forecast.date);

    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Day label ─────────────────────────────────────────────────────
          Text(
            dayLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            dateLabel,
            style: const TextStyle(color: Colors.white54, fontSize: 10),
          ),

          // ── Icon ──────────────────────────────────────────────────────────
          WeatherIconWidget(
            iconCode: forecast.iconCode,
            iconUrl: forecast.iconUrl,
            size: 48,
          ),

          // ── Condition label ────────────────────────────────────────────────
          Text(
            forecast.condition,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),

          // ── Min/Max temp ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${forecast.tempMaxInt}°',
                style: const TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                ' / ',
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
              Text(
                '${forecast.tempMinInt}°',
                style: const TextStyle(
                  color: Colors.lightBlueAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dayLabel(DateTime date) {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));

    if (_sameDay(date, today)) return 'Today';
    if (_sameDay(date, tomorrow)) return 'Tomorrow';
    return DateFormat('EEE').format(date);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
