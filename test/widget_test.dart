import 'package:flutter_test/flutter_test.dart';

import 'package:gym_progress/main.dart';

void main() {
  testWidgets('App displays dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const GymProgressApp());

    expect(find.text('GYM PROGRESS AI'), findsOneWidget);
  });
}
