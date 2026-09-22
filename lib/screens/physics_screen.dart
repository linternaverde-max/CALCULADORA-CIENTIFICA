import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_container.dart';
import '../utils/calculator_state.dart';
import '../utils/physics_ops.dart';
import '../utils/matrix_ops.dart';

class PhysicsScreen extends StatefulWidget {
  final CalculatorState state;

  const PhysicsScreen({super.key, required this.state});

  @override
  State<PhysicsScreen> createState() => _PhysicsScreenState();
}

class _PhysicsScreenState extends State<PhysicsScreen> {
  PhysicsCategory _selectedCategory = PhysicsCategory.mecanica;
  String _selectedFormulaId = 'mrua_v';
  late Map<String, TextEditingController> _paramControllers;
  PhysicsResult? _lastResult;

  Map<String, dynamic> get _selectedFormula {
    final formulas = PhysicsOps.getFormulas();
    return formulas.firstWhere(
      (f) => f['id'] == _selectedFormulaId,
      orElse: () => formulas.first,
    );
  }

  @override
  void initState() {
    super.initState();
    final formulas = PhysicsOps.getFormulas().where((f) => f['category'] == _selectedCategory).toList();
    _selectedFormulaId = formulas.first['id'] as String;
    _initControllers();
  }

  void _initControllers() {
    _paramControllers = {};
    final params = _selectedFormula['params'] as List<PhysicsParam>;
    for (final p in params) {
      _paramControllers[p.id] = TextEditingController(text: p.defaultValue == 0 ? '0' : _formatValue(p.defaultValue));
    }
  }

  String _formatValue(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toString();
  }

  @override
  void dispose() {
    for (final ctrl in _paramControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _onCategoryChanged(PhysicsCategory category) {
    setState(() {
      _selectedCategory = category;
      final formulas = PhysicsOps.getFormulas().where((f) => f['category'] == category).toList();
      _selectedFormulaId = formulas.first['id'] as String;
      _initControllers();
      _lastResult = null;
    });
  }

  void _onFormulaChanged(String formulaId) {
    setState(() {
      _selectedFormulaId = formulaId;
      _initControllers();
      _lastResult = null;
    });
  }

  void _calculate() {
    try {
      final Map<String, double> inputs = {};
      final formula = _selectedFormula;
      final params = formula['params'] as List<PhysicsParam>;
      for (final p in params) {
        inputs[p.id] = double.tryParse(_paramControllers[p.id]?.text ?? '0') ?? 0.0;
      }

      final calcFunc = formula['calculate'] as PhysicsResult Function(Map<String, double>);
      final result = calcFunc(inputs);

      setState(() {
        _lastResult = result;
      });

      widget.state.addGenericHistory(
        'physics',
        '${formula['title']} (${result.formulaUsed})',
        '${result.symbol} = ${MatrixOps.formatDouble(result.value)} ${result.unit}',
        numericResult: result.value,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de cálculo: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    final categoryFormulas = PhysicsOps.getFormulas().where((f) => f['category'] == _selectedCategory).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Ciencia Física (Capa 4)',
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: primaryText),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Selector de Rama de Física (Mecánica vs Electricidad/Magnetismo)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _onCategoryChanged(PhysicsCategory.mecanica),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedCategory == PhysicsCategory.mecanica
                            ? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08))
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Mecánica',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: _selectedCategory == PhysicsCategory.mecanica ? FontWeight.bold : FontWeight.w500,
                          color: _selectedCategory == PhysicsCategory.mecanica ? const Color(0xFFC084FC) : secondaryText,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _onCategoryChanged(PhysicsCategory.electricidadMagnetismo),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedCategory == PhysicsCategory.electricidadMagnetismo
                            ? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08))
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Electricidad & Magnetismo',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: _selectedCategory == PhysicsCategory.electricidadMagnetismo ? FontWeight.bold : FontWeight.w500,
                          color: _selectedCategory == PhysicsCategory.electricidadMagnetismo ? const Color(0xFFC084FC) : secondaryText,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
          // Selector de Fórmula Específica
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Selecciona la Fórmula / Cálculo:', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: secondaryText)),
                const SizedBox(height: 6),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedFormulaId,
                    isExpanded: true,
                    dropdownColor: isDark ? const Color(0xFF1E1B2E) : Colors.white,
                    style: GoogleFonts.outfit(fontSize: 14, color: primaryText, fontWeight: FontWeight.bold),
                    items: categoryFormulas.map((f) {
                      return DropdownMenuItem<String>(
                        value: f['id'] as String,
                        child: Text('${f['title']}  [ ${f['formula']} ]'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) _onFormulaChanged(val);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Ingreso de Parámetros Dinámicos
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Parámetros de Entrada:', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: primaryText)),
                const SizedBox(height: 12),
                ...(_selectedFormula['params'] as List<PhysicsParam>).map((p) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text(
                            '${p.name} (${p.symbol}):',
                            style: GoogleFonts.outfit(fontSize: 13, color: secondaryText, fontWeight: FontWeight.w500),
                          ),
                        ),
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: TextField(
                              controller: _paramControllers[p.id],
                              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                              style: GoogleFonts.outfit(fontSize: 13, color: primaryText, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12), borderRadius: BorderRadius.circular(8)),
                                focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF6366F1)), borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 50,
                          child: Text(
                            p.unit,
                            style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC)),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _calculate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Calcular Resultado Físico', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Mostrar Solución Paso a Paso
          if (_lastResult != null)
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resultado y Solución Paso a Paso', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: primaryText)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      '${_lastResult!.symbol} = ${MatrixOps.formatDouble(_lastResult!.value)} ${_lastResult!.unit}',
                      style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.greenAccent),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Fórmula utilizada: ${_lastResult!.formulaUsed}', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC))),
                  const SizedBox(height: 8),
                  ..._lastResult!.steps.map((step) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(step, style: GoogleFonts.outfit(fontSize: 13, color: secondaryText)),
                      )),
                ],
              ),
            ),
          const SizedBox(height: 16),
          // Desglose de Unidades de Medida
          _buildUnitBreakdown(context),
        ],
      ),
    );
  }

  Widget _buildUnitBreakdown(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    final units = PhysicsOps.getUnitsForFormula(_selectedFormula);

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book, color: Color(0xFFC084FC), size: 18),
              const SizedBox(width: 8),
              Text(
                'Desglose de Unidades de Medida',
                style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: primaryText),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Iniciales y significados de las unidades empleadas en esta fórmula:',
            style: GoogleFonts.outfit(fontSize: 12, color: secondaryText),
          ),
          const SizedBox(height: 12),
          ...units.map((u) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC084FC).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFC084FC).withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      u.symbol,
                      style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              u.name,
                              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: primaryText),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.cyan.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                u.category,
                                style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          u.description,
                          style: GoogleFonts.outfit(fontSize: 12, color: secondaryText),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Equivalencia SI: ${u.equivalence}',
                          style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF6366F1)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
