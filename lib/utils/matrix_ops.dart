import 'dart:math' as math;

class MatrixOps {
  /// Suma dos matrices de dimensiones iguales (hasta 4x4).
  static List<List<double>> add(List<List<double>> a, List<List<double>> b) {
    final int rows = a.length;
    final int cols = a[0].length;
    if (b.length != rows || b[0].length != cols) {
      throw ArgumentError('Las dimensiones deben ser idénticas.');
    }
    final List<List<double>> result = List.generate(rows, (_) => List.filled(cols, 0.0));
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        result[r][c] = a[r][c] + b[r][c];
      }
    }
    return result;
  }

  /// Resta dos matrices de dimensiones iguales (hasta 4x4).
  static List<List<double>> subtract(List<List<double>> a, List<List<double>> b) {
    final int rows = a.length;
    final int cols = a[0].length;
    if (b.length != rows || b[0].length != cols) {
      throw ArgumentError('Las dimensiones deben ser idénticas.');
    }
    final List<List<double>> result = List.generate(rows, (_) => List.filled(cols, 0.0));
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        result[r][c] = a[r][c] - b[r][c];
      }
    }
    return result;
  }

  /// Multiplica dos matrices si las columnas de A coinciden con las filas de B (hasta 4x4).
  static List<List<double>> multiply(List<List<double>> a, List<List<double>> b) {
    final int aRows = a.length;
    final int aCols = a[0].length;
    final int bRows = b.length;
    final int bCols = b[0].length;
    if (aCols != bRows) {
      throw ArgumentError('Columnas de A ($aCols) deben coincidir con filas de B ($bRows).');
    }
    final List<List<double>> result = List.generate(aRows, (_) => List.filled(bCols, 0.0));
    for (int r = 0; r < aRows; r++) {
      for (int c = 0; c < bCols; c++) {
        double sum = 0.0;
        for (int k = 0; k < aCols; k++) {
          sum += a[r][k] * b[k][c];
        }
        result[r][c] = sum;
      }
    }
    return result;
  }

  /// Calcula la transpuesta de una matriz.
  static List<List<double>> transpose(List<List<double>> m) {
    final int rows = m.length;
    final int cols = m[0].length;
    final List<List<double>> result = List.generate(cols, (_) => List.filled(rows, 0.0));
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        result[c][r] = m[r][c];
      }
    }
    return result;
  }

  /// Multiplica una matriz por un escalar k.
  static List<List<double>> scalarMultiply(List<List<double>> m, double k) {
    final int rows = m.length;
    final int cols = m[0].length;
    final List<List<double>> result = List.generate(rows, (_) => List.filled(cols, 0.0));
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        result[r][c] = k * m[r][c];
      }
    }
    return result;
  }

  /// Traza de una matriz cuadrada.
  static double trace(List<List<double>> m) {
    if (m.length != m[0].length) {
      throw ArgumentError('La traza solo está definida para matrices cuadradas.');
    }
    double sum = 0.0;
    for (int i = 0; i < m.length; i++) {
      sum += m[i][i];
    }
    return sum;
  }

  /// Potencia de una matriz cuadrada A^n.
  static List<List<double>> power(List<List<double>> m, int p) {
    if (m.length != m[0].length) {
      throw ArgumentError('La potencia solo está definida para matrices cuadradas.');
    }
    if (p < 0) {
      throw ArgumentError('Potencia negativa no soportada directamente. Use la inversa primero.');
    }
    final int n = m.length;
    List<List<double>> result = List.generate(n, (r) => List.generate(n, (c) => r == c ? 1.0 : 0.0));
    List<List<double>> base = List.generate(n, (r) => List.from(m[r]));

    int exponent = p;
    while (exponent > 0) {
      if (exponent % 2 == 1) {
        result = multiply(result, base);
      }
      base = multiply(base, base);
      exponent ~/= 2;
    }
    return result;
  }

  /// Submatriz eliminando la fila `rowToRemove` y la columna `colToRemove`.
  static List<List<double>> getSubmatrix(List<List<double>> m, int rowToRemove, int colToRemove) {
    final int n = m.length;
    final List<List<double>> sub = [];
    for (int r = 0; r < n; r++) {
      if (r == rowToRemove) continue;
      final List<double> row = [];
      for (int c = 0; c < m[r].length; c++) {
        if (c == colToRemove) continue;
        row.add(m[r][c]);
      }
      sub.add(row);
    }
    return sub;
  }

  /// Determinante para matrices de 1x1 hasta 4x4 (expansión por Laplace).
  static double determinant(List<List<double>> m) {
    final int rows = m.length;
    final int cols = m[0].length;
    if (rows != cols) {
      throw ArgumentError('El determinante solo está definido para matrices cuadradas.');
    }
    if (rows > 4) {
      throw UnsupportedError('Soportado hasta matrices de 4x4.');
    }

    if (rows == 1) {
      return m[0][0];
    }
    if (rows == 2) {
      return m[0][0] * m[1][1] - m[0][1] * m[1][0];
    }
    if (rows == 3) {
      return m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) -
             m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) +
             m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]);
    }

    // Para 4x4 expansión por primera fila
    double det = 0.0;
    for (int c = 0; c < cols; c++) {
      final sub = getSubmatrix(m, 0, c);
      final sign = (c % 2 == 0) ? 1.0 : -1.0;
      det += sign * m[0][c] * determinant(sub);
    }
    return det;
  }

  /// Inversa de una matriz cuadrada de 1x1 hasta 4x4 usando Gauss-Jordan.
  static List<List<double>> inverse(List<List<double>> m) {
    final int n = m.length;
    if (n != m[0].length) {
      throw ArgumentError('La inversa solo está definida para matrices cuadradas.');
    }
    final double det = determinant(m);
    if (det.abs() < 1e-12) {
      throw ArgumentError('La matriz es singular (determinante = 0). No tiene inversa.');
    }

    // Crear matriz aumentada [M | I]
    final List<List<double>> aug = List.generate(n, (r) {
      final List<double> row = List.from(m[r]);
      for (int c = 0; c < n; c++) {
        row.add(r == c ? 1.0 : 0.0);
      }
      return row;
    });

    // Eliminación Gauss-Jordan
    for (int i = 0; i < n; i++) {
      // Buscar pivote
      int maxRow = i;
      for (int k = i + 1; k < n; k++) {
        if (aug[k][i].abs() > aug[maxRow][i].abs()) {
          maxRow = k;
        }
      }
      if (aug[maxRow][i].abs() < 1e-12) {
        throw ArgumentError('Matriz singular. No tiene inversa.');
      }
      // Intercambiar filas
      final temp = aug[i];
      aug[i] = aug[maxRow];
      aug[maxRow] = temp;

      // Normalizar fila pivote
      final pivot = aug[i][i];
      for (int j = 0; j < 2 * n; j++) {
        aug[i][j] /= pivot;
      }

      // Eliminar columna en otras filas
      for (int k = 0; k < n; k++) {
        if (k != i) {
          final factor = aug[k][i];
          for (int j = 0; j < 2 * n; j++) {
            aug[k][j] -= factor * aug[i][j];
          }
        }
      }
    }

    // Extraer submatriz derecha [I | M^-1]
    final List<List<double>> inv = List.generate(n, (_) => List.filled(n, 0.0));
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        double val = aug[r][c + n];
        if (val.abs() < 1e-12) val = 0.0;
        inv[r][c] = val;
      }
    }
    return inv;
  }

  /// Calcula el Rango de una matriz (hasta 4x4).
  static int rank(List<List<double>> m) {
    final int rows = m.length;
    final int cols = m[0].length;
    final List<List<double>> mat = List.generate(rows, (r) => List.from(m[r]));

    int rank = 0;
    List<bool> rowSelected = List.filled(rows, false);

    for (int col = 0; col < cols; col++) {
      int pivotRow = -1;
      for (int r = 0; r < rows; r++) {
        if (!rowSelected[r] && mat[r][col].abs() > 1e-10) {
          pivotRow = r;
          break;
        }
      }
      if (pivotRow != -1) {
        rank++;
        rowSelected[pivotRow] = true;
        for (int r = 0; r < rows; r++) {
          if (r != pivotRow && mat[r][col].abs() > 1e-10) {
            final factor = mat[r][col] / mat[pivotRow][col];
            for (int c = col; c < cols; c++) {
              mat[r][c] -= factor * mat[pivotRow][c];
            }
          }
        }
      }
    }
    return rank;
  }

  // ==========================================
  // OPERACIONES VECTORIALES (2D y 3D)
  // ==========================================

  /// Suma de vectores.
  static List<double> vectorAdd(List<double> u, List<double> v) {
    if (u.length != v.length) throw ArgumentError('Vectores de diferente dimensión.');
    return List.generate(u.length, (i) => u[i] + v[i]);
  }

  /// Resta de vectores.
  static List<double> vectorSubtract(List<double> u, List<double> v) {
    if (u.length != v.length) throw ArgumentError('Vectores de diferente dimensión.');
    return List.generate(u.length, (i) => u[i] - v[i]);
  }

  /// Producto Escalar (Dot Product u . v).
  static double dotProduct(List<double> u, List<double> v) {
    if (u.length != v.length) throw ArgumentError('Vectores de diferente dimensión.');
    double sum = 0.0;
    for (int i = 0; i < u.length; i++) {
      sum += u[i] * v[i];
    }
    return sum;
  }

  /// Producto Vectorial (Cross Product u x v, 3D).
  static List<double> crossProduct(List<double> u, List<double> v) {
    if (u.length != 3 || v.length != 3) {
      throw ArgumentError('El producto vectorial solo está definido para vectores en 3D.');
    }
    return [
      u[1] * v[2] - u[2] * v[1],
      u[2] * v[0] - u[0] * v[2],
      u[0] * v[1] - u[1] * v[0],
    ];
  }

  /// Norma / Magnitud de un vector ||v||.
  static double vectorMagnitude(List<double> v) {
    double sumSq = 0.0;
    for (final x in v) {
      sumSq += x * x;
    }
    return math.sqrt(sumSq);
  }

  /// Ángulo entre vectores en grados o radianes.
  static double angleBetweenVectors(List<double> u, List<double> v, {bool inDegrees = true}) {
    final double magU = vectorMagnitude(u);
    final double magV = vectorMagnitude(v);
    if (magU == 0 || magV == 0) throw ArgumentError('El vector cero no tiene dirección definible.');
    final double cosTheta = (dotProduct(u, v) / (magU * magV)).clamp(-1.0, 1.0);
    final double rad = math.acos(cosTheta);
    return inDegrees ? rad * 180 / math.pi : rad;
  }

  /// Vector Unitario u / ||u||.
  static List<double> unitVector(List<double> v) {
    final double mag = vectorMagnitude(v);
    if (mag == 0) throw ArgumentError('El vector cero no puede normalizarse.');
    return List.generate(v.length, (i) => v[i] / mag);
  }

  // ==========================================
  // FORMATEO DE RESULTADOS
  // ==========================================

  /// Formatea un double con un número adecuado de decimales.
  static String formatDouble(double val) {
    if (val.isNaN) return 'NaN';
    if (val.isInfinite) return 'Error';
    if (val == 0.0) return '0';
    if (val.abs() < 1e-12) return '0';
    if (val.abs() > 1e9 || val.abs() < 1e-4) {
      return val.toStringAsExponential(5);
    }
    String str = val.toStringAsFixed(6);
    if (str.contains('.')) {
      str = str.replaceAll(RegExp(r'0+$'), '');
      if (str.endsWith('.')) {
        str = str.substring(0, str.length - 1);
      }
    }
    return str;
  }

  /// Formatea la matriz para representarla de manera amigable.
  static String formatMatrix(List<List<double>> m) {
    return '[${m.map((row) => row.map((val) => formatDouble(val)).join(', ')).join('; ')}]';
  }

  /// Formatea un vector como [x, y, z].
  static String formatVector(List<double> v) {
    return '(${v.map((val) => formatDouble(val)).join(', ')})';
  }
}
