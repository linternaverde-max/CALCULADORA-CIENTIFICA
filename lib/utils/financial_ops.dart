import 'dart:math' as math;

class AmortizationRow {
  final int month;
  final double payment;
  final double principal;
  final double interest;
  final double remainingBalance;

  AmortizationRow({
    required this.month,
    required this.payment,
    required this.principal,
    required this.interest,
    required this.remainingBalance,
  });
}

class FinancialOps {
  // ==========================================
  // 1. VALOR DEL DINERO EN EL TIEMPO (TVM)
  // ==========================================

  /// Calcula el Valor Futuro (FV).
  static double calculateFV({
    required double pv,
    required double pmt,
    required double ratePct,
    required double n,
  }) {
    final i = ratePct / 100;
    if (i == 0) return -(pv + pmt * n);
    final factor = math.pow(1 + i, n).toDouble();
    return -(pv * factor + pmt * ((factor - 1) / i));
  }

  /// Calcula el Valor Presente (PV).
  static double calculatePV({
    required double fv,
    required double pmt,
    required double ratePct,
    required double n,
  }) {
    final i = ratePct / 100;
    if (i == 0) return -(fv + pmt * n);
    final factor = math.pow(1 + i, n).toDouble();
    return -(fv + pmt * ((factor - 1) / i)) / factor;
  }

  /// Calcula el Pago Periódico (PMT).
  static double calculatePMT({
    required double pv,
    required double fv,
    required double ratePct,
    required double n,
  }) {
    final i = ratePct / 100;
    if (i == 0) return -(pv + fv) / n;
    final factor = math.pow(1 + i, n).toDouble();
    return -(pv * factor + fv) * i / (factor - 1);
  }

  /// Calcula el número de períodos (N).
  static double calculateN({
    required double pv,
    required double fv,
    required double pmt,
    required double ratePct,
  }) {
    final i = ratePct / 100;
    if (i == 0) {
      if (pmt == 0) throw ArgumentError('No se puede resolver N con pago e interés cero.');
      return -(pv + fv) / pmt;
    }
    final num = pmt - fv * i;
    final den = pmt + pv * i;
    if (num / den <= 0) throw ArgumentError('Valores inconsistentes para calcular N.');
    return math.log(num / den) / math.log(1 + i);
  }

  // ==========================================
  // 2. INTERÉS SIMPLE Y COMPUESTO
  // ==========================================

  /// Interés Simple: A = P(1 + r*t), I = P*r*t
  static Map<String, double> simpleInterest({
    required double principal,
    required double annualRatePct,
    required double years,
  }) {
    final r = annualRatePct / 100;
    final interest = principal * r * years;
    final total = principal + interest;
    return {
      'interest': interest,
      'total': total,
    };
  }

  /// Interés Compuesto: A = P(1 + r/n)^(n*t)
  static Map<String, double> compoundInterest({
    required double principal,
    required double annualRatePct,
    required double years,
    required int compoundingFrequencyPerYear, // 1=anual, 12=mensual, 365=diario
  }) {
    final r = annualRatePct / 100;
    final n = compoundingFrequencyPerYear;
    final amount = principal * math.pow(1 + r / n, n * years).toDouble();
    final interest = amount - principal;
    return {
      'interest': interest,
      'total': amount,
    };
  }

  // ==========================================
  // 3. ROI, MARGEN Y MARKUP
  // ==========================================

  /// ROI = ((Ganancia - Costo) / Costo) * 100%
  static double calculateROI({required double initialCost, required double finalValue}) {
    if (initialCost <= 0) throw ArgumentError('El costo inicial debe ser mayor a 0.');
    return ((finalValue - initialCost) / initialCost) * 100;
  }

  /// Margen de Ganancia % = ((Precio - Costo) / Precio) * 100%
  static double calculateProfitMargin({required double cost, required double price}) {
    if (price <= 0) throw ArgumentError('El precio debe ser mayor a 0.');
    return ((price - cost) / price) * 100;
  }

  /// Markup % = ((Precio - Costo) / Costo) * 100%
  static double calculateMarkup({required double cost, required double price}) {
    if (cost <= 0) throw ArgumentError('El costo debe ser mayor a 0.');
    return ((price - cost) / cost) * 100;
  }

