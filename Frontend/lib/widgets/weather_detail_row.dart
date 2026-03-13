// ─────────────────────────────────────────────────────────────────────────────
// WeatherDetailRow — horizontal row of detail tiles (humidity, wind, etc.).
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

import '../models/weather_model.dart';

class WeatherDetailRow extends StatelessWidget {
  final WeatherData weather;

  const WeatherDetailRow({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final visKm = (weather.visibility / 1000).toStringAsFixed(1);

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      childAspectRatio: 2.4,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _DetailTile(
          icon: Icons.water_drop_rounded,
          iconColor: Colors.lightBlueAccent,
          label: 'Humidity',
          value: '${weather.humidity}%',
        ),
        _DetailTile(
          icon: Icons.air_rounded,
          iconColor: Colors.greenAccent,
          label: 'Wind',
          value: '${weather.windSpeed.toStringAsFixed(1)} m/s ${weather.windDirection}',
        ),
        _DetailTile(
          icon: Icons.visibility_rounded,
          iconColor: Colors.purpleAccent,
          label: 'Visibility',
          value: '$visKm km',
        ),
        _DetailTile(
          icon: Icons.compress_rounded,
          iconColor: Colors.orangeAccent,
          label: 'Pressure',
          value: '${weather.pressure} hPa',
        ),
      ],
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
