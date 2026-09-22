import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_container.dart';

class ManualScreen extends StatefulWidget {
  final int? initialLayerIndex;

  const ManualScreen({super.key, this.initialLayerIndex});

  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  int _expandedIndex = 0;
  int _selectedFilterCategory = -1; // -1: Todas, 0: C1, 1: C2, 2: C3, 3: C4, 4: C5

  @override
  void initState() {
    super.initState();
    if (widget.initialLayerIndex != null && widget.initialLayerIndex! >= 0 && widget.initialLayerIndex! < 5) {
      _selectedFilterCategory = widget.initialLayerIndex!;
      _expandedIndex = widget.initialLayerIndex!;
    }
  }

  final List<Map<String, dynamic>> _sections = [
    {
      'title': 'Capa 1: Calculadora Científica Completa',
      'icon': Icons.science_outlined,
      'color': Colors.purpleAccent,
      'content': [
        {'type': 'info', 'text': 'Modo de Ángulo: Cambia entre Grados (DEG) y Radianes (RAD) desde la barra de utilidades de la pantalla.'},
        {'type': 'subtitle', 'text': 'Funciones Trigonométricas e Hiperbólicas:'},
        {'type': 'example', 'expr': 'sin(x), cos(x), tan(x)', 'res': 'Trig. Directas', 'desc': 'Ej: sin(30) en DEG = 0.5'},
        {'type': 'example', 'expr': 'arcsin(x), arccos(x), arctan(x)', 'res': 'Trig. Inversas', 'desc': 'Ej: arcsin(0.5) = 30°'},
        {'type': 'example', 'expr': 'sinh(x), cosh(x), tanh(x)', 'res': 'Hiperbólicas', 'desc': 'Funciones sinh(x) = (e^x - e^-x)/2'},
        {'type': 'subtitle', 'text': 'Logaritmos, Raíces y Factorial:'},
        {'type': 'example', 'expr': 'ln(x), log(x), log2(x)', 'res': 'Logaritmos', 'desc': 'Natural (base e), común (base 10) y base 2.'},
        {'type': 'example', 'expr': 'sqrt(x), cbrt(x), x^y', 'res': 'Exponenciales', 'desc': 'Raíz cuadrada, cúbica y potencias.'},
        {'type': 'example', 'expr': '5!', 'res': '120.0', 'desc': 'Factorial entero (5 × 4 × 3 × 2 × 1)'},
        {'type': 'warning', 'text': 'Operador de Módulo (%):\nCalcula el residuo de una división entera (Ej: 10 % 3 = 1.0). Para porcentajes usa multiplicación.'},
      ]
    },
    {
      'title': 'Capa 2: Calculadora Matricial y Vectorial',
      'icon': Icons.grid_on,
      'color': Colors.orangeAccent,
      'content': [
        {'type': 'subtitle', 'text': 'Matrices de 1x1 hasta 4x4:'},
        {'type': 'text', 'text': 'Configura libremente las filas (F) y columnas (C) de Matriz A y Matriz B de 1x1 a 4x4.'},
        {'type': 'example', 'expr': 'A + B / A - B', 'res': 'Suma / Resta', 'desc': 'Requiere dimensiones idénticas.'},
        {'type': 'example', 'expr': 'A × B', 'res': 'Multiplicación', 'desc': 'Columnas de A deben ser iguales a filas de B.'},
        {'type': 'example', 'expr': 'det(A), Inv(A), Aᵀ', 'res': 'Operaciones', 'desc': 'Determinante (hasta 4x4), Inversa y Transpuesta.'},
        {'type': 'example', 'expr': 'tr(A), rk(A), Aⁿ', 'res': 'Avanzadas', 'desc': 'Traza diagonal, Rango de matriz y Potencia de matriz A^n.'},
        {'type': 'subtitle', 'text': 'Operaciones Vectoriales (2D y 3D):'},
        {'type': 'example', 'expr': 'u · v', 'res': 'Producto Escalar', 'desc': 'Devuelve un número escalar (u₁v₁ + u₂v₂ + u₃v₃).'},
        {'type': 'example', 'expr': 'u × v', 'res': 'Producto Vectorial', 'desc': 'Vector ortogonal (definido en 3D).'},
        {'type': 'example', 'expr': '||u||, ∠(u, v), û', 'res': 'Magnitud y Ángulo', 'desc': 'Norma euclidiana, ángulo entre vectores y vector unitario.'},
      ]
    },
    {
      'title': 'Capa 3: Calculadora Financiera y de Negocios',
      'icon': Icons.attach_money,
      'color': Colors.greenAccent,
      'content': [
        {'type': 'subtitle', 'text': 'Módulos Financieros Integrados:'},
        {'type': 'example', 'expr': 'TVM (Valor del Dinero)', 'res': 'Solucionador', 'desc': 'Resuelve la incógnita deseada (PV, FV, PMT, N o i%).'},
        {'type': 'example', 'expr': 'Interés Simple y Compuesto', 'res': 'Capitalización', 'desc': 'Cálculo de rendimientos con frecuencias anual, mensual o diaria.'},
        {'type': 'example', 'expr': 'ROI, Margen y Markup', 'res': 'Rentabilidad', 'desc': 'Cálculo de retorno de inversión %, margen bruto y sobreprecio %.'},
        {'type': 'example', 'expr': 'Punto de Equilibrio', 'res': 'Break-Even', 'desc': 'Calcula las unidades mínimas y ventas requeridas para cubrir costos fijos.'},
        {'type': 'example', 'expr': 'Tabla de Amortización', 'res': 'Préstamos', 'desc': 'Genera la tabla mensual detallada de cuotas, capital, interés y saldo.'},
        {'type': 'example', 'expr': 'VAN (NPV) y TIR (IRR)', 'res': 'Inversión', 'desc': 'Evalúa proyectos de inversión con flujos de caja y tasa de descuento.'},
      ]
    },
    {
      'title': 'Capa 4: Ciencia Física (Mecánica y Electricidad)',
      'icon': Icons.science,
      'color': Colors.blueAccent,
      'content': [
        {'type': 'subtitle', 'text': 'Mecánica Clásica:'},
        {'type': 'example', 'expr': 'MRUA (v, d)', 'res': 'Cinemática', 'desc': 'Velocidad final v = v₀ + at, distancia d = v₀t + ½at².'},
        {'type': 'example', 'expr': 'F = m · a', 'res': 'Leyes de Newton', 'desc': 'Fuerza, masa, fricción fk = μN, peso W = mg.'},
        {'type': 'example', 'expr': 'W, K, U, P', 'res': 'Trabajo & Energía', 'desc': 'Trabajo W = Fd cos(θ), Energía cinética ½mv², Potencial mgh.'},
        {'type': 'subtitle', 'text': 'Electricidad y Magnetismo:'},
        {'type': 'example', 'expr': 'V = I · R, P = V · I', 'res': 'Ley de Ohm', 'desc': 'Voltaje, corriente, resistencia y potencia disipada.'},
        {'type': 'example', 'expr': 'Fuerza Electrostática', 'res': 'Ley de Coulomb', 'desc': 'Fuerza entre cargas puntuales F = kₑ |q₁q₂| / r².'},
        {'type': 'example', 'expr': 'Fuerza Magnética', 'res': 'Campo Magnético', 'desc': 'Fuerza sobre carga en movimiento F = |q|vB sin(θ).'},
        {'type': 'subtitle', 'text': 'Nota y Glosario de Iniciales de Unidades de Medida (SI):'},
        {'type': 'info', 'text': 'Significados de las abreviaturas empleadas en las entradas, procesos y resultados:'},
        {'type': 'example', 'expr': 'm / s', 'res': 'Metro / Segundo', 'desc': 'Distancia (m) y Tiempo (s) - Magnitudes fundamentales SI.'},
        {'type': 'example', 'expr': 'kg / m/s / m/s²', 'res': 'Masa / Vel. / Aceleración', 'desc': 'Kilogramo (kg), Metros por segundo (m/s) y Aceleración (m/s²).'},
        {'type': 'example', 'expr': 'N / J / W', 'res': 'Newton / Joule / Watt', 'desc': 'Fuerza (1 N = 1 kg·m/s²), Trabajo/Energía (1 J = 1 N·m), Potencia (1 W = 1 J/s).'},
        {'type': 'example', 'expr': 'V / A / Ω', 'res': 'Voltio / Amperio / Ohmio', 'desc': 'Voltaje (1 V = 1 W/A), Corriente (1 A = 1 C/s), Resistencia (1 Ω = 1 V/A).'},
        {'type': 'example', 'expr': 'C / N/C / T / F', 'res': 'Coulomb / Campo / Tesla / Faradio', 'desc': 'Carga (C), Campo Eléctrico (N/C = V/m), Campo Magnético (T) y Capacitancia (F = C/V).'},
        {'type': 'example', 'expr': 'kg·m/s / deg (°)', 'res': 'Momento / Grados', 'desc': 'Cantidad de movimiento (kg·m/s) y Ángulo sexagesimal (180° = π rad).'},
      ]
    },
    {
      'title': 'Capa 5: Graficadora en 4 Cuadrantes & 3D (x, y, z)',
      'icon': Icons.show_chart,
      'color': Colors.pinkAccent,
      'content': [
        {'type': 'subtitle', 'text': 'Plano Cartesiano 2D y Espacio 3D (x, y, z):'},
        {'type': 'text', 'text': 'Visualiza funciones bidimensionales y tridimensionales z = f(x, y).'},
        {'type': 'example', 'expr': 'f₁(x), f₂(x), f₃(x)', 'res': 'Multi-Función 2D', 'desc': 'Trazado simultáneo de hasta 3 funciones con código de color.'},
        {'type': 'example', 'expr': 'z = f(x, y)', 'res': 'Superficies 3D', 'desc': 'Graficación de cualquier función 3D con rotación interactiva en pantalla.'},
        {'type': 'example', 'expr': 'Analizador de Raíces 3D', 'res': 'Raíces Reales y Complejas', 'desc': 'Detecta raíces reales en el plano z = 0 e identifica la existencia de soluciones complejas/imaginarias en ℂ.'},
        {'type': 'example', 'expr': 'Pan, Zoom & Trazador', 'res': 'Inspección', 'desc': 'Arrastra la pantalla para rotar en 3D o moverte en 2D e inspeccionar coordenadas.'},
      ]
    }
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    final filterLabels = [
      'Todas',
      'C1: Científica',
      'C2: Matricial',
      'C3: Financiera',
      'C4: Física',
      'C5: Graficadora 3D',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Manual de Uso por Capa',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Barra de Filtros Rápidos por Capa
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(filterLabels.length, (idx) {
              final catIndex = idx - 1;
              final isSelected = _selectedFilterCategory == catIndex;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedFilterCategory = catIndex;
                      _expandedIndex = catIndex >= 0 ? catIndex : 0;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFC084FC)
                          : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.04)),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFC084FC)
                            : (isDark ? Colors.white12 : Colors.black12),
                      ),
                    ),
                    child: Text(
                      filterLabels[idx],
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : secondaryText,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: _sections.length,
            itemBuilder: (context, index) {
              if (_selectedFilterCategory != -1 && _selectedFilterCategory != index) {
                return const SizedBox.shrink();
              }
              final section = _sections[index];
              final isExpanded = _expandedIndex == index;
              final iconColor = section['color'] as Color;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: GlassContainer(
                  padding: EdgeInsets.zero,
                  borderRadius: 16,
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            _expandedIndex = isExpanded ? -1 : index;
                          });
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: iconColor.withValues(alpha: isDark ? 0.15 : 0.08),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: iconColor.withValues(alpha: isDark ? 0.3 : 0.15)),
                                ),
                                child: Icon(
                                  section['icon'] as IconData,
                                  color: iconColor,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  section['title'] as String,
                                  style: GoogleFonts.outfit(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: primaryText,
                                  ),
                                ),
                              ),
                              Icon(
                                isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                color: isDark ? Colors.white30 : Colors.black38,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _buildSectionContent(section['content'] as List<Map<String, String>>, context),
                          ),
                        ),
                        crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 250),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSectionContent(List<Map<String, String>> content, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white70 : Colors.black87;

    return content.map((item) {
      final type = item['type']!;
      final text = item['text'] ?? '';

      switch (type) {
        case 'text':
          return Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: Text(
              text,
              style: GoogleFonts.outfit(fontSize: 13, color: secondaryText, height: 1.35),
            ),
          );
        case 'subtitle':
          return Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              text,
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: primaryText),
            ),
          );
        case 'warning':
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.outfit(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.w500, height: 1.3),
                  ),
                ),
              ],
            ),
          );
        case 'info':
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Colors.blueAccent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.outfit(fontSize: 12, color: isDark ? Colors.blue.shade200 : Colors.blue.shade800, fontWeight: FontWeight.w500, height: 1.3),
                  ),
                ),
              ],
            ),
          );
        case 'example':
          final expr = item['expr']!;
          final res = item['res']!;
          final desc = item['desc']!;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        expr,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFC084FC),
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_right_alt, size: 14, color: Colors.grey),
                    Text(
                      ' $res',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                  ],
                ),
                if (desc.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 2, bottom: 4),
                    child: Text(
                      desc,
                      style: GoogleFonts.outfit(fontSize: 11, color: isDark ? Colors.white38 : Colors.black54),
                    ),
                  ),
              ],
            ),
          );
        default:
          return const SizedBox.shrink();
      }
    }).toList();
  }
}
