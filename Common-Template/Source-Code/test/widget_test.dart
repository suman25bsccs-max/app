import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_alert/main.dart';

void main() {
  testWidgets('LeakAlert full navigation, valve, blueprint, sensor & theme flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LeakAlertApp());

    expect(find.text('LeakAlert'), findsOneWidget);
    expect(find.text('Smart IoT Water Leakage Monitoring'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Dashboard cards
    expect(find.text('Total Sensors'), findsOneWidget);
    expect(find.text('Active Sensors'), findsOneWidget);
    expect(find.text('Detected Leaks'), findsOneWidget);
    expect(find.text('Water Flow'), findsOneWidget);
    expect(find.text('Smart Valve Control'), findsOneWidget);

    // Valve toggle
    await tester.tap(find.text('Turn Valve OFF'));
    await tester.pumpAndSettle();
    expect(find.text('Turn Valve ON'), findsOneWidget);

    // Navigate to House Blueprint (3 floors + 3D toggle)
    await tester.tap(find.text('House Blueprint').first);
    await tester.pumpAndSettle();
    expect(find.text('1st Floor'), findsOneWidget);
    expect(find.text('2nd Floor'), findsOneWidget);
    expect(find.text('3rd Floor'), findsOneWidget);

    await tester.tap(find.text('2nd Floor'));
    await tester.pumpAndSettle();
    expect(find.text('2nd Floor • Living Quarters'), findsOneWidget);

    await tester.tap(find.text('3D House View'));
    await tester.pumpAndSettle();
    expect(find.text('2D Blueprint'), findsOneWidget);

    // Navigate to Sensors & open Add Sensor dialog
    await tester.tap(find.text('Sensors').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Sensor'));
    await tester.pumpAndSettle();
    expect(find.text('Add Water Sensor'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Navigate to Alerts, Analytics, Settings
    await tester.tap(find.text('Alerts').first);
    await tester.pumpAndSettle();
    expect(find.text('Clear Resolved'), findsOneWidget);

    await tester.tap(find.text('Analytics').first);
    await tester.pumpAndSettle();
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Dark Mode'), findsOneWidget);
  });
}
