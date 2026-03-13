// ─────────────────────────────────────────────────────────────────────────────
// widget_test.dart — smoke tests for the Weather Forecast App.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:weather_forecast_app/main.dart';
import 'package:weather_forecast_app/providers/weather_provider.dart';
import 'package:weather_forecast_app/screens/home_screen.dart';

void main() {
  group('WeatherApp', () {
    testWidgets('App renders without crashing', (WidgetTester tester) async {
      // Build the app — WeatherProvider auto-loads the default city.
      await tester.pumpWidget(const WeatherApp());

      // Should have a MaterialApp in the tree.
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('HomeScreen shows AppBar with correct title',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
          child: const MaterialApp(home: HomeScreen()),
        ),
      );

      // Give the widget time to render (not waiting for network).
      await tester.pump();

      // AppBar title 'Weather Forecast' should be visible.
      expect(find.text('Weather Forecast'), findsOneWidget);
    });

    testWidgets('HomeScreen shows loading indicator on startup',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
          child: const MaterialApp(home: HomeScreen()),
        ),
      );

      // On first pump the provider is loading.
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}

