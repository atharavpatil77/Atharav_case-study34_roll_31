import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/forecast_model.dart';
import '../utils/constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// WeeklyForecastCard — horizontal scrollable list of daily forecast items.
// ─────────────────────────────────────────────────────────────────────────────

class WeeklyForecastCard extends StatelessWidget {
  const WeeklyForecastCard({super.key, required this.forecast});

  final ForecastData forecast;

  @override
  Widget build(BuildContext context) {
    final days = forecast.dailyForecasts;
    if (days.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.white70, size: 16),
              const SizedBox(width: 8),
              Text(
                '${days.length}-Day Forecast',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),

        // Horizontal day cards
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) =>
                _DayCard(day: days[index], isFirst: index == 0),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _DayCard — single card inside the forecast list.
// ─────────────────────────────────────────────────────────────────────────────

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.isFirst});

  final DailyForecast day;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final dayLabel = isFirst
        ? 'Tomorrow'
        : DateFormat('EEE').format(day.date); // Mon, Tue, …
    final dateLabel = DateFormat('d MMM').format(day.date);

    return Container(
      width: 90,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: isFirst ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: isFirst ? 0.45 : 0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Day name
          Text(
            dayLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              fontWeight:
                  isFirst ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            dateLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),

          // Weather icon
          _ForecastIcon(iconCode: day.iconCode),

          const SizedBox(height: 8),

          // Temp range
          Text(
            '${day.tempMaxInt}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${day.tempMinInt}°',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ForecastIcon — network icon with icon fallback.
// ─────────────────────────────────────────────────────────────────────────────

class _ForecastIcon extends StatelessWidget {
  const _ForecastIcon({required this.iconCode});

  final String iconCode;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      AppConstants.getIconUrl(iconCode),
      width: 38,
      height: 38,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _fallback(iconCode),
    );
  }

  Widget _fallback(String code) {
    final IconData icon;
    if (code.startsWith('01')) {
      icon = Icons.wb_sunny_rounded;
    } else if (code.startsWith('02') || code.startsWith('03')) {
      icon = Icons.wb_cloudy_outlined;
    } else if (code.startsWith('04')) {
      icon = Icons.cloud_rounded;
    } else if (code.startsWith('09') || code.startsWith('10')) {
      icon = Icons.grain;
    } else if (code.startsWith('11')) {
      icon = Icons.flash_on_rounded;
    } else if (code.startsWith('13')) {
      icon = Icons.ac_unit_rounded;
    } else {
      icon = Icons.blur_on_rounded;
    }
    return Icon(icon, color: Colors.white70, size: 32);
  }
}
