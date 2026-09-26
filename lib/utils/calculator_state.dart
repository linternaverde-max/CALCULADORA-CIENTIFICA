import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';
import 'app_config.dart';
import 'math_parser.dart';
import 'matrix_ops.dart';

class CalculatorState extends ChangeNotifier {
  // ==========================================
  // 0. CONTROL DE CAPA ACTIVA (1 a 5)
  // ==========================================
  int activeLayer = 0; // 0: Científica, 1: Matricial/Vectorial, 2: Financiera, 3: Física, 4: Graficadora

  void setActiveLayer(int index) {
    if (index >= 0 && index < 5) {
      activeLayer = index;
      notifyListeners();
    }
  }

  // ==========================================
  // 1. ESTADO DE CALCULADORA CIENTÍFICA
  // ==========================================
  String currentExpr = '';
  String currentNum = '';
  String expressionText = '';
  String inputText = '0';
  String angleMode = 'DEG';
  double memoryValue = 0.0;
  bool shouldResetScreen = false;
  double? lastResult;

  // ==========================================
  // 2. ESTADO DE MATRICES (HASTA 4x4) Y VECTORES
  // ==========================================
  int matrixARows = 2;
  int matrixACols = 2;
  int matrixBRows = 2;
  int matrixBCols = 2;

  // Matrices de hasta 4x4
  List<List<double>> matrixA = List.generate(4, (_) => List.filled(4, 0.0));
  List<List<double>> matrixB = List.generate(4, (_) => List.filled(4, 0.0));

  double scalarK = 2.0;
  int matrixPowerP = 2;
  List<List<double>>? matrixResult;
  double? scalarResult;
  String? matrixError;

  // Estado de vectores (2D y 3D)
  int vectorDimension = 3; // 2 o 3
  List<double> vectorU = [1.0, 2.0, 3.0];
  List<double> vectorV = [4.0, 5.0, 6.0];
  List<double>? vectorResult;
  String? vectorError;

  // ==========================================
  // 3. ESTADO DEL HISTORIAL
  // ==========================================
  List<HistoryItem> historyList = [];

  CalculatorState() {
    _loadHistoryFromPrefs();
    loadSoundPreference();
  }

  // ==========================================
  // 4. FUNCIONALIDADES CIENTÍFICAS
  // ==========================================

  void toggleAngleMode() {
    angleMode = angleMode == 'DEG' ? 'RAD' : 'DEG';
    notifyListeners();
  }

  void handleClearAll() {
    currentExpr = '';
    currentNum = '';
    expressionText = '';
    inputText = '0';
    shouldResetScreen = false;
    notifyListeners();
  }

  void handleBackspace() {
    if (shouldResetScreen) {
      currentExpr = '';
      shouldResetScreen = false;
      _updateDisplayStrings();
      return;
    }

    final funcs = [
      'arcsin(', 'arccos(', 'arctan(',
      'asin(', 'acos(', 'atan(',
      'sinh(', 'cosh(', 'tanh(',
      'sin(', 'cos(', 'tan(',
      'log10(', 'log2(', 'log(',
      'ln(', 'sqrt(', 'cbrt(', 'abs(', 'exp('
    ];
    bool deletedFunc = false;
    for (final f in funcs) {
      if (currentExpr.endsWith(f)) {
        currentExpr = currentExpr.substring(0, currentExpr.length - f.length);
        deletedFunc = true;
        break;
      }
    }

    if (!deletedFunc && currentExpr.isNotEmpty) {
      currentExpr = currentExpr.substring(0, currentExpr.length - 1);
    }

    final match = RegExp(r'[\d\.]*$').firstMatch(currentExpr);
    currentNum = match != null ? match.group(0) ?? '' : '';

    _updateDisplayStrings();
  }

  void handleValInput(String val) {
    if (shouldResetScreen) {
      final isOperator = RegExp(r'[\+\-\*\/\^\%]').hasMatch(val);
      if (isOperator && lastResult != null) {
        currentExpr = lastResult!.toString() + val;
        currentNum = '';
      } else {
        currentExpr = val;
        currentNum = (val == '(' || val == ')') ? '' : val;
      }
      shouldResetScreen = false;
    } else {
      currentExpr += val;
      if (val == '(' || val == ')') {
        currentNum = '';
      } else {
        currentNum += val;
      }
    }
    _updateDisplayStrings();
  }

