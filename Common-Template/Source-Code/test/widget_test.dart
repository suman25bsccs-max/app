import 'package:flutter_test/flutter_test.dart';
import 'package:leak_alert/main.dart';

void main() {
  testWidgets('LeakAlert app boots and navigates to shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LeakAlertApp());

    expect(find.text('LeakAlert'), findsOneWidget);
    expect(find.text('Smart IoT Water Leakage Monitoring'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
  });
}
