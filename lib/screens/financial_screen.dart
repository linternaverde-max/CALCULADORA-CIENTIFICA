import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/glass_container.dart';
import '../utils/calculator_state.dart';
import '../utils/financial_ops.dart';
import '../utils/matrix_ops.dart';

class FinancialScreen extends StatefulWidget {
  final CalculatorState state;

  const FinancialScreen({super.key, required this.state});

  @override
  State<FinancialScreen> createState() => _FinancialScreenState();
}

class _FinancialScreenState extends State<FinancialScreen> with SingleTickerProviderStateMixin {
  late TabController _subTabController;

  // TVM Controllers
  final _pvCtrl = TextEditingController(text: '-10000');
  final _fvCtrl = TextEditingController(text: '0');
  final _pmtCtrl = TextEditingController(text: '500');
  final _rateCtrl = TextEditingController(text: '5.5');
  final _nCtrl = TextEditingController(text: '24');
  String _tvmResultMsg = '';

  // Interés Controllers
  final _intPrincipalCtrl = TextEditingController(text: '5000');
  final _intRateCtrl = TextEditingController(text: '6.5');
  final _intYearsCtrl = TextEditingController(text: '3');
  int _compoundFreq = 12; // Mensual
  Map<String, double>? _interestResult;

  // ROI / Margen Controllers
  final _roiCostCtrl = TextEditingController(text: '1000');
  final _roiValueCtrl = TextEditingController(text: '1500');
  String _roiResultMsg = '';

  // Punto de Equilibrio Controllers
  final _beFixedCtrl = TextEditingController(text: '12000');
  final _beVarCtrl = TextEditingController(text: '15');
  final _bePriceCtrl = TextEditingController(text: '35');
  Map<String, double>? _beResult;

  // Amortización Controllers
  final _amortPrincipalCtrl = TextEditingController(text: '20000');
  final _amortRateCtrl = TextEditingController(text: '8.5');
  final _amortMonthsCtrl = TextEditingController(text: '12');
  List<AmortizationRow>? _amortSchedule;

  // VAN (NPV) & TIR (IRR) Controllers
  final _npvRateCtrl = TextEditingController(text: '10');
  final _npvInvestCtrl = TextEditingController(text: '50000');
  final _npvFlowsCtrl = TextEditingController(text: '15000, 18000, 22000, 25000');
  String _npvResultMsg = '';

