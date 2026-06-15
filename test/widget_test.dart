// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:farmcare/main.dart';

void main() {
  testWidgets('FarmCare smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmCareApp());
    expect(find.text('FarmCare'), findsWidgets);
  });
}