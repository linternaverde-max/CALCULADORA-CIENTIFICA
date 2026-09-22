import 'package:flutter_test/flutter_test.dart';
import 'package:scientific_matrix_calculator/main.dart';

void main() {
  testWidgets('Smoke test for Scientific Matrix Calculator App', (WidgetTester tester) async {
    await tester.pumpWidget(const ScientificMatrixCalculatorApp());
    await tester.pump(const Duration(seconds: 4)); // Avanzar tiempo de splash screen
    expect(find.byType(ScientificMatrixCalculatorApp), findsOneWidget);
  });
}
