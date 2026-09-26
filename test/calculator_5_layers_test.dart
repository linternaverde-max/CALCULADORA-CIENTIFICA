import 'package:flutter_test/flutter_test.dart';
import 'package:scientific_matrix_calculator/utils/math_parser.dart';
import 'package:scientific_matrix_calculator/utils/matrix_ops.dart';
import 'package:scientific_matrix_calculator/utils/financial_ops.dart';
import 'package:scientific_matrix_calculator/utils/physics_ops.dart';

void main() {
  group('Capa 1: Calculadora Científica Completa & MathParser', () {
    test('Evaluación de expresiones trigonométricas e hiperbólicas', () {
      expect(MathParser.eval('sin(30)', 'DEG'), closeTo(0.5, 1e-5));
      expect(MathParser.eval('cos(0)', 'RAD'), closeTo(1.0, 1e-5));
      expect(MathParser.eval('sinh(0)', 'RAD'), closeTo(0.0, 1e-5));
      expect(MathParser.eval('cosh(0)', 'RAD'), closeTo(1.0, 1e-5));
      expect(MathParser.eval('5!', 'DEG'), equals(120.0));
      expect(MathParser.eval('sqrt(16)', 'DEG'), equals(4.0));

      // Test Porcentaje Tradicional (%)
      expect(MathParser.eval('200 + 15%', 'DEG'), equals(230.0));
      expect(MathParser.eval('200 - 15%', 'DEG'), equals(170.0));
      expect(MathParser.eval('200 * 15%', 'DEG'), equals(30.0));
      expect(MathParser.eval('200 / 15%', 'DEG'), closeTo(1333.33333, 1e-4));
      expect(MathParser.eval('50%', 'DEG'), equals(0.5));

      // Test Operador Módulo (mod)
      expect(MathParser.eval('10 mod 3', 'DEG'), equals(1.0));
      expect(MathParser.eval('14 MOD 5', 'DEG'), equals(4.0));
    });

    test('Evaluación con variable x (para Graficadora)', () {
      expect(MathParser.evalWithX('x^2 - 4', 3.0, 'DEG'), equals(5.0));
      expect(MathParser.evalWithX('2*x + 1', 2.5, 'DEG'), equals(6.0));
      expect(MathParser.evalWithX('sin(x)', 0.0, 'RAD'), closeTo(0.0, 1e-5));
    });

    test('Auto-cierre de paréntesis y multiplicación implícita', () {
      expect(MathParser.eval('sin(30', 'DEG'), closeTo(0.5, 1e-5));
      expect(MathParser.eval('(2 + 3)*(4 + 5', 'DEG'), equals(45.0));
      expect(MathParser.eval('5(3+2)', 'DEG'), equals(25.0));
      expect(MathParser.eval('(1+2)(3+4)', 'DEG'), equals(21.0));
    });
  });

  group('Capa 2: Calculadora Matricial (hasta 4x4) y Vectorial', () {
    test('Determinante de matrices 3x3 y 4x4', () {
      final m3 = [
        [1.0, 2.0, 3.0],
        [0.0, 1.0, 4.0],
        [5.0, 6.0, 0.0],
      ];
      expect(MatrixOps.determinant(m3), equals(1.0));

      final m4 = [
        [1.0, 0.0, 2.0, 1.0],
        [0.0, 1.0, 0.0, 2.0],
        [2.0, 0.0, 1.0, 0.0],
        [1.0, 2.0, 0.0, 1.0],
      ];
      expect(MatrixOps.determinant(m4), closeTo(8.0, 1e-4));
    });

    test('Inversa de matriz 3x3', () {
      final m = [
        [1.0, 2.0, 3.0],
        [0.0, 1.0, 4.0],
        [5.0, 6.0, 0.0],
      ];
      final inv = MatrixOps.inverse(m);
      final prod = MatrixOps.multiply(m, inv);
      expect(prod[0][0], closeTo(1.0, 1e-5));
      expect(prod[0][1], closeTo(0.0, 1e-5));
      expect(prod[1][1], closeTo(1.0, 1e-5));
    });

    test('Traza, Rango y Potencia', () {
      final m = [
        [2.0, 1.0],
        [0.0, 3.0],
      ];
      expect(MatrixOps.trace(m), equals(5.0));
      expect(MatrixOps.rank(m), equals(2));

      final pow2 = MatrixOps.power(m, 2);
      expect(pow2[0][0], equals(4.0));
      expect(pow2[0][1], equals(5.0));
      expect(pow2[1][1], equals(9.0));
    });

    test('Operaciones Vectoriales (2D y 3D)', () {
      final u = [1.0, 2.0, 3.0];
      final v = [4.0, 5.0, 6.0];

      expect(MatrixOps.dotProduct(u, v), equals(32.0));

      final cross = MatrixOps.crossProduct(u, v);
      expect(cross, equals([-3.0, 6.0, -3.0]));

      expect(MatrixOps.vectorMagnitude([3.0, 4.0]), equals(5.0));

      final angle = MatrixOps.angleBetweenVectors([1.0, 0.0], [0.0, 1.0], inDegrees: true);
      expect(angle, closeTo(90.0, 1e-4));
    });
  });

  group('Capa 3: Calculadora Financiera y de Negocios', () {
    test('TVM (Valor del Dinero en el Tiempo)', () {
      final fv = FinancialOps.calculateFV(pv: -1000, pmt: 0, ratePct: 5, n: 2);
      expect(fv, closeTo(1102.5, 1e-2));

      final pv = FinancialOps.calculatePV(fv: 1102.5, pmt: 0, ratePct: 5, n: 2);
      expect(pv, closeTo(-1000, 1e-2));
    });

    test('ROI y Márgenes', () {
      final roi = FinancialOps.calculateROI(initialCost: 1000, finalValue: 1500);
      expect(roi, equals(50.0));

      final margin = FinancialOps.calculateProfitMargin(cost: 70, price: 100);
      expect(margin, equals(30.0));
    });

    test('Punto de Equilibrio (Break-Even)', () {
      final result = FinancialOps.breakEvenAnalysis(fixedCosts: 10000, variableCostPerUnit: 20, pricePerUnit: 50);
      expect(result['units']!, closeTo(333.33, 1e-1));
      expect(result['marginPerUnit'], equals(30.0));
    });

    test('VAN (NPV) y TIR (IRR)', () {
      final npv = FinancialOps.calculateNPV(
        discountRatePct: 10,
        initialInvestment: 1000,
        cashFlows: [500, 700],
      );
      expect(npv, closeTo(33.05, 1e-1));

      final irr = FinancialOps.calculateIRR(
        initialInvestment: 1000,
        cashFlows: [600, 600],
      );
      expect(irr, closeTo(13.06, 1e-1));
    });
  });

  group('Capa 4: Ciencia Física (Mecánica y Electricidad/Magnetismo)', () {
    test('Cinemática MRUA y Segunda Ley de Newton', () {
      final formulas = PhysicsOps.getFormulas();
      final mrua = formulas.firstWhere((f) => f['id'] == 'mrua_v');
      final calcMrua = mrua['calculate'] as PhysicsResult Function(Map<String, double>);

      final resV = calcMrua({'v0': 10, 'a': 2, 't': 5});
      expect(resV.value, equals(20.0));

      final newton = formulas.firstWhere((f) => f['id'] == 'newton_f');
      final calcNewton = newton['calculate'] as PhysicsResult Function(Map<String, double>);
      final resF = calcNewton({'m': 10, 'a': 9.81});
      expect(resF.value, closeTo(98.1, 1e-2));
    });

    test('Ley de Ohm y Potencia Eléctrica', () {
      final formulas = PhysicsOps.getFormulas();
      final ohm = formulas.firstWhere((f) => f['id'] == 'ohm_v');
      final calcOhm = ohm['calculate'] as PhysicsResult Function(Map<String, double>);

      final resOhm = calcOhm({'i': 2.5, 'r': 100});
      expect(resOhm.value, equals(250.0));
    });

    test('Desglose de diccionario de unidades de medida', () {
      final formulas = PhysicsOps.getFormulas();
      final newton = formulas.firstWhere((f) => f['id'] == 'newton_f');
      final units = PhysicsOps.getUnitsForFormula(newton);

      expect(units.any((u) => u.symbol == 'N'), isTrue);
      expect(units.any((u) => u.symbol == 'kg'), isTrue);
      expect(units.any((u) => u.symbol == 'm/s²'), isTrue);

      final nInfo = PhysicsOps.unitDictionary['N']!;
      expect(nInfo.name, equals('Newton(s)'));
      expect(nInfo.equivalence, contains('kg·m/s²'));
    });
  });

  group('Capa 5: Graficadora de Funciones (2D y 3D)', () {
    test('Evaluación de puntos en cuadrantes 2D', () {
      final q1 = MathParser.evalWithX('x^2 + 1', 2.0, 'DEG'); // Q-I (2, 5)
      expect(q1, equals(5.0));

      final q2 = MathParser.evalWithX('x^2 + 1', -2.0, 'DEG'); // Q-II (-2, 5)
      expect(q2, equals(5.0));

      final q3 = MathParser.evalWithX('-x^2 - 1', -2.0, 'DEG'); // Q-III (-2, -5)
      expect(q3, equals(-5.0));

      final q4 = MathParser.evalWithX('-x^2 - 1', 2.0, 'DEG'); // Q-IV (2, -5)
      expect(q4, equals(-5.0));
    });

    test('Evaluación de funciones en 3D z = f(x, y) y detección de raíces reales vs complejas', () {
      final zReal = MathParser.evalWithXY('x^2 + y^2 - 9', 3.0, 0.0, 'DEG');
      expect(zReal, equals(0.0)); // Raíz real en (3, 0, 0)

      final zComplexSurface = MathParser.evalWithXY('x^2 + y^2 + 4', 0.0, 0.0, 'DEG');
      expect(zComplexSurface, equals(4.0)); // z_min > 0, requiere x, y complejas
    });
  });
}
