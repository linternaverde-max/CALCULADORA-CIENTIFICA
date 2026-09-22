import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_container.dart';
import '../utils/calculator_state.dart';
import '../utils/math_parser.dart';
import '../utils/matrix_ops.dart';

class GrapherScreen extends StatefulWidget {
  final CalculatorState state;

  const GrapherScreen({super.key, required this.state});

  @override
  State<GrapherScreen> createState() => _GrapherScreenState();
}

class _GrapherScreenState extends State<GrapherScreen> {
  // Modo de visualización: false = 2D (y = f(x)), true = 3D (z = f(x, y))
  bool _is3DMode = false;

  // Expresiones de funciones 2D
  final _f1Ctrl = TextEditingController(text: 'sin(x)');
  final _f2Ctrl = TextEditingController(text: 'x^2 - 4');
  final _f3Ctrl = TextEditingController(text: '2*x + 1');

  bool _showF1 = true;
  bool _showF2 = false;
  bool _showF3 = false;

  // Expresiones de funciones 3D z = f(x,y)
  final _f3DCtrl = TextEditingController(text: 'sin(sqrt(x^2 + y^2))');
  final List<String> _presets3D = [
    'x^2 + y^2 - 9',
    'x^2 + y^2 + 4',
    'sin(sqrt(x^2 + y^2))',
    'x^2 - y^2',
    'cos(x) * sin(y)',
    '-(x^2 + y^2 + 2)',
  ];

  // Parámetros de transformación 2D (Plano Cartesiano 4 Cuadrantes)
  double _centerX = 0.0;
  double _centerY = 0.0;
  double _scale2D = 30.0; // Píxeles por unidad

  // Parámetros de transformación 3D (Espacio Cartesiano 3D x, y, z)
  double _rotX = 0.5; // Elevación (radianes)
  double _rotY = -0.6; // Azimut (radianes)
  double _panX3D = 0.0;
  double _panY3D = 0.0;
  double _scale3D = 25.0; // Píxeles por unidad

  // Coordenada de inspección del cursor (2D)
  double _traceX = 0.0;
  bool _showTrace = false;

  // Resultados de análisis
  String _analysisReport = '';

  @override
  void dispose() {
    _f1Ctrl.dispose();
    _f2Ctrl.dispose();
    _f3Ctrl.dispose();
    _f3DCtrl.dispose();
    super.dispose();
  }

  void _resetView() {
    setState(() {
      if (_is3DMode) {
        _rotX = 0.5;
        _rotY = -0.6;
        _panX3D = 0.0;
        _panY3D = 0.0;
        _scale3D = 25.0;
      } else {
        _centerX = 0.0;
        _centerY = 0.0;
        _scale2D = 30.0;
        _traceX = 0.0;
      }
    });
  }

  void _zoomIn() {
    setState(() {
      if (_is3DMode) {
        _scale3D = (_scale3D * 1.25).clamp(8.0, 150.0);
      } else {
        _scale2D = (_scale2D * 1.25).clamp(5.0, 300.0);
      }
    });
  }

  void _zoomOut() {
    setState(() {
      if (_is3DMode) {
        _scale3D = (_scale3D / 1.25).clamp(8.0, 150.0);
      } else {
        _scale2D = (_scale2D / 1.25).clamp(5.0, 300.0);
      }
    });
  }

