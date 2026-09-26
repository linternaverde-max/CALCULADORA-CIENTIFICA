import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scientific_matrix_calculator/main.dart';
import 'package:scientific_matrix_calculator/screens/home_screen.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Smoke test for Scientific Matrix Calculator App Splash', (WidgetTester tester) async {
    await tester.pumpWidget(const ScientificMatrixCalculatorApp());
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(ScientificMatrixCalculatorApp), findsOneWidget);
  });

  testWidgets('Smoke test for HomeScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(),
      ),
    );
    await tester.pump();
    expect(find.text('Calculadora '), findsOneWidget);
  });
}
