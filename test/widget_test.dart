import 'package:flutter_test/flutter_test.dart';
import 'package:greenleaf_water_detective/main.dart';

void main() {
  testWidgets('Greenleaf Detective app loads', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GreenleafApp());

    expect(find.text('Greenleaf Detective'), findsOneWidget);
    expect(find.text('CASE FILE 001'), findsOneWidget);
    expect(find.text('Save the Greenhouse!'), findsOneWidget);
  });
}