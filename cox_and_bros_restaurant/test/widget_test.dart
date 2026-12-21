import 'package:flutter_test/flutter_test.dart';
import 'package:cox_and_bros_restaurant/main.dart';

void main() {
  testWidgets('L\'application Restaurant Cox & Bros démarre', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CoxAndBrosApp());
    expect(find.byType(CoxAndBrosApp), findsOneWidget);
  });
}