  void handleActionInput(String action) {
    if (shouldResetScreen) {
      final isPostfix = ['fact', 'sqr', 'cube', 'recip'].contains(action);
      if (isPostfix && lastResult != null) {
        currentExpr = lastResult!.toString();
      } else {
        currentExpr = '';
      }
      currentNum = '';
      shouldResetScreen = false;
    }

    if (action == 'fact') {
      currentExpr += '!';
      currentNum = '';
    } else if (action == 'sqr') {
      currentExpr += '^2';
      currentNum = '';
    } else if (action == 'cube') {
      currentExpr += '^3';
      currentNum = '';
    } else if (action == 'recip') {
      currentExpr += '^-1';
      currentNum = '';
    } else {
      currentExpr += '$action(';
      currentNum = '';
    }
    _updateDisplayStrings();
  }

  void handleToggleSign() {
    if (shouldResetScreen) {
      if (lastResult != null) {
        currentExpr = (-lastResult!).toString();
        currentNum = currentExpr;
        shouldResetScreen = false;
        _updateDisplayStrings();
      }
      return;
    }

    if (currentNum.isNotEmpty) {
      final len = currentNum.length;
      String negated = '';
      if (currentNum.startsWith('-')) {
        negated = currentNum.substring(1);
      } else {
        negated = '-$currentNum';
      }
      currentExpr = currentExpr.substring(0, currentExpr.length - len) + negated;
      currentNum = negated;
    } else {
      currentExpr += '-';
      currentNum = '-';
    }
    _updateDisplayStrings();
  }

  void handleDecimalPoint() {
    if (shouldResetScreen) {
      currentExpr = '0.';
      currentNum = '0.';
      shouldResetScreen = false;
      _updateDisplayStrings();
      return;
    }

    if (!currentNum.contains('.')) {
      if (currentNum.isEmpty || RegExp(r'[\+\-\*\/\^\(\%]$').hasMatch(currentExpr)) {
        currentExpr += '0.';
        currentNum = '0.';
      } else {
        currentExpr += '.';
        currentNum += '.';
      }
      _updateDisplayStrings();
    }
  }

  void evaluateScientific() {
    if (currentExpr.isEmpty) return;

    try {
      final double result = MathParser.eval(currentExpr, angleMode);
      final rawExpr = currentExpr;
      final formattedResult = MatrixOps.formatDouble(result);

      addGenericHistory(
        'sci',
        '${_formatExpressionVisual(rawExpr)} =',
        formattedResult,
        numericResult: result,
      );

      lastResult = result;
      currentExpr = result.toString();
      currentNum = result.toString();
      shouldResetScreen = true;

      expressionText = '${_formatExpressionVisual(rawExpr)} =';
      inputText = formattedResult;
    } catch (e) {
      inputText = e is FormatException ? e.message : 'Error';
      shouldResetScreen = true;
      lastResult = null;
    }
    notifyListeners();
  }

  // Operaciones de Memoria
  void memoryClear() {
    memoryValue = 0.0;
    notifyListeners();
  }

  void memoryRecall() {
    if (shouldResetScreen) {
      currentExpr = memoryValue.toString();
      currentNum = memoryValue.toString();
      shouldResetScreen = false;
    } else {
      currentExpr += memoryValue.toString();
      currentNum += memoryValue.toString();
    }
    _updateDisplayStrings();
  }

  void memoryAdd() {
    final double? currentVal = double.tryParse(inputText.replaceAll(',', ''));
    if (currentVal != null) {
      memoryValue += currentVal;
    }
    notifyListeners();
  }

  void memorySubtract() {
    final double? currentVal = double.tryParse(inputText.replaceAll(',', ''));
    if (currentVal != null) {
      memoryValue -= currentVal;
    }
    notifyListeners();
  }

