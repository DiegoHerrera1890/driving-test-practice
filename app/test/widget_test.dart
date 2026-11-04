// Basic smoke test for the driving test practice app.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:driving_test_practice/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App renders the home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const DrivingTestApp());
    await tester.pump();

    expect(find.text('Driving Test Practice'), findsOneWidget);
  });
}
