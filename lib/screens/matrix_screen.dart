import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_container.dart';
import '../utils/calculator_state.dart';
import '../utils/matrix_ops.dart';

class MatrixScreen extends StatefulWidget {
  final CalculatorState state;

  const MatrixScreen({super.key, required this.state});

  @override
  State<MatrixScreen> createState() => _MatrixScreenState();
}

class _MatrixScreenState extends State<MatrixScreen> with SingleTickerProviderStateMixin {
  late List<List<TextEditingController>> _controllersA;
  late List<List<TextEditingController>> _controllersB;
  late TextEditingController _controllerK;
  late TextEditingController _controllerP;

  // Vector Controllers
  late List<TextEditingController> _controllersU;
  late List<TextEditingController> _controllersV;

  int _selectedMode = 0; // 0: Matrices, 1: Vectores

  @override
  void initState() {
    super.initState();
    _controllersA = List.generate(
      4,
      (r) => List.generate(
        4,
        (c) => TextEditingController(text: _formatValue(widget.state.matrixA[r][c])),
      ),
    );
    _controllersB = List.generate(
      4,
      (r) => List.generate(
        4,
        (c) => TextEditingController(text: _formatValue(widget.state.matrixB[r][c])),
      ),
    );
    _controllerK = TextEditingController(text: _formatValue(widget.state.scalarK));
    _controllerP = TextEditingController(text: widget.state.matrixPowerP.toString());

    // Vector 3D Controllers
    _controllersU = List.generate(3, (i) => TextEditingController(text: _formatValue(widget.state.vectorU[i])));
    _controllersV = List.generate(3, (i) => TextEditingController(text: _formatValue(widget.state.vectorV[i])));

    widget.state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    for (var row in _controllersA) {
      for (var ctrl in row) {
        ctrl.dispose();
      }
    }
    for (var row in _controllersB) {
      for (var ctrl in row) {
        ctrl.dispose();
      }
    }
    _controllerK.dispose();
    _controllerP.dispose();
    for (var ctrl in _controllersU) {
      ctrl.dispose();
    }
    for (var ctrl in _controllersV) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted) return;
    setState(() {
      _syncControllers();
    });
  }

  String _formatValue(double v) {
    if (v == 0.0) return '';
    if (v % 1 == 0) return v.toInt().toString();
    return v.toString();
  }

  void _syncControllers() {
    for (int r = 0; r < 4; r++) {
      for (int c = 0; c < 4; c++) {
        final valA = widget.state.matrixA[r][c];
        if (double.tryParse(_controllersA[r][c].text) != valA) {
          _controllersA[r][c].text = _formatValue(valA);
        }
        final valB = widget.state.matrixB[r][c];
        if (double.tryParse(_controllersB[r][c].text) != valB) {
          _controllersB[r][c].text = _formatValue(valB);
        }
      }
    }
    final valK = widget.state.scalarK;
    if (double.tryParse(_controllerK.text) != valK) {
      _controllerK.text = valK % 1 == 0 ? valK.toInt().toString() : valK.toString();
    }
    _controllerP.text = widget.state.matrixPowerP.toString();

    // Sincronizar Vectores
    for (int i = 0; i < widget.state.vectorDimension; i++) {
      if (i < widget.state.vectorU.length && double.tryParse(_controllersU[i].text) != widget.state.vectorU[i]) {
        _controllersU[i].text = _formatValue(widget.state.vectorU[i]);
      }
      if (i < widget.state.vectorV.length && double.tryParse(_controllersV[i].text) != widget.state.vectorV[i]) {
        _controllersV[i].text = _formatValue(widget.state.vectorV[i]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildModeSelector(),
              const SizedBox(height: 16),
              if (_selectedMode == 0) ...[
                _buildMatricesLayout(context),
                const SizedBox(height: 20),
                _buildOperationsPanel(context),
                const SizedBox(height: 20),
                _buildMatrixResultPanel(),
              ] else ...[
                _buildVectorSection(context),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Matricial & Vectorial (Capa 2)',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: primaryText,
          ),
        ),
        if (_selectedMode == 0)
          Row(
            children: [
              _buildIconButton(
                icon: Icons.swap_horiz,
                label: 'A ↔ B',
                onTap: () => widget.state.swapMatrices(),
              ),
              const SizedBox(width: 8),
              _buildIconButton(
                icon: Icons.delete_outline,
                label: 'Limpiar',
                textColor: Colors.redAccent,
                onTap: () => widget.state.clearMatrices(),
              ),
            ],
          )
      ],
    );
  }

  Widget _buildModeSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    return Container(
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
              onTap: () => setState(() => _selectedMode = 0),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedMode == 0
                      ? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08))
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Matrices (1x1 a 4x4)',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: _selectedMode == 0 ? FontWeight.bold : FontWeight.w500,
                    color: _selectedMode == 0 ? const Color(0xFFC084FC) : secondaryText,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedMode = 1),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedMode == 1
                      ? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.08))
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Vectores (2D y 3D)',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: _selectedMode == 1 ? FontWeight.bold : FontWeight.w500,
                    color: _selectedMode == 1 ? const Color(0xFFC084FC) : secondaryText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String label,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.06)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: textColor ?? secondaryText),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: textColor ?? secondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatricesLayout(BuildContext context) {
    final bool isNarrow = MediaQuery.of(context).size.width < 650;

    if (isNarrow) {
      return Column(
        children: [
          _buildMatrixBox('A'),
          const SizedBox(height: 16),
          _buildMatrixBox('B'),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildMatrixBox('A')),
        const SizedBox(width: 16),
        Expanded(child: _buildMatrixBox('B')),
      ],
    );
  }

  Widget _buildMatrixBox(String name) {
    final bool isA = name == 'A';
    final int rows = isA ? widget.state.matrixARows : widget.state.matrixBRows;
    final int cols = isA ? widget.state.matrixACols : widget.state.matrixBCols;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white54 : Colors.black54;
    final tertiaryText = isDark ? Colors.white24 : Colors.black26;

    return GlassContainer(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Matriz $name',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primaryText.withValues(alpha: 0.9),
                ),
              ),
              Row(
                children: [
                  Text('F:', style: GoogleFonts.outfit(fontSize: 12, color: secondaryText)),
                  const SizedBox(width: 4),
                  _buildDimSelector(
                    value: rows,
                    onChanged: (val) {
                      if (val != null) {
                        if (isA) {
                          widget.state.updateMatrixADimensions(val, widget.state.matrixACols);
                        } else {
                          widget.state.updateMatrixBDimensions(val, widget.state.matrixBCols);
                        }
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  Text('C:', style: GoogleFonts.outfit(fontSize: 12, color: secondaryText)),
                  const SizedBox(width: 4),
                  _buildDimSelector(
                    value: cols,
                    onChanged: (val) {
                      if (val != null) {
                        if (isA) {
                          widget.state.updateMatrixADimensions(widget.state.matrixARows, val);
                        } else {
                          widget.state.updateMatrixBDimensions(widget.state.matrixBRows, val);
                        }
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '[',
                  style: GoogleFonts.outfit(
                    fontSize: rows == 1 ? 44 : (rows == 2 ? 80 : (rows == 3 ? 116 : 152)),
                    fontWeight: FontWeight.w200,
                    color: isDark ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.25),
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: cols * 52.0,
                  child: Column(
                    children: List.generate(rows, (r) {
                      return Row(
                        children: List.generate(cols, (c) {
                          final ctrl = isA ? _controllersA[r][c] : _controllersB[r][c];
                          return Expanded(
                            child: Container(
                              height: 36,
                              margin: const EdgeInsets.all(3),
                              child: TextField(
                                controller: ctrl,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: true,
                                ),
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                  fontSize: cols > 3 ? 12 : 14,
                                  color: primaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.03),
                                  contentPadding: EdgeInsets.zero,
                                  hintText: '0',
                                  hintStyle: GoogleFonts.outfit(color: tertiaryText, fontSize: cols > 3 ? 11 : 13),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08)),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                onChanged: (val) {
                                  final double parsed = double.tryParse(val) ?? 0.0;
                                  if (isA) {
                                    widget.state.setMatrixAValue(r, c, parsed);
                                  } else {
                                    widget.state.setMatrixBValue(r, c, parsed);
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  ']',
                  style: GoogleFonts.outfit(
                    fontSize: rows == 1 ? 44 : (rows == 2 ? 80 : (rows == 3 ? 116 : 152)),
                    fontWeight: FontWeight.w200,
                    color: isDark ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDimSelector({required int value, required ValueChanged<int?> onChanged}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          dropdownColor: isDark ? const Color(0xFF1E1B2E) : Colors.white,
          style: GoogleFonts.outfit(fontSize: 12, color: primaryText, fontWeight: FontWeight.bold),
          icon: Icon(Icons.arrow_drop_down, size: 16, color: secondaryText),
          isDense: true,
          items: const [
            DropdownMenuItem(value: 1, child: Text('1')),
            DropdownMenuItem(value: 2, child: Text('2')),
            DropdownMenuItem(value: 3, child: Text('3')),
            DropdownMenuItem(value: 4, child: Text('4')),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildOperationsPanel(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? Colors.white.withValues(alpha: 0.7) : Colors.black.withValues(alpha: 0.7);

    return GlassContainer(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Operaciones Matriciales',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildOpButton('A + B', () => widget.state.matrixAdd()),
              _buildOpButton('A − B', () => widget.state.matrixSubtract()),
              _buildOpButton('A × B', () => widget.state.matrixMultiply()),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildOpButton('det(A)', () => widget.state.matrixDeterminant('a'), isSecondary: true),
              _buildOpButton('A⁻¹', () => widget.state.matrixInverse('a'), isSecondary: true),
              _buildOpButton('Aᵀ', () => widget.state.matrixTranspose('a'), isSecondary: true),
              _buildOpButton('tr(A)', () => widget.state.matrixTrace('a'), isSecondary: true),
              _buildOpButton('rk(A)', () => widget.state.matrixRank('a'), isSecondary: true),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildOpButton('det(B)', () => widget.state.matrixDeterminant('b'), isSecondary: true),
              _buildOpButton('B⁻¹', () => widget.state.matrixInverse('b'), isSecondary: true),
              _buildOpButton('Bᵀ', () => widget.state.matrixTranspose('b'), isSecondary: true),
              _buildOpButton('tr(B)', () => widget.state.matrixTrace('b'), isSecondary: true),
              _buildOpButton('rk(B)', () => widget.state.matrixRank('b'), isSecondary: true),
            ],
          ),
          const SizedBox(height: 12),
          _buildScalarRow(),
        ],
      ),
    );
  }

  Widget _buildOpButton(String label, VoidCallback onTap, {bool isSecondary = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isSecondary 
        ? (isDark ? Colors.deepPurple.withValues(alpha: 0.2) : Colors.deepPurple.withValues(alpha: 0.08))
        : (isDark ? Colors.orange.withValues(alpha: 0.2) : Colors.orange.withValues(alpha: 0.08));
    final Color fgColor = isSecondary 
        ? (isDark ? const Color(0xFFC084FC) : Colors.deepPurple)
        : (isDark ? const Color(0xFFFB923C) : Colors.orange.shade800);
    final Color borderColor = isSecondary 
        ? (isDark ? Colors.deepPurple.withValues(alpha: 0.3) : Colors.deepPurple.withValues(alpha: 0.15))
        : (isDark ? Colors.orange.withValues(alpha: 0.3) : Colors.orange.withValues(alpha: 0.15));

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 10),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: borderColor),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScalarRow() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Text('k:', style: GoogleFonts.outfit(fontSize: 13, color: secondaryText)),
          const SizedBox(width: 4),
          SizedBox(
            width: 50,
            height: 30,
            child: TextField(
              controller: _controllerK,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 12, color: primaryText, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                contentPadding: EdgeInsets.zero,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1)),
                  borderRadius: BorderRadius.circular(6),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF6366F1)),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              onChanged: (val) {
                final double? parsed = double.tryParse(val);
                if (parsed != null) widget.state.updateScalarK(parsed);
              },
            ),
          ),
          const SizedBox(width: 4),
          _buildScalarOpButton('k·A', () => widget.state.matrixScalarMultiply('a')),
          const SizedBox(width: 4),
          _buildScalarOpButton('k·B', () => widget.state.matrixScalarMultiply('b')),
          const Spacer(),
          Text('Pot n:', style: GoogleFonts.outfit(fontSize: 13, color: secondaryText)),
          const SizedBox(width: 4),
          SizedBox(
            width: 40,
            height: 30,
            child: TextField(
              controller: _controllerP,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 12, color: primaryText, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                contentPadding: EdgeInsets.zero,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1)),
                  borderRadius: BorderRadius.circular(6),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF6366F1)),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              onChanged: (val) {
                final int? parsed = int.tryParse(val);
                if (parsed != null && parsed >= 0) widget.state.updateMatrixPowerP(parsed);
              },
            ),
          ),
          const SizedBox(width: 4),
          _buildScalarOpButton('Aⁿ', () => widget.state.matrixPower('a')),
        ],
      ),
    );
  }

  Widget _buildScalarOpButton(String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        foregroundColor: isDark ? Colors.white : const Color(0xFF0F0C1B),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1)),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMatrixResultPanel() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? Colors.white.withValues(alpha: 0.8) : Colors.black.withValues(alpha: 0.8);
    final hasResult = widget.state.matrixResult != null || widget.state.scalarResult != null || widget.state.matrixError != null;

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Resultado Matricial',
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 16),
          _buildResultContent(),
          if (hasResult && widget.state.matrixError == null) ...[
            const SizedBox(height: 16),
            Divider(color: isDark ? Colors.white10 : Colors.black12),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (widget.state.matrixResult != null) ...[
                  _buildResultActionButton(
                    label: 'Copiar a A',
                    onTap: () => widget.state.copyResultToA(),
                  ),
                  const SizedBox(width: 8),
                  _buildResultActionButton(
                    label: 'Copiar a B',
                    onTap: () => widget.state.copyResultToB(),
                  ),
                  const SizedBox(width: 8),
                ],
                _buildResultActionButton(
                  label: 'Enviar a Calcu',
                  isAccent: true,
                  onTap: () => widget.state.sendResultToCalculator(),
                ),
              ],
            )
          ]
        ],
      ),
    );
  }

  Widget _buildResultContent() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final tertiaryText = isDark ? Colors.white38 : Colors.black38;

    if (widget.state.matrixError != null) {
      return Center(
        child: Text(
          widget.state.matrixError!,
          style: GoogleFonts.outfit(
            fontSize: 13,
            color: Colors.redAccent,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (widget.state.scalarResult != null) {
      return Center(
        child: Text(
          MatrixOps.formatDouble(widget.state.scalarResult!),
          style: GoogleFonts.outfit(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFC084FC),
          ),
        ),
      );
    }

    if (widget.state.matrixResult != null) {
      final res = widget.state.matrixResult!;
      final rCount = res.length;
      final cCount = res[0].length;

      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '[',
              style: GoogleFonts.outfit(
                fontSize: rCount == 1 ? 44 : (rCount == 2 ? 80 : (rCount == 3 ? 116 : 152)),
                fontWeight: FontWeight.w200,
                color: isDark ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.25),
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: cCount * 62.0,
              child: Column(
                children: List.generate(rCount, (r) {
                  return Row(
                    children: List.generate(cCount, (c) {
                      return Expanded(
                        child: Container(
                          height: 36,
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.06)),
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2.0),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  MatrixOps.formatDouble(res[r][c]),
                                  style: GoogleFonts.outfit(
                                    fontSize: cCount > 3 ? 11 : 13,
                                    color: primaryText.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                }),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              ']',
              style: GoogleFonts.outfit(
                fontSize: rCount == 1 ? 44 : (rCount == 2 ? 80 : (rCount == 3 ? 116 : 152)),
                fontWeight: FontWeight.w200,
                color: isDark ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.25),
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Text(
        'Selecciona una operación para calcular el resultado.',
        style: GoogleFonts.outfit(
          fontSize: 13,
          color: tertiaryText,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildResultActionButton({
    required String label,
    bool isAccent = false,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isAccent 
        ? const Color(0xFF6366F1) 
        : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05));
    final Color fgColor = isAccent ? Colors.white : (isDark ? Colors.white : const Color(0xFF0F0C1B));

    return Expanded(
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildVectorSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vectores (u y v)',
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: primaryText),
                  ),
                  Row(
                    children: [
                      Text('Dimensión: ', style: GoogleFonts.outfit(fontSize: 12, color: isDark ? Colors.white70 : Colors.black54)),
                      DropdownButton<int>(
                        value: widget.state.vectorDimension,
                        dropdownColor: isDark ? const Color(0xFF1E1B2E) : Colors.white,
                        style: GoogleFonts.outfit(fontSize: 12, color: primaryText, fontWeight: FontWeight.bold),
                        items: const [
                          DropdownMenuItem(value: 2, child: Text('2D (x, y)')),
                          DropdownMenuItem(value: 3, child: Text('3D (x, y, z)')),
                        ],
                        onChanged: (val) {
                          if (val != null) widget.state.setVectorDimension(val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildVectorInputBox('u', _controllersU, widget.state.vectorU, (idx, val) => widget.state.setVectorUValue(idx, val)),
              const SizedBox(height: 12),
              _buildVectorInputBox('v', _controllersV, widget.state.vectorV, (idx, val) => widget.state.setVectorVValue(idx, val)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassContainer(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Operaciones Vectoriales',
                style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black54),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildOpButton('u + v', () => widget.state.calculateVectorAdd()),
                  _buildOpButton('u − v', () => widget.state.calculateVectorSubtract()),
                  _buildOpButton('u · v', () => widget.state.calculateVectorDotProduct()),
                  if (widget.state.vectorDimension == 3)
                    _buildOpButton('u × v', () => widget.state.calculateVectorCrossProduct()),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  _buildOpButton('||u||', () => widget.state.calculateVectorMagnitude('u'), isSecondary: true),
                  _buildOpButton('||v||', () => widget.state.calculateVectorMagnitude('v'), isSecondary: true),
                  _buildOpButton('∠(u, v)', () => widget.state.calculateVectorAngle(), isSecondary: true),
                  _buildOpButton('û_u', () => widget.state.calculateVectorUnit('u'), isSecondary: true),
                  _buildOpButton('v̂_v', () => widget.state.calculateVectorUnit('v'), isSecondary: true),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildVectorResultPanel(),
      ],
    );
  }

  Widget _buildVectorInputBox(
    String name,
    List<TextEditingController> controllers,
    List<double> values,
    void Function(int idx, double val) onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final labels = ['x', 'y', 'z'];

    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(
            '$name:',
            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: List.generate(widget.state.vectorDimension, (i) {
              return Expanded(
                child: Container(
                  height: 36,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: TextField(
                    controller: controllers[i],
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontSize: 13, color: primaryText, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
                      contentPadding: EdgeInsets.zero,
                      hintText: labels[i],
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Color(0xFF6366F1)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onChanged: (val) {
                      final double parsed = double.tryParse(val) ?? 0.0;
                      onChanged(i, parsed);
                    },
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildVectorResultPanel() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Resultado Vectorial',
            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black87),
          ),
          const SizedBox(height: 12),
          if (widget.state.vectorError != null)
            Text(widget.state.vectorError!, style: GoogleFonts.outfit(fontSize: 13, color: Colors.redAccent), textAlign: TextAlign.center)
          else if (widget.state.scalarResult != null)
            Text(
              MatrixOps.formatDouble(widget.state.scalarResult!),
              style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC)),
              textAlign: TextAlign.center,
            )
          else if (widget.state.vectorResult != null)
            Text(
              MatrixOps.formatVector(widget.state.vectorResult!),
              style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF6366F1)),
              textAlign: TextAlign.center,
            )
          else
            Text(
              'Selecciona una operación de vectores.',
              style: GoogleFonts.outfit(fontSize: 13, color: isDark ? Colors.white38 : Colors.black38),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
