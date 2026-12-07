import 'package:flutter_test/flutter_test.dart';
import 'package:solar_advisor/main.dart';

void main() {
  testWidgets('Solar Advisor home screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const SolarAdvisorApp());

    expect(find.text('Solar Advisor'), findsWidgets);
    expect(find.text('Welcome to Solar Advisor!'), findsOneWidget);
  });
}
