import 'package:flutter_test/flutter_test.dart';
import 'package:savings_goal_tracker/main.dart';

void main() {
  testWidgets('App starts and displays home page', (WidgetTester tester) async {
    await tester.pumpWidget(const SavingsGoalApp());
    await tester.pumpAndSettle();

    expect(find.text('Savings Goal Tracker'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
