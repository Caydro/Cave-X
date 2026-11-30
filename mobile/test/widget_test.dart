import 'package:cave_x/app/app.dart';
import 'package:cave_x/core/config/app_config.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() async {
    AppConfig.initialize(flavor: AppFlavor.dev);
    await initDependencies();
  });

  tearDown(() {
    sl.reset();
  });

  testWidgets('CaveXApp boots up and renders home navigation shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CaveXApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Verify Splash Screen is initially visible
    expect(find.text('CAVE X'), findsOneWidget);
    expect(find.text('HIGH PERFORMANCE HARDWARE & PC BUILDS'), findsOneWidget);

    // Pump past the animated splash screen and route transition
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 600));

    // Verify Brand Title on HomeScreen
    expect(find.text('CAVE X'), findsOneWidget);
    expect(find.text('HARDWARE'), findsOneWidget);

    // Verify Bottom Navigation items
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.grid_view_outlined), findsOneWidget);
    expect(find.byIcon(Icons.memory_outlined), findsOneWidget);
    expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);

    // Verify PC Builder callout exists on Home
    expect(find.text('PC BUILDER ENGINE'), findsOneWidget);
  });
}
