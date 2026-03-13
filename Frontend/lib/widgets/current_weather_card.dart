// ─────────────────────────────────────────────────────────────────────────────
// CurrentWeatherCard — hero card showing city, temperature, condition, icon.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import 'weather_icon_widget.dart';

class CurrentWeatherCard extends StatelessWidget {
  final WeatherData weather;

  const CurrentWeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── City + Country ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: Colors.white70, size: 16),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${weather.cityName}, ${weather.country}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // ── Temperature ────────────────────────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${weather.temperatureInt}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 80,
                            fontWeight: FontWeight.w300,
                            height: 1,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text(
                            '°C',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 28,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // ── Feels Like ─────────────────────────────────────────────
                    Text(
                      'Feels like ${weather.feelsLike.round()}°C',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Weather Icon ───────────────────────────────────────────────
              WeatherIconWidget(
                iconCode: weather.iconCode,
                iconUrl: weather.iconUrl,
                size: 100,
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 16),

          // ── Condition + Min/Max ─────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Condition badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _capitalise(weather.description),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Min / Max
              Row(
                children: [
                  _TempBadge(
                      label: 'H', value: weather.tempMax.round(), isHigh: true),
                  const SizedBox(width: 10),
                  _TempBadge(
                      label: 'L',
                      value: weather.tempMin.round(),
                      isHigh: false),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _capitalise(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _TempBadge extends StatelessWidget {
  final String label;
  final int value;
  final bool isHigh;

  const _TempBadge(
      {required this.label, required this.value, required this.isHigh});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          isHigh ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          color: isHigh ? Colors.orangeAccent : Colors.lightBlueAccent,
          size: 18,
        ),
        Text(
          '$value°',
          style: TextStyle(
            color: isHigh ? Colors.orangeAccent : Colors.lightBlueAccent,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