  void memoryStore() {
    final double? currentVal = double.tryParse(inputText.replaceAll(',', ''));
    if (currentVal != null) {
      memoryValue = currentVal;
    }
    notifyListeners();
  }

  void _updateDisplayStrings() {
    expressionText = _formatExpressionVisual(currentExpr);
    inputText = currentNum.isEmpty ? '0' : _formatExpressionVisual(currentNum);
    notifyListeners();
  }

  String _formatExpressionVisual(String expr) {
    var display = expr;
    final replacements = [
      {'raw': 'arcsin', 'nice': 'sin⁻¹'},
      {'raw': 'arccos', 'nice': 'cos⁻¹'},
      {'raw': 'arctan', 'nice': 'tan⁻¹'},
      {'raw': 'asin', 'nice': 'sin⁻¹'},
      {'raw': 'acos', 'nice': 'cos⁻¹'},
      {'raw': 'atan', 'nice': 'tan⁻¹'},
      {'raw': 'sinh', 'nice': 'sinh'},
      {'raw': 'cosh', 'nice': 'cosh'},
      {'raw': 'tanh', 'nice': 'tanh'},
      {'raw': 'sin', 'nice': 'sin'},
      {'raw': 'cos', 'nice': 'cos'},
      {'raw': 'tan', 'nice': 'tan'},
      {'raw': 'sqrt', 'nice': '√'},
      {'raw': 'cbrt', 'nice': '∛'},
      {'raw': 'ln', 'nice': 'ln'},
      {'raw': 'log10', 'nice': 'log'},
      {'raw': 'log', 'nice': 'log'},
      {'raw': 'pi', 'nice': 'π'},
      {'raw': 'mod', 'nice': ' mod '},
      {'raw': '*', 'nice': ' × '},
      {'raw': '/', 'nice': ' ÷ '},
      {'raw': '+', 'nice': ' + '},
      {'raw': '-', 'nice': ' − '},
      {'raw': '^', 'nice': ' ^ '},
    ];

    for (final r in replacements) {
      display = display.replaceAll(r['raw']!, r['nice']!);
    }
    return display;
  }

  // ==========================================
  // 5. FUNCIONALIDADES DE MATRICES (HASTA 4x4)
  // ==========================================

  void updateMatrixADimensions(int rows, int cols) {
    matrixARows = rows.clamp(1, 4);
    matrixACols = cols.clamp(1, 4);
    notifyListeners();
  }

  void updateMatrixBDimensions(int rows, int cols) {
    matrixBRows = rows.clamp(1, 4);
    matrixBCols = cols.clamp(1, 4);
    notifyListeners();
  }

  void setMatrixAValue(int r, int c, double val) {
    if (r < 4 && c < 4) {
      matrixA[r][c] = val;
    }
  }

  void setMatrixBValue(int r, int c, double val) {
    if (r < 4 && c < 4) {
      matrixB[r][c] = val;
    }
  }

  void updateScalarK(double val) {
    scalarK = val;
    notifyListeners();
  }

  void updateMatrixPowerP(int p) {
    matrixPowerP = p;
    notifyListeners();
  }

  List<List<double>> _getTrimmedMatrix(List<List<double>> full, int rMax, int cMax) {
    return List.generate(rMax, (r) => List.generate(cMax, (c) => full[r][c]));
  }

