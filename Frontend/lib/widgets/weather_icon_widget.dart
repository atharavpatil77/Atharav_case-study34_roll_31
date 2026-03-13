// ─────────────────────────────────────────────────────────────────────────────
// WeatherIconWidget — tries local asset first, falls back to network icon.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

import '../utils/constants.dart';

class WeatherIconWidget extends StatelessWidget {
  final String iconCode;
  final String iconUrl;
  final double size;

  const WeatherIconWidget({
    super.key,
    required this.iconCode,
    required this.iconUrl,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    // Try to load from local assets first. If the asset doesn't exist,
    // fall back to the OpenWeatherMap network icon.
    return _LocalOrNetworkIcon(
      localPath: AppConstants.getLocalIcon(iconCode),
      networkUrl: iconUrl,
      size: size,
    );
  }
}

class _LocalOrNetworkIcon extends StatelessWidget {
  final String localPath;
  final String networkUrl;
  final double size;

  const _LocalOrNetworkIcon({
    required this.localPath,
    required this.networkUrl,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      localPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _NetworkFallback(
        url: networkUrl,
        size: size,
      ),
    );
  }
}

class _NetworkFallback extends StatelessWidget {
  final String url;
  final double size;

  const _NetworkFallback({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return SizedBox(
          width: size,
          height: size,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              color: Colors.white54,
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Icon(
        Icons.wb_cloudy_rounded,
        size: size * 0.8,
        color: Colors.white54,
      ),
    );
  }
}
