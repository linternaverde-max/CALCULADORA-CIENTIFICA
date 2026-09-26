import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_container.dart';
import '../widgets/calc_button.dart';
import '../utils/calculator_state.dart';

class ScientificScreen extends StatefulWidget {
  final CalculatorState state;

  const ScientificScreen({super.key, required this.state});

  @override
  State<ScientificScreen> createState() => _ScientificScreenState();
}

class _ScientificScreenState extends State<ScientificScreen> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final key = event.logicalKey;
      final char = event.character;

      // Evaluar la tecla Enter o signo igual (=)
      if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter || char == '=') {
        widget.state.evaluateScientific();
      }
      // Borrar dígito anterior (Backspace)
      else if (key == LogicalKeyboardKey.backspace) {
        widget.state.handleBackspace();
      }
      // Borrar todo (AC) mediante Delete o Escape
      else if (key == LogicalKeyboardKey.delete || key == LogicalKeyboardKey.escape) {
        widget.state.handleClearAll();
      }
      // Capturar números, operadores y símbolos matemáticos válidos
      else if (char != null && RegExp(r'^[\d\+\-\*\/\^\(\)\%\.]$').hasMatch(char)) {
        if (char == '.') {
          widget.state.handleDecimalPoint();
        } else {
          widget.state.handleValInput(char);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return Focus(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: (FocusNode node, KeyEvent event) {
            _handleKeyEvent(event);
            return KeyEventResult.handled;
          },
          child: GestureDetector(
            onTap: () {
              if (!_focusNode.hasFocus) {
                _focusNode.requestFocus();
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Column(
              children: [
                // Pantalla (Visor de expresión y resultado)
                _buildScreen(context),
                const SizedBox(height: 12),
                // Fila de controles rápidos (DEG/RAD y Memoria)
                _buildUtilityRow(context),
                const SizedBox(height: 12),
                // Teclado
                Expanded(
                  child: _buildKeypad(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScreen(BuildContext context) {
    final state = widget.state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.5);

    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Expresión superior
          Container(
            height: 32,
            alignment: Alignment.centerRight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                state.expressionText,
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  color: secondaryText,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Visor de entrada inferior
          Container(
            height: 52,
            alignment: Alignment.centerRight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    state.inputText,
                    style: GoogleFonts.outfit(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                  if (!state.shouldResetScreen)
                    _BlinkingCursor(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilityRow(BuildContext context) {
    final state = widget.state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? Colors.white.withValues(alpha: 0.6) : Colors.black.withValues(alpha: 0.6);

    return Row(
      children: [
        // Botón DEG / RAD
        InkWell(
          onTap: () => state.toggleAngleMode(),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08)),
            ),
            child: Text(
              state.angleMode,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFC084FC), // light purple
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Indicador de memoria activa
        if (state.memoryValue != 0.0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'M',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
          ),
        const Spacer(),
        // Controles de memoria MC, MR, M+, M-, MS
        _buildMemoryButton('MC', () => state.memoryClear(), 'Memory Clear', secondaryText),
        _buildMemoryButton('MR', () => state.memoryRecall(), 'Memory Recall', secondaryText),
        _buildMemoryButton('M+', () => state.memoryAdd(), 'Memory Add', secondaryText),
        _buildMemoryButton('M-', () => state.memorySubtract(), 'Memory Subtract', secondaryText),
        _buildMemoryButton('MS', () => state.memoryStore(), 'Memory Store', secondaryText),
      ],
    );
  }

  Widget _buildMemoryButton(String label, VoidCallback onTap, String tooltip, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildKeypad(BuildContext context) {
    final state = widget.state;
    return Column(
      children: [
        // Fila 1: sin, cos, tan, (, )
        Expanded(
          child: Row(
            children: [
              CalcButton(text: 'sin', type: ButtonType.scientific, onTap: () => state.handleActionInput('sin')),
              CalcButton(text: 'cos', type: ButtonType.scientific, onTap: () => state.handleActionInput('cos')),
              CalcButton(text: 'tan', type: ButtonType.scientific, onTap: () => state.handleActionInput('tan')),
              CalcButton(text: '(', type: ButtonType.scientific, onTap: () => state.handleValInput('(')),
              CalcButton(text: ')', type: ButtonType.scientific, onTap: () => state.handleValInput(')')),
            ],
          ),
        ),
        // Fila 2: sin⁻¹, cos⁻¹, tan⁻¹, xʸ, √
        Expanded(
          child: Row(
            children: [
              CalcButton(text: 'sin⁻¹', type: ButtonType.scientific, onTap: () => state.handleActionInput('asin')),
              CalcButton(text: 'cos⁻¹', type: ButtonType.scientific, onTap: () => state.handleActionInput('acos')),
              CalcButton(text: 'tan⁻¹', type: ButtonType.scientific, onTap: () => state.handleActionInput('atan')),
              CalcButton(text: 'xʸ', type: ButtonType.scientific, onTap: () => state.handleValInput('^')),
              CalcButton(text: '√', type: ButtonType.scientific, onTap: () => state.handleActionInput('sqrt')),
            ],
          ),
        ),
        // Fila 3: ln, log, e, π, x!
        Expanded(
          child: Row(
            children: [
              CalcButton(text: 'ln', type: ButtonType.scientific, onTap: () => state.handleActionInput('ln')),
              CalcButton(text: 'log', type: ButtonType.scientific, onTap: () => state.handleActionInput('log')),
              CalcButton(text: 'e', type: ButtonType.scientific, onTap: () => state.handleValInput('e')),
              CalcButton(text: 'π', type: ButtonType.scientific, onTap: () => state.handleValInput('pi')),
              CalcButton(text: 'x!', type: ButtonType.scientific, onTap: () => state.handleActionInput('fact')),
            ],
          ),
        ),
        // Fila 4: AC, Backspace, %, ÷, ×
        Expanded(
          child: Row(
            children: [
              CalcButton(text: 'AC', type: ButtonType.action, onTap: () => state.handleClearAll()),
              CalcButton(
                type: ButtonType.action,
                onTap: () => state.handleBackspace(),
                child: const Icon(Icons.backspace_outlined, color: Colors.white70, size: 20),
              ),
              CalcButton(text: '%', type: ButtonType.action, onTap: () => state.handleValInput('%')),
              CalcButton(text: '÷', type: ButtonType.operator, onTap: () => state.handleValInput('/')),
              CalcButton(text: '×', type: ButtonType.operator, onTap: () => state.handleValInput('*')),
            ],
          ),
        ),
        // Fila 5: 7, 8, 9, −, x²
        Expanded(
          child: Row(
            children: [
              CalcButton(text: '7', onTap: () => state.handleValInput('7')),
              CalcButton(text: '8', onTap: () => state.handleValInput('8')),
              CalcButton(text: '9', onTap: () => state.handleValInput('9')),
              CalcButton(text: '−', type: ButtonType.operator, onTap: () => state.handleValInput('-')),
              CalcButton(text: 'x²', type: ButtonType.scientific, onTap: () => state.handleActionInput('sqr')),
            ],
          ),
        ),
        // Fila 6: 4, 5, 6, +, x³
        Expanded(
          child: Row(
            children: [
              CalcButton(text: '4', onTap: () => state.handleValInput('4')),
              CalcButton(text: '5', onTap: () => state.handleValInput('5')),
              CalcButton(text: '6', onTap: () => state.handleValInput('6')),
              CalcButton(text: '+', type: ButtonType.operator, onTap: () => state.handleValInput('+')),
              CalcButton(text: 'x³', type: ButtonType.scientific, onTap: () => state.handleActionInput('cube')),
            ],
          ),
        ),
        // Fila 7: 1, 2, 3, recip (1/x), =
        Expanded(
          child: Row(
            children: [
              CalcButton(text: '1', onTap: () => state.handleValInput('1')),
              CalcButton(text: '2', onTap: () => state.handleValInput('2')),
              CalcButton(text: '3', onTap: () => state.handleValInput('3')),
              CalcButton(text: '1/x', type: ButtonType.scientific, onTap: () => state.handleActionInput('recip')),
              CalcButton(text: '=', type: ButtonType.equals, onTap: () => state.evaluateScientific()),
            ],
          ),
        ),
        // Fila 8: ±, 0, ., mod
        Expanded(
          child: Row(
            children: [
              CalcButton(text: '±', onTap: () => state.handleToggleSign()),
              CalcButton(text: '0', flex: 2, onTap: () => state.handleValInput('0')),
              CalcButton(text: '.', onTap: () => state.handleDecimalPoint()),
              CalcButton(text: 'mod', type: ButtonType.scientific, onTap: () => state.handleValInput('mod')),
            ],
          ),
        ),
      ],
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  @override
  __BlinkingCursorState createState() => __BlinkingCursorState();
}

class __BlinkingCursorState extends State<_BlinkingCursor> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value > 0.5 ? 1.0 : 0.0,
          child: Container(
            width: 3,
            height: 38,
            color: const Color(0xFF6366F1), // Indigo cursor
          ),
        );
      },
    );
  }
}