  void matrixAdd() {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    if (matrixARows != matrixBRows || matrixACols != matrixBCols) {
      matrixError = 'Error de dimensión: Las dimensiones deben ser idénticas. (A: ${matrixARows}x$matrixACols, B: ${matrixBRows}x$matrixBCols)';
      notifyListeners();
      return;
    }

    try {
      final matA = _getTrimmedMatrix(matrixA, matrixARows, matrixACols);
      final matB = _getTrimmedMatrix(matrixB, matrixBRows, matrixBCols);

      final result = MatrixOps.add(matA, matB);
      matrixResult = result;

      addGenericHistory(
        'matrix',
        '${MatrixOps.formatMatrix(matA)} + ${MatrixOps.formatMatrix(matB)} =',
        MatrixOps.formatMatrix(result),
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixSubtract() {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    if (matrixARows != matrixBRows || matrixACols != matrixBCols) {
      matrixError = 'Error de dimensión: Las dimensiones deben ser idénticas. (A: ${matrixARows}x$matrixACols, B: ${matrixBRows}x$matrixBCols)';
      notifyListeners();
      return;
    }

    try {
      final matA = _getTrimmedMatrix(matrixA, matrixARows, matrixACols);
      final matB = _getTrimmedMatrix(matrixB, matrixBRows, matrixBCols);

      final result = MatrixOps.subtract(matA, matB);
      matrixResult = result;

      addGenericHistory(
        'matrix',
        '${MatrixOps.formatMatrix(matA)} − ${MatrixOps.formatMatrix(matB)} =',
        MatrixOps.formatMatrix(result),
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixMultiply() {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    if (matrixACols != matrixBRows) {
      matrixError = 'Error de dimensión: Columnas de A ($matrixACols) deben coincidir con filas de B ($matrixBRows).';
      notifyListeners();
      return;
    }

    try {
      final matA = _getTrimmedMatrix(matrixA, matrixARows, matrixACols);
      final matB = _getTrimmedMatrix(matrixB, matrixBRows, matrixBCols);

      final result = MatrixOps.multiply(matA, matB);
      matrixResult = result;

      addGenericHistory(
        'matrix',
        '${MatrixOps.formatMatrix(matA)} × ${MatrixOps.formatMatrix(matB)} =',
        MatrixOps.formatMatrix(result),
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixDeterminant(String name) {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    final targetName = name.toLowerCase();
    final rows = targetName == 'a' ? matrixARows : matrixBRows;
    final cols = targetName == 'a' ? matrixACols : matrixBCols;

    if (rows != cols) {
      matrixError = 'El determinante solo se puede calcular en matrices cuadradas.';
      notifyListeners();
      return;
    }

    try {
      final mat = _getTrimmedMatrix(
        targetName == 'a' ? matrixA : matrixB,
        rows,
        cols,
      );

      final det = MatrixOps.determinant(mat);
      scalarResult = det;

      addGenericHistory(
        'matrix',
        'det(${MatrixOps.formatMatrix(mat)}) =',
        MatrixOps.formatDouble(det),
        numericResult: det,
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixInverse(String name) {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    final targetName = name.toLowerCase();
    final rows = targetName == 'a' ? matrixARows : matrixBRows;
    final cols = targetName == 'a' ? matrixACols : matrixBCols;

    if (rows != cols) {
      matrixError = 'La inversa solo está definida para matrices cuadradas.';
      notifyListeners();
      return;
    }

    try {
      final mat = _getTrimmedMatrix(
        targetName == 'a' ? matrixA : matrixB,
        rows,
        cols,
      );

      final inv = MatrixOps.inverse(mat);
      matrixResult = inv;

      addGenericHistory(
        'matrix',
        '${MatrixOps.formatMatrix(mat)}⁻¹ =',
        MatrixOps.formatMatrix(inv),
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixTranspose(String name) {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    final targetName = name.toLowerCase();
    final rows = targetName == 'a' ? matrixARows : matrixBRows;
    final cols = targetName == 'a' ? matrixACols : matrixBCols;

    try {
      final mat = _getTrimmedMatrix(
        targetName == 'a' ? matrixA : matrixB,
        rows,
        cols,
      );

      final trans = MatrixOps.transpose(mat);
      matrixResult = trans;

      addGenericHistory(
        'matrix',
        '${MatrixOps.formatMatrix(mat)}ᵀ =',
        MatrixOps.formatMatrix(trans),
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixTrace(String name) {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    final targetName = name.toLowerCase();
    final rows = targetName == 'a' ? matrixARows : matrixBRows;
    final cols = targetName == 'a' ? matrixACols : matrixBCols;

    if (rows != cols) {
      matrixError = 'La traza solo está definida para matrices cuadradas.';
      notifyListeners();
      return;
    }

    try {
      final mat = _getTrimmedMatrix(targetName == 'a' ? matrixA : matrixB, rows, cols);
      final tr = MatrixOps.trace(mat);
      scalarResult = tr;

      addGenericHistory(
        'matrix',
        'tr(${MatrixOps.formatMatrix(mat)}) =',
        MatrixOps.formatDouble(tr),
        numericResult: tr,
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixRank(String name) {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    final targetName = name.toLowerCase();
    final rows = targetName == 'a' ? matrixARows : matrixBRows;
    final cols = targetName == 'a' ? matrixACols : matrixBCols;

    try {
      final mat = _getTrimmedMatrix(targetName == 'a' ? matrixA : matrixB, rows, cols);
      final rk = MatrixOps.rank(mat).toDouble();
      scalarResult = rk;

      addGenericHistory(
        'matrix',
        'rango(${MatrixOps.formatMatrix(mat)}) =',
        rk.toInt().toString(),
        numericResult: rk,
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixPower(String name) {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    final targetName = name.toLowerCase();
    final rows = targetName == 'a' ? matrixARows : matrixBRows;
    final cols = targetName == 'a' ? matrixACols : matrixBCols;

    if (rows != cols) {
      matrixError = 'La potencia solo se calcula en matrices cuadradas.';
      notifyListeners();
      return;
    }

    try {
      final mat = _getTrimmedMatrix(targetName == 'a' ? matrixA : matrixB, rows, cols);
      final powMat = MatrixOps.power(mat, matrixPowerP);
      matrixResult = powMat;

      addGenericHistory(
        'matrix',
        '${MatrixOps.formatMatrix(mat)}^$matrixPowerP =',
        MatrixOps.formatMatrix(powMat),
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void matrixScalarMultiply(String name) {
    matrixError = null;
    matrixResult = null;
    scalarResult = null;

    final targetName = name.toLowerCase();
    final rows = targetName == 'a' ? matrixARows : matrixBRows;
    final cols = targetName == 'a' ? matrixACols : matrixBCols;

    try {
      final mat = _getTrimmedMatrix(
        targetName == 'a' ? matrixA : matrixB,
        rows,
        cols,
      );

      final res = MatrixOps.scalarMultiply(mat, scalarK);
      matrixResult = res;

      addGenericHistory(
        'matrix',
        '${MatrixOps.formatDouble(scalarK)} · ${MatrixOps.formatMatrix(mat)} =',
        MatrixOps.formatMatrix(res),
      );
    } catch (e) {
      matrixError = e.toString();
    }
    notifyListeners();
  }

  void importKFromCalculator() {
    final double? val = double.tryParse(inputText.replaceAll(',', ''));
    if (val != null) {
      scalarK = val;
      notifyListeners();
    }
  }
  void sendResultToCalculator() {
    double? targetVal;
    if (scalarResult != null) {
      targetVal = scalarResult;
    } else if (matrixResult != null) {
      targetVal = matrixResult![0][0];
    }

    if (targetVal != null) {
      currentExpr = targetVal.toString();
      currentNum = targetVal.toString();
      shouldResetScreen = false;
      activeLayer = 0; // Cambiar a Capa Científica
      _updateDisplayStrings();
    }
  }

  void swapMatrices() {
    final tempRows = matrixARows;
    final tempCols = matrixACols;
    matrixARows = matrixBRows;
    matrixACols = matrixBCols;
    matrixBRows = tempRows;
    matrixBCols = tempCols;

    final tempA = matrixA;
    matrixA = matrixB;
    matrixB = tempA;

    notifyListeners();
  }

  void clearMatrices() {
    matrixA = List.generate(4, (_) => List.filled(4, 0.0));
    matrixB = List.generate(4, (_) => List.filled(4, 0.0));
    matrixResult = null;
    scalarResult = null;
    matrixError = null;
    notifyListeners();
  }

  void copyResultToA() {
    if (matrixResult == null) return;
    final res = matrixResult!;
    matrixARows = res.length;
    matrixACols = res[0].length;

    matrixA = List.generate(4, (_) => List.filled(4, 0.0));
    for (int r = 0; r < matrixARows; r++) {
      for (int c = 0; c < matrixACols; c++) {
        matrixA[r][c] = res[r][c];
      }
    }
    notifyListeners();
  }

  void copyResultToB() {
    if (matrixResult == null) return;
    final res = matrixResult!;
    matrixBRows = res.length;
    matrixBCols = res[0].length;

    matrixB = List.generate(4, (_) => List.filled(4, 0.0));
    for (int r = 0; r < matrixBRows; r++) {
      for (int c = 0; c < matrixBCols; c++) {
        matrixB[r][c] = res[r][c];
      }
    }
    notifyListeners();
  }

  // ==========================================
  // 6. OPERACIONES VECTORES (2D y 3D)
  // ==========================================

  void setVectorDimension(int dim) {
    if (dim == 2 || dim == 3) {
      vectorDimension = dim;
      if (dim == 2) {
        vectorU = [vectorU[0], vectorU[1]];
        vectorV = [vectorV[0], vectorV[1]];
      } else {
        vectorU = [vectorU[0], vectorU[1], vectorU.length > 2 ? vectorU[2] : 0.0];
        vectorV = [vectorV[0], vectorV[1], vectorV.length > 2 ? vectorV[2] : 0.0];
      }
      vectorResult = null;
      vectorError = null;
      notifyListeners();
    }
  }

  void setVectorUValue(int idx, double val) {
    if (idx < vectorU.length) {
      vectorU[idx] = val;
    }
  }

  void setVectorVValue(int idx, double val) {
    if (idx < vectorV.length) {
      vectorV[idx] = val;
    }
  }

  void calculateVectorAdd() {
    vectorError = null;
    vectorResult = null;
    try {
      final res = MatrixOps.vectorAdd(vectorU, vectorV);
      vectorResult = res;
      addGenericHistory(
        'vector',
        'u + v = ${MatrixOps.formatVector(vectorU)} + ${MatrixOps.formatVector(vectorV)}',
        MatrixOps.formatVector(res),
      );
    } catch (e) {
      vectorError = e.toString();
    }
    notifyListeners();
  }

  void calculateVectorSubtract() {
    vectorError = null;
    vectorResult = null;
    try {
      final res = MatrixOps.vectorSubtract(vectorU, vectorV);
      vectorResult = res;
      addGenericHistory(
        'vector',
        'u − v = ${MatrixOps.formatVector(vectorU)} − ${MatrixOps.formatVector(vectorV)}',
        MatrixOps.formatVector(res),
      );
    } catch (e) {
      vectorError = e.toString();
    }
    notifyListeners();
  }

  void calculateVectorDotProduct() {
    vectorError = null;
    vectorResult = null;
    try {
      final res = MatrixOps.dotProduct(vectorU, vectorV);
      scalarResult = res;
      addGenericHistory(
        'vector',
        'u · v = ${MatrixOps.formatVector(vectorU)} · ${MatrixOps.formatVector(vectorV)}',
        MatrixOps.formatDouble(res),
        numericResult: res,
      );
    } catch (e) {
      vectorError = e.toString();
    }
    notifyListeners();
  }

  void calculateVectorCrossProduct() {
    vectorError = null;
    vectorResult = null;
    if (vectorDimension != 3) {
      vectorError = 'El producto vectorial sólo está definido para vectores en 3D.';
      notifyListeners();
      return;
    }
    try {
      final res = MatrixOps.crossProduct(vectorU, vectorV);
      vectorResult = res;
      addGenericHistory(
        'vector',
        'u × v = ${MatrixOps.formatVector(vectorU)} × ${MatrixOps.formatVector(vectorV)}',
        MatrixOps.formatVector(res),
      );
    } catch (e) {
      vectorError = e.toString();
    }
    notifyListeners();
  }

  void calculateVectorMagnitude(String name) {
    vectorError = null;
    vectorResult = null;
    final vec = name.toLowerCase() == 'u' ? vectorU : vectorV;
    try {
      final mag = MatrixOps.vectorMagnitude(vec);
      scalarResult = mag;
      addGenericHistory(
        'vector',
        '||$name|| = ||${MatrixOps.formatVector(vec)}||',
        MatrixOps.formatDouble(mag),
        numericResult: mag,
      );
    } catch (e) {
      vectorError = e.toString();
    }
    notifyListeners();
  }

  void calculateVectorAngle() {
    vectorError = null;
    vectorResult = null;
    try {
      final deg = MatrixOps.angleBetweenVectors(vectorU, vectorV, inDegrees: true);
      scalarResult = deg;
      addGenericHistory(
        'vector',
        'θ(u, v) =',
        '${MatrixOps.formatDouble(deg)}°',
        numericResult: deg,
      );
    } catch (e) {
      vectorError = e.toString();
    }
    notifyListeners();
  }

  void calculateVectorUnit(String name) {
    vectorError = null;
    vectorResult = null;
    final vec = name.toLowerCase() == 'u' ? vectorU : vectorV;
    try {
      final unit = MatrixOps.unitVector(vec);
      vectorResult = unit;
      addGenericHistory(
        'vector',
        'û_$name =',
        MatrixOps.formatVector(unit),
      );
    } catch (e) {
      vectorError = e.toString();
    }
    notifyListeners();
  }

  // ==========================================
  // 7. CONTROL DEL HISTORIAL (PREFS)
  // ==========================================

  Future<void> _loadHistoryFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString('sci_mat_calc_history');
      if (raw != null) {
        final List<dynamic> decoded = json.decode(raw);
        historyList = decoded.map((map) => HistoryItem.fromMap(map)).toList();
        notifyListeners();
      }
    } catch (e) {
      // Ignorar errores silenciosamente
    }
  }

  Future<void> _saveHistoryToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> maps = historyList.map((item) => item.toMap()).toList();
      await prefs.setString('sci_mat_calc_history', json.encode(maps));
    } catch (e) {
      // Ignorar
    }
  }

  void _addHistoryItem(HistoryItem item) {
    historyList.insert(0, item);
    if (historyList.length > 50) {
      historyList.removeLast();
    }
    _saveHistoryToPrefs();
    notifyListeners();
  }

  void addGenericHistory(String type, String expression, String result, {double? numericResult}) {
    final item = HistoryItem(
      type: type,
      expression: expression,
      result: result,
      numericResult: numericResult,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    _addHistoryItem(item);
  }

  void clearHistory() {
    historyList.clear();
    _saveHistoryToPrefs();
    notifyListeners();
  }

  void loadHistoryItem(HistoryItem item) {
    if (item.type == 'sci') {
      if (item.numericResult != null) {
        currentExpr = item.numericResult!.toString();
        currentNum = item.numericResult!.toString();
        shouldResetScreen = true;
        _updateDisplayStrings();
      }
    } else {
      if (item.numericResult != null) {
        scalarK = item.numericResult!;
        notifyListeners();
      }
    }
  }

  void addBusinessHistoryItem({
    required String title,
    required String expression,
    required String result,
    double? numericResult,
  }) {
    _addHistoryItem(
      HistoryItem(
        type: 'business',
        expression: '$title: $expression =',
        result: result,
        numericResult: numericResult,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void addGraphHistoryItem({
    required String expression,
    required String result,
  }) {
    _addHistoryItem(
      HistoryItem(
        type: 'graph',
        expression: 'f(x) = $expression',
        result: result,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void addAccountingHistoryItem({
    required String title,
    required String expression,
    required String result,
    double? numericResult,
  }) {
    _addHistoryItem(
      HistoryItem(
        type: 'accounting',
        expression: '$title: $expression =',
        result: result,
        numericResult: numericResult,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  // ==========================================
  // 8. PREFERENCIAS DE SONIDO
  // ==========================================

  Future<void> loadSoundPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      AppConfig.clickSoundEnabled = prefs.getBool('sci_mat_calc_sound') ?? true;
      notifyListeners();
    } catch (e) {
      // Ignorar
    }
  }

  void toggleClickSound() async {
    AppConfig.clickSoundEnabled = !AppConfig.clickSoundEnabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sci_mat_calc_sound', AppConfig.clickSoundEnabled);
    } catch (e) {
      // Ignorar
    }
  }
}
