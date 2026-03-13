// ─────────────────────────────────────────────────────────────────────────────
// HomeScreen — primary screen composed of reusable widgets.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/weather_provider.dart';
import '../utils/constants.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/error_display_widget.dart';
import '../widgets/weather_detail_row.dart';
import '../widgets/weather_search_bar.dart';
import '../widgets/weekly_forecast_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // ── Gradient derived from the current weather condition ─────────────────────
  List<Color> _gradientColors(String? condition) {
    final hexList = AppConstants.getConditionColors(condition ?? 'Clear');
    return hexList
        .map((h) => Color(int.parse('FF${h.replaceAll('#', '')}', radix: 16)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final gradients = _gradientColors(provider.currentWeather?.condition);

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: _WeatherAppBar(provider: provider),
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradients,
              ),
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: provider.refresh,
                color: Colors.white,
                backgroundColor: gradients[0],
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // ── Search ────────────────────────────────────────
                          WeatherSearchBar(
                            onSearch: (city) =>
                                provider.fetchWeather(city),
                            initialCity: provider.currentCity,
                          ),
                          const SizedBox(height: 24),

                          // ── Main content ──────────────────────────────────
                          _MainContent(
                              provider: provider, gradients: gradients),

                          const SizedBox(height: 24),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _WeatherAppBar
// ─────────────────────────────────────────────────────────────────────────────

class _WeatherAppBar extends StatelessWidget implements PreferredSizeWidget {
  final WeatherProvider provider;
  const _WeatherAppBar({required this.provider});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE, d MMM yyyy').format(DateTime.now());
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weather Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
          Text(
            dateStr,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: provider.isLoading ? null : provider.refresh,
          icon: AnimatedRotation(
            turns: provider.isLoading ? 1 : 0,
            duration: const Duration(milliseconds: 700),
            child:
                const Icon(Icons.refresh_rounded, color: Colors.white),
          ),
          tooltip: 'Refresh',
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _MainContent — switches between loading / error / loaded states.
// ─────────────────────────────────────────────────────────────────────────────

class _MainContent extends StatelessWidget {
  final WeatherProvider provider;
  final List<Color> gradients;

  const _MainContent(
      {required this.provider, required this.gradients});

  @override
  Widget build(BuildContext context) {
    switch (provider.status) {
      case WeatherStatus.initial:
      case WeatherStatus.loading:
        return _LoadingView(
            height: MediaQuery.of(context).size.height * 0.65);

      case WeatherStatus.error:
        return ErrorDisplayWidget(
          message: provider.errorMessage,
          onRetry: () =>
              provider.fetchWeather(provider.currentCity),
        );

      case WeatherStatus.loaded:
        return _LoadedView(
            provider: provider, gradients: gradients);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _LoadingView
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  final double height;
  const _LoadingView({required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2.5),
            SizedBox(height: 20),
            Text(
              'Fetching weather data...',
              style:
                  TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _LoadedView — hero card + detail tiles + forecast list
// ─────────────────────────────────────────────────────────────────────────────

class _LoadedView extends StatelessWidget {
  final WeatherProvider provider;
  final List<Color> gradients;

  const _LoadedView(
      {required this.provider, required this.gradients});

  @override
  Widget build(BuildContext context) {
    final weather = provider.currentWeather!;
    final forecast = provider.forecast;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Current weather hero card ─────────────────────────────────────
        CurrentWeatherCard(weather: weather),

        const SizedBox(height: 20),

        // ── Humidity / Wind / Visibility / Pressure ───────────────────────
        WeatherDetailRow(weather: weather),

        const SizedBox(height: 28),

        // ── Weekly forecast ───────────────────────────────────────────────
        if (forecast != null) WeeklyForecastCard(forecast: forecast),

        const SizedBox(height: 16),

        // ── Attribution ───────────────────────────────────────────────────
        Center(
          child: Text(
            'Data provided by OpenWeatherMap',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