  @override
  void initState() {
    super.initState();
    _subTabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _subTabController.dispose();
    _pvCtrl.dispose();
    _fvCtrl.dispose();
    _pmtCtrl.dispose();
    _rateCtrl.dispose();
    _nCtrl.dispose();
    _intPrincipalCtrl.dispose();
    _intRateCtrl.dispose();
    _intYearsCtrl.dispose();
    _roiCostCtrl.dispose();
    _roiValueCtrl.dispose();
    _beFixedCtrl.dispose();
    _beVarCtrl.dispose();
    _bePriceCtrl.dispose();
    _amortPrincipalCtrl.dispose();
    _amortRateCtrl.dispose();
    _amortMonthsCtrl.dispose();
    _npvRateCtrl.dispose();
    _npvInvestCtrl.dispose();
    _npvFlowsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Calculadora Financiera (Capa 3)',
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: primaryText),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Barra de pestañas financieras
          Container(
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06)),
            ),
            child: TabBar(
              controller: _subTabController,
              isScrollable: true,
              indicator: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              labelColor: const Color(0xFFC084FC),
              unselectedLabelColor: secondaryText,
              labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12),
              tabs: const [
                Tab(text: 'TVM'),
                Tab(text: 'Interés'),
                Tab(text: 'ROI & Márgenes'),
                Tab(text: 'Punto Equilibrio'),
                Tab(text: 'Amortización'),
                Tab(text: 'VAN & TIR'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 480,
            child: TabBarView(
              controller: _subTabController,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildTVMTab(),
                _buildInterestTab(),
                _buildROITab(),
                _buildBreakEvenTab(),
                _buildAmortizationTab(),
                _buildNPVTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- TVM TAB ----------------
  Widget _buildTVMTab() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Valor del Dinero en el Tiempo (TVM)', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInputField('PV (Valor Presente)', _pvCtrl)),
              const SizedBox(width: 8),
              Expanded(child: _buildInputField('FV (Valor Futuro)', _fvCtrl)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInputField('PMT (Pago por Período)', _pmtCtrl)),
              const SizedBox(width: 8),
              Expanded(child: _buildInputField('i% (Tasa Periódic. %)', _rateCtrl)),
            ],
          ),
          const SizedBox(height: 8),
          _buildInputField('N (Número de Períodos)', _nCtrl),
          const SizedBox(height: 12),
          Text('Calcular variable desconocida:', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildCalcBtn('Resolver FV', () => _solveTVM('FV')),
              _buildCalcBtn('Resolver PV', () => _solveTVM('PV')),
              _buildCalcBtn('Resolver PMT', () => _solveTVM('PMT')),
              _buildCalcBtn('Resolver N', () => _solveTVM('N')),
            ],
          ),
          const SizedBox(height: 16),
          _buildResultDisplay(_tvmResultMsg),
        ],
      ),
    );
  }

  void _solveTVM(String target) {
    try {
      final pv = double.tryParse(_pvCtrl.text) ?? 0;
      final fv = double.tryParse(_fvCtrl.text) ?? 0;
      final pmt = double.tryParse(_pmtCtrl.text) ?? 0;
      final rate = double.tryParse(_rateCtrl.text) ?? 0;
      final n = double.tryParse(_nCtrl.text) ?? 0;

      if (target == 'FV') {
        final res = FinancialOps.calculateFV(pv: pv, pmt: pmt, ratePct: rate, n: n);
        _fvCtrl.text = res.toStringAsFixed(2);
        setState(() => _tvmResultMsg = 'Valor Futuro (FV) = \$${MatrixOps.formatDouble(res)}');
        widget.state.addGenericHistory('financial', 'TVM FV(PV=$pv, PMT=$pmt, i=$rate%, N=$n)', '\$${res.toStringAsFixed(2)}');
      } else if (target == 'PV') {
        final res = FinancialOps.calculatePV(fv: fv, pmt: pmt, ratePct: rate, n: n);
        _pvCtrl.text = res.toStringAsFixed(2);
        setState(() => _tvmResultMsg = 'Valor Presente (PV) = \$${MatrixOps.formatDouble(res)}');
        widget.state.addGenericHistory('financial', 'TVM PV(FV=$fv, PMT=$pmt, i=$rate%, N=$n)', '\$${res.toStringAsFixed(2)}');
      } else if (target == 'PMT') {
        final res = FinancialOps.calculatePMT(pv: pv, fv: fv, ratePct: rate, n: n);
        _pmtCtrl.text = res.toStringAsFixed(2);
        setState(() => _tvmResultMsg = 'Pago Periódico (PMT) = \$${MatrixOps.formatDouble(res)}');
        widget.state.addGenericHistory('financial', 'TVM PMT(PV=$pv, FV=$fv, i=$rate%, N=$n)', '\$${res.toStringAsFixed(2)}');
      } else if (target == 'N') {
        final res = FinancialOps.calculateN(pv: pv, fv: fv, pmt: pmt, ratePct: rate);
        _nCtrl.text = res.toStringAsFixed(2);
        setState(() => _tvmResultMsg = 'Períodos (N) = ${MatrixOps.formatDouble(res)} períodos');
        widget.state.addGenericHistory('financial', 'TVM N(PV=$pv, FV=$fv, PMT=$pmt, i=$rate%)', '${res.toStringAsFixed(2)} per');
      }
    } catch (e) {
      setState(() => _tvmResultMsg = 'Error: ${e.toString()}');
    }
  }

  // ---------------- INTERÉS TAB ----------------
  Widget _buildInterestTab() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Interés Simple y Compuesto', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildInputField('Capital Inicial (\$)', _intPrincipalCtrl),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInputField('Tasa Anual (%)', _intRateCtrl)),
              const SizedBox(width: 8),
              Expanded(child: _buildInputField('Plazo (Años)', _intYearsCtrl)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Frecuencia Compuesto: ', style: GoogleFonts.outfit(fontSize: 12)),
              DropdownButton<int>(
                value: _compoundFreq,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Anual (1/año)')),
                  DropdownMenuItem(value: 4, child: Text('Trimestral (4/año)')),
                  DropdownMenuItem(value: 12, child: Text('Mensual (12/año)')),
                  DropdownMenuItem(value: 365, child: Text('Diario (365/año)')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _compoundFreq = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildCalcBtn('Calcular Int. Simple', _calcSimpleInterest),
              const SizedBox(width: 8),
              _buildCalcBtn('Calcular Int. Compuesto', _calcCompoundInterest),
            ],
          ),
          const SizedBox(height: 16),
          if (_interestResult != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text('Interés Ganado: \$${_interestResult!['interest']!.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC))),
                  Text('Monto Total Acumulado: \$${_interestResult!['total']!.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _calcSimpleInterest() {
    final p = double.tryParse(_intPrincipalCtrl.text) ?? 0;
    final r = double.tryParse(_intRateCtrl.text) ?? 0;
    final y = double.tryParse(_intYearsCtrl.text) ?? 0;
    final res = FinancialOps.simpleInterest(principal: p, annualRatePct: r, years: y);
    setState(() => _interestResult = res);
    widget.state.addGenericHistory('financial', 'Int. Simple(P=\$$p, r=$r%, t=${y}a)', 'Ganado: \$${res['interest']!.toStringAsFixed(2)}');
  }

  void _calcCompoundInterest() {
    final p = double.tryParse(_intPrincipalCtrl.text) ?? 0;
    final r = double.tryParse(_intRateCtrl.text) ?? 0;
    final y = double.tryParse(_intYearsCtrl.text) ?? 0;
    final res = FinancialOps.compoundInterest(principal: p, annualRatePct: r, years: y, compoundingFrequencyPerYear: _compoundFreq);
    setState(() => _interestResult = res);
    widget.state.addGenericHistory('financial', 'Int. Compuesto(P=\$$p, r=$r%, t=${y}a, freq=$_compoundFreq)', 'Ganado: \$${res['interest']!.toStringAsFixed(2)}');
  }

  // ---------------- ROI TAB ----------------
  Widget _buildROITab() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ROI, Margen y Markup', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildInputField('Costo Inicial / de Producción (\$)', _roiCostCtrl),
          const SizedBox(height: 8),
          _buildInputField('Valor Final / Precio de Venta (\$)', _roiValueCtrl),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _calcROIAndMargins,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            child: Text('Calcular Rentabilidad y Márgenes', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          _buildResultDisplay(_roiResultMsg),
        ],
      ),
    );
  }

  void _calcROIAndMargins() {
    try {
      final cost = double.tryParse(_roiCostCtrl.text) ?? 0;
      final val = double.tryParse(_roiValueCtrl.text) ?? 0;
      final roi = FinancialOps.calculateROI(initialCost: cost, finalValue: val);
      final margin = FinancialOps.calculateProfitMargin(cost: cost, price: val);
      final markup = FinancialOps.calculateMarkup(cost: cost, price: val);

      final msg = 'ROI: ${roi.toStringAsFixed(2)}%\nMargen de Ganancia: ${margin.toStringAsFixed(2)}%\nMarkup (Sobreprecio): ${markup.toStringAsFixed(2)}%';
      setState(() => _roiResultMsg = msg);
      widget.state.addGenericHistory('financial', 'ROI & Márgenes(Costo=\$$cost, Precio=\$$val)', 'ROI: ${roi.toStringAsFixed(1)}%');
    } catch (e) {
      setState(() => _roiResultMsg = 'Error: ${e.toString()}');
    }
  }

  // ---------------- BREAK EVEN TAB ----------------
  Widget _buildBreakEvenTab() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Punto de Equilibrio (Break-Even)', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildInputField('Costos Fijos Totales (\$)', _beFixedCtrl),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInputField('Costo Var. / Unidad (\$)', _beVarCtrl)),
              const SizedBox(width: 8),
              Expanded(child: _buildInputField('Precio / Unidad (\$)', _bePriceCtrl)),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _calcBreakEven,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            child: Text('Calcular Punto de Equilibrio', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          if (_beResult != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  Text('Unidades Mínimas: ${_beResult!['units']!.toStringAsFixed(0)} unidades', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                  Text('Ingreso Mínimo de Equilibrio: \$${_beResult!['revenue']!.toStringAsFixed(2)}', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                  Text('Margen de Contribución: \$${_beResult!['marginPerUnit']!.toStringAsFixed(2)} / u', style: GoogleFonts.outfit(fontSize: 13, color: Colors.white70)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _calcBreakEven() {
    try {
      final f = double.tryParse(_beFixedCtrl.text) ?? 0;
      final v = double.tryParse(_beVarCtrl.text) ?? 0;
      final p = double.tryParse(_bePriceCtrl.text) ?? 0;
      final res = FinancialOps.breakEvenAnalysis(fixedCosts: f, variableCostPerUnit: v, pricePerUnit: p);
      setState(() => _beResult = res);
      widget.state.addGenericHistory('financial', 'Punto Equilibrio(Fijos=\$$f, Var=\$$v, Precio=\$$p)', '${res['units']!.toInt()} u');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // ---------------- AMORTIZATION TAB ----------------
  Widget _buildAmortizationTab() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Amortización de Préstamos', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInputField('Monto Préstamo (\$)', _amortPrincipalCtrl)),
              const SizedBox(width: 8),
              Expanded(child: _buildInputField('Tasa Anual (%)', _amortRateCtrl)),
              const SizedBox(width: 8),
              Expanded(child: _buildInputField('Plazo (Meses)', _amortMonthsCtrl)),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _calcAmortization,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            child: Text('Generar Tabla Amortización', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          if (_amortSchedule != null)
            Expanded(
              child: SingleChildScrollView(
                child: DataTable(
                  columnSpacing: 10,
                  headingRowHeight: 28,
                  dataRowMinHeight: 24,
                  dataRowMaxHeight: 28,
                  columns: const [
                    DataColumn(label: Text('Mes', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Cuota', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Capital', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Interés', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Saldo', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                  ],
                  rows: _amortSchedule!.map((row) {
                    return DataRow(cells: [
                      DataCell(Text(row.month.toString(), style: const TextStyle(fontSize: 10))),
                      DataCell(Text('\$${row.payment.toStringAsFixed(1)}', style: const TextStyle(fontSize: 10))),
                      DataCell(Text('\$${row.principal.toStringAsFixed(1)}', style: const TextStyle(fontSize: 10))),
                      DataCell(Text('\$${row.interest.toStringAsFixed(1)}', style: const TextStyle(fontSize: 10))),
                      DataCell(Text('\$${row.remainingBalance.toStringAsFixed(1)}', style: const TextStyle(fontSize: 10))),
                    ]);
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _calcAmortization() {
    final p = double.tryParse(_amortPrincipalCtrl.text) ?? 0;
    final r = double.tryParse(_amortRateCtrl.text) ?? 0;
    final m = int.tryParse(_amortMonthsCtrl.text) ?? 0;
    final res = FinancialOps.generateAmortizationSchedule(principal: p, annualRatePct: r, months: m);
    setState(() => _amortSchedule = res);
    widget.state.addGenericHistory('financial', 'Amortización Préstamo(P=\$$p, r=$r%, m=$m)', 'Cuota: \$${res.first.payment.toStringAsFixed(2)}');
  }

  // ---------------- NPV & IRR TAB ----------------
  Widget _buildNPVTab() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Valor Actual Neto (VAN) y TIR', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildInputField('Tasa Descuento (%)', _npvRateCtrl)),
              const SizedBox(width: 8),
              Expanded(child: _buildInputField('Inversión Inicial (\$)', _npvInvestCtrl)),
            ],
          ),
          const SizedBox(height: 8),
          _buildInputField('Flujos de Caja (separados por coma)', _npvFlowsCtrl),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _calcNPVAndIRR,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            child: Text('Calcular VAN y TIR', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 16),
          _buildResultDisplay(_npvResultMsg),
        ],
      ),
    );
  }

  void _calcNPVAndIRR() {
    try {
      final rate = double.tryParse(_npvRateCtrl.text) ?? 0;
      final invest = double.tryParse(_npvInvestCtrl.text) ?? 0;
      final flows = _npvFlowsCtrl.text.split(',').map((e) => double.tryParse(e.trim()) ?? 0.0).toList();

      final npv = FinancialOps.calculateNPV(discountRatePct: rate, initialInvestment: invest, cashFlows: flows);
      final irr = FinancialOps.calculateIRR(initialInvestment: invest, cashFlows: flows);

      final msg = 'VAN (Valor Actual Neto): \$${npv.toStringAsFixed(2)}\nTIR (Tasa Interna de Retorno): ${irr.toStringAsFixed(2)}%';
      setState(() => _npvResultMsg = msg);
      widget.state.addGenericHistory('financial', 'VAN & TIR(Inv=\$$invest, rate=$rate%)', 'VAN: \$${npv.toStringAsFixed(0)}, TIR: ${irr.toStringAsFixed(1)}%');
    } catch (e) {
      setState(() => _npvResultMsg = 'Error: ${e.toString()}');
    }
  }

  // Helpers
  Widget _buildInputField(String label, TextEditingController controller) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.outfit(fontSize: 11, color: isDark ? Colors.white70 : Colors.black54)),
        const SizedBox(height: 2),
        SizedBox(
          height: 36,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.text,
            style: GoogleFonts.outfit(fontSize: 13, color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              filled: true,
              fillColor: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12), borderRadius: BorderRadius.circular(6)),
              focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF6366F1)), borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalcBtn(String label, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.2),
            foregroundColor: const Color(0xFFC084FC),
            padding: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          child: Text(label, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildResultDisplay(String msg) {
    if (msg.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.deepPurple.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
      child: Text(msg, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFC084FC)), textAlign: TextAlign.center),
    );
  }
}