  void _analyzeFunction(String expr) {
    if (expr.trim().isEmpty) return;
    try {
      final List<String> notes = [];

      if (_is3DMode) {
        notes.add('Análisis de Función Tridimensional z(x,y) = $expr:');
        
        double minZ = double.infinity;
        double maxZ = -double.infinity;
        final List<String> realRootSamples = [];
        int sampledPoints = 0;

        for (double x = -5.0; x <= 5.0; x += 0.25) {
          for (double y = -5.0; y <= 5.0; y += 0.25) {
            try {
              final z = MathParser.evalWithXY(expr, x, y, widget.state.angleMode);
              if (!z.isNaN && !z.isInfinite) {
                sampledPoints++;
                if (z < minZ) minZ = z;
                if (z > maxZ) maxZ = z;

                if (z.abs() < 0.08 && realRootSamples.length < 5) {
                  realRootSamples.add('(${MatrixOps.formatDouble(x)}, ${MatrixOps.formatDouble(y)}, 0)');
                }
              }
            } catch (_) {}
          }
        }

        if (sampledPoints == 0 || minZ.isInfinite) {
          notes.add('• No se pudo evaluar la función en el dominio muestreado.');
        } else {
          notes.add('• Dominio Evaluado: [-5, 5] × [-5, 5] ($sampledPoints puntos)');
          notes.add('• Rango de Altura Z: [${MatrixOps.formatDouble(minZ)}, ${MatrixOps.formatDouble(maxZ)}]');

          final hasZeroCrossings = (minZ <= 0 && maxZ >= 0);

          if (hasZeroCrossings) {
            notes.add('✔ Raíces Reales (z = 0 en ℝ²): ¡DETECTADAS!');
            if (realRootSamples.isNotEmpty) {
              notes.add('  Puntos muestra (x, y, 0): ${realRootSamples.join(", ")}');
            } else {
              notes.add('  La superficie cruza el plano z = 0 formando contornos continuos.');
            }
            notes.add('★ Raíces Complejas (ℂ²): Presentes (Extensión analítica de soluciones reales e imaginarias).');
          } else {
            notes.add('✖ Raíces Reales (z = 0 en ℝ²): NO EXISTEN (Superficie estrictamente ${minZ > 0 ? "positiva z > 0" : "negativa z < 0"}).');
            notes.add('★ Raíces Complejas (ℂ²): ¡EXISTEN! Al no cruzar el plano real z = 0, todas las soluciones para f(x,y)=0 requieren números complejos/imaginarios en ℂ².');
            if (expr.contains('x^2') || expr.contains('y^2')) {
              notes.add('  Ejemplo: Componentes imaginarias puras x, y ∈ ℂ (ej. en x²+y²+c=0, x = ±i√(y²+c)).');
            }
          }
        }
      } else {
        // Modo 2D
        notes.add('Análisis de f(x) = $expr en 2D:');
        try {
          final y0 = MathParser.evalWithX(expr, 0.0, widget.state.angleMode);
          notes.add('• Intersección Eje Y: (0, ${MatrixOps.formatDouble(y0)})');
        } catch (_) {}

        final List<double> roots = [];
        double prevY = double.nan;
        for (double x = -10.0; x <= 10.0; x += 0.1) {
          try {
            final y = MathParser.evalWithX(expr, x, widget.state.angleMode);
            if (!prevY.isNaN && (prevY * y <= 0)) {
              roots.add(x);
            }
            prevY = y;
          } catch (_) {}
        }

        if (roots.isNotEmpty) {
          final rootStrs = roots.take(4).map((r) => MatrixOps.formatDouble(r)).join(', ');
          notes.add('• Raíces Reales (f(x)=0): x ≈ [$rootStrs]');
        } else {
          notes.add('• No se detectaron raíces reales simples en [-10, 10]');
          notes.add('★ Raíces Complejas: La función requiere ceros en el plano complejo ℂ.');
        }
      }

      setState(() {
        _analysisReport = notes.join('\n');
      });

      widget.state.addGenericHistory(
        'grapher',
        'Graficadora ${_is3DMode ? "3D z(x,y)" : "2D f(x)"} = $expr',
        'Análisis cartesiano generado',
      );
    } catch (e) {
      setState(() {
        _analysisReport = 'Error al analizar la función: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _is3DMode ? 'Graficadora Cartesiana 3D (x, y, z)' : 'Graficadora Cartesiana 2D (x, y)',
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: primaryText),
                ),
                Text(
                  _is3DMode ? 'Superficies y funciones z = f(x, y)' : 'Plano cartesiano en 4 cuadrantes y(x)',
                  style: GoogleFonts.outfit(fontSize: 11, color: secondaryText),
                ),
              ],
            ),
            Row(
              children: [
                // Selector de modo 2D vs 3D
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => setState(() => _is3DMode = false),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: !_is3DMode ? const Color(0xFF6366F1) : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('2D', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: !_is3DMode ? Colors.white : secondaryText)),
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() => _is3DMode = true),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _is3DMode ? const Color(0xFFC084FC) : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('3D (x,y,z)', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: _is3DMode ? Colors.white : secondaryText)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildToolBtn(Icons.zoom_in, 'Zoom +', _zoomIn),
                const SizedBox(width: 4),
                _buildToolBtn(Icons.zoom_out, 'Zoom -', _zoomOut),
                const SizedBox(width: 4),
                _buildToolBtn(Icons.center_focus_strong, 'Origen', _resetView),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Controles de Entrada de Funciones (2D o 3D)
        if (!_is3DMode)
          GlassContainer(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildFunctionInputRow('f₁(x)', _f1Ctrl, Colors.cyanAccent, _showF1, (v) => setState(() => _showF1 = v)),
                const SizedBox(height: 6),
                _buildFunctionInputRow('f₂(x)', _f2Ctrl, Colors.pinkAccent, _showF2, (v) => setState(() => _showF2 = v)),
                const SizedBox(height: 6),
                _buildFunctionInputRow('f₃(x)', _f3Ctrl, Colors.amberAccent, _showF3, (v) => setState(() => _showF3 = v)),
              ],
            ),
          )
        else
          GlassContainer(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('z(x, y) = ', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC))),
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: TextField(
                          controller: _f3DCtrl,
                          style: GoogleFonts.outfit(fontSize: 13, color: primaryText, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12), borderRadius: BorderRadius.circular(6)),
                            focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFC084FC)), borderRadius: BorderRadius.circular(6)),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text('Ejemplos 3D: ', style: GoogleFonts.outfit(fontSize: 11, color: secondaryText, fontWeight: FontWeight.bold)),
                      ..._presets3D.map((p) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InkWell(
                              onTap: () => setState(() => _f3DCtrl.text = p),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(p, style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFFC084FC))),
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        // Lienzo Interactivo del Plano (2D) o Espacio (3D)
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  if (_is3DMode) {
                    _rotY += details.delta.dx * 0.01;
                    _rotX += details.delta.dy * 0.01;
                  } else {
                    _centerX += details.delta.dx / _scale2D;
                    _centerY -= details.delta.dy / _scale2D;
                  }
                });
              },
              child: Container(
                color: isDark ? const Color(0xFF07050E) : const Color(0xFFF3F4F6),
                child: CustomPaint(
                  painter: _is3DMode
                      ? Cartesian3DPainter(
                          scale: _scale3D,
                          rotX: _rotX,
                          rotY: _rotY,
                          panX: _panX3D,
                          panY: _panY3D,
                          isDark: isDark,
                          angleMode: widget.state.angleMode,
                          expr: _f3DCtrl.text,
                          color: const Color(0xFFC084FC),
                        )
                      : CartesianPainter(
                          centerX: _centerX,
                          centerY: _centerY,
                          scale: _scale2D,
                          isDark: isDark,
                          angleMode: widget.state.angleMode,
                          functions: [
                            if (_showF1 && _f1Ctrl.text.isNotEmpty) FunctionItem(expr: _f1Ctrl.text, color: Colors.cyanAccent),
                            if (_showF2 && _f2Ctrl.text.isNotEmpty) FunctionItem(expr: _f2Ctrl.text, color: Colors.pinkAccent),
                            if (_showF3 && _f3Ctrl.text.isNotEmpty) FunctionItem(expr: _f3Ctrl.text, color: Colors.amberAccent),
                          ],
                          traceX: _showTrace ? _traceX : null,
                        ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Barra inferior de inspección y análisis
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              if (!_is3DMode) ...[
                Checkbox(
                  value: _showTrace,
                  onChanged: (v) => setState(() => _showTrace = v ?? false),
                  activeColor: const Color(0xFFC084FC),
                ),
                Text('Trazador x: ', style: GoogleFonts.outfit(fontSize: 12, color: secondaryText)),
                Expanded(
                  child: Slider(
                    value: _traceX,
                    min: -10.0,
                    max: 10.0,
                    divisions: 200,
                    activeColor: const Color(0xFF6366F1),
                    label: 'x = ${_traceX.toStringAsFixed(2)}',
                    onChanged: _showTrace ? (v) => setState(() => _traceX = v) : null,
                  ),
                ),
              ] else ...[
                const Icon(Icons.view_in_ar, color: Color(0xFFC084FC), size: 18),
                const SizedBox(width: 8),
                Text('Arrastra en pantalla para rotar espacio 3D (X, Y, Z)', style: GoogleFonts.outfit(fontSize: 12, color: secondaryText)),
                const Spacer(),
              ],
              ElevatedButton(
                onPressed: () => _analyzeFunction(_is3DMode ? _f3DCtrl.text : _f1Ctrl.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.2),
                  foregroundColor: const Color(0xFFC084FC),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                child: Text('Analizar Puntos', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        if (_analysisReport.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(_analysisReport, style: GoogleFonts.outfit(fontSize: 12, color: primaryText)),
          )
        ],
      ],
    );
  }

  Widget _buildFunctionInputRow(
    String label,
    TextEditingController controller,
    Color color,
    bool isVisible,
    ValueChanged<bool> onToggle,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);

    return Row(
      children: [
        Checkbox(
          value: isVisible,
          onChanged: (v) => onToggle(v ?? false),
          activeColor: color,
        ),
        Text(
          '$label = ',
          style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: color),
        ),
        Expanded(
          child: SizedBox(
            height: 34,
            child: TextField(
              controller: controller,
              style: GoogleFonts.outfit(fontSize: 13, color: primaryText, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12), borderRadius: BorderRadius.circular(6)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: color), borderRadius: BorderRadius.circular(6)),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToolBtn(IconData icon, String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: isDark ? Colors.white70 : Colors.black54),
            const SizedBox(width: 4),
            Text(label, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class FunctionItem {
  final String expr;
  final Color color;

  FunctionItem({required this.expr, required this.color});
}

class CartesianPainter extends CustomPainter {
  final double centerX;
  final double centerY;
  final double scale;
  final bool isDark;
  final String angleMode;
  final List<FunctionItem> functions;
  final double? traceX;

  CartesianPainter({
    required this.centerX,
    required this.centerY,
    required this.scale,
    required this.isDark,
    required this.angleMode,
    required this.functions,
    this.traceX,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final originX = size.width / 2 + centerX * scale;
    final originY = size.height / 2 - centerY * scale;

    _drawQuadrants(canvas, size, originX, originY);
    _drawGrid(canvas, size, originX, originY);
    _drawAxes(canvas, size, originX, originY);

    for (final func in functions) {
      _drawFunction(canvas, size, originX, originY, func);
    }

    if (traceX != null) {
      _drawTraceCursor(canvas, size, originX, originY, traceX!);
    }
  }

  void _drawQuadrants(Canvas canvas, Size size, double originX, double originY) {
    final textStyle = TextStyle(
      color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
      fontSize: 26,
      fontWeight: FontWeight.bold,
    );

    _drawText(canvas, 'Cuadrante I (+,+)', Offset(math.max(originX + 20, size.width * 0.7), math.min(originY - 40, size.height * 0.2)), textStyle);
    _drawText(canvas, 'Cuadrante II (-,+)', Offset(math.min(originX - 180, size.width * 0.1), math.min(originY - 40, size.height * 0.2)), textStyle);
    _drawText(canvas, 'Cuadrante III (-,-)', Offset(math.min(originX - 180, size.width * 0.1), math.max(originY + 20, size.height * 0.8)), textStyle);
    _drawText(canvas, 'Cuadrante IV (+,-)', Offset(math.max(originX + 20, size.width * 0.7), math.max(originY + 20, size.height * 0.8)), textStyle);
  }

  void _drawGrid(Canvas canvas, Size size, double originX, double originY) {
    final gridPaint = Paint()
      ..color = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 1.0;

    final step = scale;

    double x = originX % step;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      x += step;
    }

    double y = originY % step;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      y += step;
    }
  }

  void _drawAxes(Canvas canvas, Size size, double originX, double originY) {
    final axisPaint = Paint()
      ..color = isDark ? Colors.white70 : Colors.black87
      ..strokeWidth = 2.0;

    final tickPaint = Paint()
      ..color = isDark ? Colors.white38 : Colors.black38
      ..strokeWidth = 1.5;

    final labelStyle = TextStyle(
      color: isDark ? Colors.white60 : Colors.black54,
      fontSize: 10,
    );

    if (originY >= 0 && originY <= size.height) {
      canvas.drawLine(Offset(0, originY), Offset(size.width, originY), axisPaint);
    }
    if (originX >= 0 && originX <= size.width) {
      canvas.drawLine(Offset(originX, 0), Offset(originX, size.height), axisPaint);
    }

    final double stepUnit = 1.0;
    final double stepPx = scale * stepUnit;

    for (double wx = (-(originX) / stepPx).floor() * stepUnit; wx * stepPx + originX <= size.width; wx += stepUnit) {
      final px = originX + wx * stepPx;
      if (px >= 0 && px <= size.width) {
        canvas.drawLine(Offset(px, originY - 4), Offset(px, originY + 4), tickPaint);
        if (wx != 0 && (wx % 2 == 0)) {
          _drawText(canvas, MatrixOps.formatDouble(wx), Offset(px - 6, originY + 6), labelStyle);
        }
      }
    }

    for (double wy = (-(size.height - originY) / stepPx).floor() * stepUnit; originY - wy * stepPx <= size.height; wy += stepUnit) {
      final py = originY - wy * stepPx;
      if (py >= 0 && py <= size.height) {
        canvas.drawLine(Offset(originX - 4, py), Offset(originX + 4, py), tickPaint);
        if (wy != 0 && (wy % 2 == 0)) {
          _drawText(canvas, MatrixOps.formatDouble(wy), Offset(originX + 6, py - 6), labelStyle);
        }
      }
    }

    if (originX >= 0 && originX <= size.width && originY >= 0 && originY <= size.height) {
      _drawText(canvas, '(0,0)', Offset(originX + 4, originY + 4), labelStyle);
    }
  }

  void _drawFunction(Canvas canvas, Size size, double originX, double originY, FunctionItem funcItem) {
    final funcPaint = Paint()
      ..color = funcItem.color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    bool isFirst = true;

    for (double px = 0; px <= size.width; px += 2.0) {
      final worldX = (px - originX) / scale;
      try {
        final worldY = MathParser.evalWithX(funcItem.expr, worldX, angleMode);
        if (worldY.isNaN || worldY.isInfinite) {
          isFirst = true;
          continue;
        }

        final py = originY - worldY * scale;

        if (py < -size.height * 2 || py > size.height * 3) {
          isFirst = true;
          continue;
        }

        if (isFirst) {
          path.moveTo(px, py);
          isFirst = false;
        } else {
          path.lineTo(px, py);
        }
      } catch (_) {
        isFirst = true;
      }
    }

    canvas.drawPath(path, funcPaint);
  }

  void _drawTraceCursor(Canvas canvas, Size size, double originX, double originY, double xVal) {
    final px = originX + xVal * scale;
    if (px < 0 || px > size.width) return;

    final linePaint = Paint()
      ..color = Colors.white38
      ..strokeWidth = 1.0;

    const dashHeight = 5.0;
    const dashSpace = 4.0;
    double startY = 0;
    while (startY < size.height) {
      canvas.drawLine(Offset(px, startY), Offset(px, math.min(startY + dashHeight, size.height)), linePaint);
      startY += dashHeight + dashSpace;
    }

    for (final func in functions) {
      try {
        final yVal = MathParser.evalWithX(func.expr, xVal, angleMode);
        final py = originY - yVal * scale;

        if (py >= 0 && py <= size.height) {
          final dotPaint = Paint()..color = func.color;
          canvas.drawCircle(Offset(px, py), 5.0, dotPaint);

          final labelStyle = TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            backgroundColor: Colors.black87,
          );
          _drawText(canvas, ' (${xVal.toStringAsFixed(2)}, ${yVal.toStringAsFixed(2)}) ', Offset(px + 8, py - 12), labelStyle);
        }
      } catch (_) {}
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textSpan = TextSpan(text: text, style: style);
    final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CartesianPainter oldDelegate) {
    return oldDelegate.centerX != centerX ||
        oldDelegate.centerY != centerY ||
        oldDelegate.scale != scale ||
        oldDelegate.isDark != isDark ||
        oldDelegate.functions != functions ||
        oldDelegate.traceX != traceX;
  }
}

class Cartesian3DPainter extends CustomPainter {
  final double scale;
  final double rotX;
  final double rotY;
  final double panX;
  final double panY;
  final bool isDark;
  final String angleMode;
  final String expr;
  final Color color;

  Cartesian3DPainter({
    required this.scale,
    required this.rotX,
    required this.rotY,
    required this.panX,
    required this.panY,
    required this.isDark,
    required this.angleMode,
    required this.expr,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final originX = size.width / 2 + panX;
    final originY = size.height / 2 + panY;

    Offset project(double wx, double wy, double wz) {
      final x1 = wx * math.cos(rotY) + wz * math.sin(rotY);
      final z1 = -wx * math.sin(rotY) + wz * math.cos(rotY);

      final y2 = wy * math.cos(rotX) - z1 * math.sin(rotX);

      final sx = originX + x1 * scale;
      final sy = originY - y2 * scale;
      return Offset(sx, sy);
    }

    // Rejilla del Piso Z = 0
    final gridPaint = Paint()
      ..color = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06)
      ..strokeWidth = 1.0;

    for (double i = -6; i <= 6; i += 1.0) {
      canvas.drawLine(project(i, -6, 0), project(i, 6, 0), gridPaint);
      canvas.drawLine(project(-6, i, 0), project(6, i, 0), gridPaint);
    }

    // Ejes Cartesianos 3D (X: Rojo, Y: Verde, Z: Cyan)
    final axisXPaint = Paint()..color = Colors.redAccent..strokeWidth = 2.5;
    final axisYPaint = Paint()..color = Colors.greenAccent..strokeWidth = 2.5;
    final axisZPaint = Paint()..color = Colors.cyanAccent..strokeWidth = 2.5;

    final pOrigin = project(0, 0, 0);

    canvas.drawLine(project(-7, 0, 0), project(7, 0, 0), axisXPaint);
    canvas.drawLine(project(0, -7, 0), project(0, 7, 0), axisYPaint);
    canvas.drawLine(project(0, 0, -7), project(0, 0, 7), axisZPaint);

    _drawText(canvas, '+X', project(7.5, 0, 0), const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold));
    _drawText(canvas, '+Y', project(0, 7.5, 0), const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold));
    _drawText(canvas, '+Z', project(0, 0, 7.5), const TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold));
    _drawText(canvas, '(0,0,0)', pOrigin, TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 11, fontWeight: FontWeight.bold));

    // Malla de Superficie z = f(x, y)
    if (expr.trim().isEmpty) return;

    const double range = 5.0;
    const double step = 0.4;
    final int count = ((range * 2) / step).round();

    final gridPoints = List.generate(count + 1, (_) => List<Offset?>.filled(count + 1, null));
    final gridZValues = List.generate(count + 1, (_) => List<double>.filled(count + 1, 0.0));

    for (int i = 0; i <= count; i++) {
      final wx = -range + i * step;
      for (int j = 0; j <= count; j++) {
        final wy = -range + j * step;
        try {
          final wz = MathParser.evalWithXY(expr, wx, wy, angleMode);
          if (!wz.isNaN && !wz.isInfinite && wz.abs() < 20) {
            gridZValues[i][j] = wz;
            gridPoints[i][j] = project(wx, wy, wz);
          }
        } catch (_) {}
      }
    }

    for (int i = 0; i <= count; i++) {
      for (int j = 0; j <= count; j++) {
        final p = gridPoints[i][j];
        if (p == null) continue;
        final z = gridZValues[i][j];

        final normZ = ((z + 3) / 6).clamp(0.0, 1.0);
        final strokeColor = Color.lerp(Colors.cyanAccent, Colors.pinkAccent, normZ) ?? color;

        final meshPaint = Paint()
          ..color = strokeColor.withValues(alpha: 0.8)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke;

        if (i < count && gridPoints[i + 1][j] != null) {
          canvas.drawLine(p, gridPoints[i + 1][j]!, meshPaint);
        }
        if (j < count && gridPoints[i][j + 1] != null) {
          canvas.drawLine(p, gridPoints[i][j + 1]!, meshPaint);
        }
      }
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textSpan = TextSpan(text: text, style: style);
    final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant Cartesian3DPainter oldDelegate) {
    return oldDelegate.scale != scale ||
        oldDelegate.rotX != rotX ||
        oldDelegate.rotY != rotY ||
        oldDelegate.panX != panX ||
        oldDelegate.panY != panY ||
        oldDelegate.isDark != isDark ||
        oldDelegate.expr != expr;
  }
}