  // ==========================================
  // 4. PUNTO DE EQUILIBRIO (BREAK-EVEN)
  // ==========================================

  static Map<String, double> breakEvenAnalysis({
    required double fixedCosts,
    required double variableCostPerUnit,
    required double pricePerUnit,
  }) {
    final marginPerUnit = pricePerUnit - variableCostPerUnit;
    if (marginPerUnit <= 0) {
      throw ArgumentError('El precio por unidad debe ser mayor al costo variable.');
    }
    final breakEvenUnits = fixedCosts / marginPerUnit;
    final breakEvenRevenue = breakEvenUnits * pricePerUnit;
    return {
      'units': breakEvenUnits,
      'revenue': breakEvenRevenue,
      'marginPerUnit': marginPerUnit,
    };
  }

  // ==========================================
  // 5. AMORTIZACIÓN DE PRÉSTAMOS
  // ==========================================

  static List<AmortizationRow> generateAmortizationSchedule({
    required double principal,
    required double annualRatePct,
    required int months,
  }) {
    final List<AmortizationRow> schedule = [];
    final monthlyRate = (annualRatePct / 100) / 12;

    double monthlyPayment;
    if (monthlyRate == 0) {
      monthlyPayment = principal / months;
    } else {
      final factor = math.pow(1 + monthlyRate, months).toDouble();
      monthlyPayment = principal * (monthlyRate * factor) / (factor - 1);
    }

    double balance = principal;
    for (int m = 1; m <= months; m++) {
      final interest = balance * monthlyRate;
      double principalPayment = monthlyPayment - interest;
      if (m == months || balance < principalPayment) {
        principalPayment = balance;
        monthlyPayment = principalPayment + interest;
      }
      balance -= principalPayment;
      if (balance < 1e-6) balance = 0.0;

      schedule.add(AmortizationRow(
        month: m,
        payment: monthlyPayment,
        principal: principalPayment,
        interest: interest,
        remainingBalance: balance,
      ));
    }

    return schedule;
  }

  // ==========================================
  // 6. VAN (NPV) Y TIR (IRR)
  // ==========================================

  /// Valor Actual Neto (NPV / VAN).
  static double calculateNPV({
    required double discountRatePct,
    required double initialInvestment,
    required List<double> cashFlows,
  }) {
    final r = discountRatePct / 100;
    double npv = -initialInvestment;
    for (int t = 0; t < cashFlows.length; t++) {
      npv += cashFlows[t] / math.pow(1 + r, t + 1);
    }
    return npv;
  }

  /// Tasa Interna de Retorno (IRR / TIR) mediante método numérico de Newton-Raphson / Bisección.
  static double calculateIRR({
    required double initialInvestment,
    required List<double> cashFlows,
  }) {
    double low = -0.999;
    double high = 10.0; // 1000%
    double irr = 0.1;

    for (int iter = 0; iter < 100; iter++) {
      final npv = calculateNPV(
        discountRatePct: irr * 100,
        initialInvestment: initialInvestment,
        cashFlows: cashFlows,
      );

      if (npv.abs() < 1e-6) return irr * 100;

      // Derivada dNPV/dr
      double dNpv = 0.0;
      for (int t = 0; t < cashFlows.length; t++) {
        dNpv -= (t + 1) * cashFlows[t] / math.pow(1 + irr, t + 2);
      }

      if (dNpv.abs() > 1e-12) {
        final newIrr = irr - npv / dNpv;
        if (newIrr > low && newIrr < high) {
          irr = newIrr;
          continue;
        }
      }

      // Método de bisección de respaldo
      final npvLow = calculateNPV(discountRatePct: low * 100, initialInvestment: initialInvestment, cashFlows: cashFlows);
      final npvMid = calculateNPV(discountRatePct: irr * 100, initialInvestment: initialInvestment, cashFlows: cashFlows);

      if (npvLow * npvMid < 0) {
        high = irr;
      } else {
        low = irr;
      }
      irr = (low + high) / 2;
    }

    return irr * 100;
  }
}
