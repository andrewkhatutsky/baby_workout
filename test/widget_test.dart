import 'package:flutter_test/flutter_test.dart';

import 'package:baby_workout/main.dart';

void main() {
  testWidgets('App launches and shows home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BabyWorkoutApp());

    // Verify that the home screen is shown.
    expect(find.text('Baby Workout'), findsOneWidget);
    expect(find.text('Home Screen - Start Workout Button Goes Here'), findsOneWidget);
  });
}
