import 'dart:math' as math;

class PhysicsParam {
  final String id;
  final String name;
  final String symbol;
  final String unit;
  final double defaultValue;

  PhysicsParam({
    required this.id,
    required this.name,
    required this.symbol,
    required this.unit,
    this.defaultValue = 0.0,
  });
}

class PhysicsResult {
  final double value;
  final String symbol;
  final String unit;
  final String formulaUsed;
  final List<String> steps;

  PhysicsResult({
    required this.value,
    required this.symbol,
    required this.unit,
    required this.formulaUsed,
    required this.steps,
  });
}

class PhysicsUnitInfo {
  final String symbol;
  final String name;
  final String category;
  final String description;
  final String equivalence;

  const PhysicsUnitInfo({
    required this.symbol,
    required this.name,
    required this.category,
    required this.description,
    required this.equivalence,
  });
}

enum PhysicsCategory {
  mecanica,
  electricidadMagnetismo,
}

class PhysicsOps {
  static const double g = 9.80665; // Aceleración de la gravedad (m/s²)
  static const double ke = 8.9875517923e9; // Constante de Coulomb (N·m²/C²)

  static final Map<String, PhysicsUnitInfo> unitDictionary = {
    'm': const PhysicsUnitInfo(
      symbol: 'm',
      name: 'Metro(s)',
      category: 'Longitud / Distancia',
      description: 'Unidad fundamental del Sistema Internacional (SI) para medir la distancia y longitud espacial.',
      equivalence: '1 m = 100 cm = 1,000 mm',
    ),
    's': const PhysicsUnitInfo(
      symbol: 's',
      name: 'Segundo(s)',
      category: 'Tiempo',
      description: 'Unidad fundamental del SI para medir la duración de tiempo.',
      equivalence: '1 s = 1/60 minutos',
    ),
    'kg': const PhysicsUnitInfo(
      symbol: 'kg',
      name: 'Kilogramo(s)',
      category: 'Masa',
      description: 'Unidad fundamental del SI para medir la cantidad de masa de un cuerpo.',
      equivalence: '1 kg = 1,000 gramos',
    ),
    'm/s': const PhysicsUnitInfo(
      symbol: 'm/s',
      name: 'Metros por segundo',
      category: 'Velocidad / Rapidez',
      description: 'Unidad derivada del SI para medir la velocidad de desplazamiento por segundo.',
      equivalence: '1 m/s = 3.6 km/h',
    ),
    'm/s²': const PhysicsUnitInfo(
      symbol: 'm/s²',
      name: 'Metros por segundo al cuadrado',
      category: 'Aceleración',
      description: 'Unidad derivada del SI para medir el cambio de velocidad por unidad de tiempo.',
      equivalence: '1 m/s² = cambio de 1 (m/s) cada segundo',
    ),
    'N': const PhysicsUnitInfo(
      symbol: 'N',
      name: 'Newton(s)',
      category: 'Fuerza / Peso',
      description: 'Unidad derivada del SI para la fuerza. Es la fuerza para acelerar 1 kg a 1 m/s².',
      equivalence: '1 N = 1 kg·m/s²',
    ),
    'J': const PhysicsUnitInfo(
      symbol: 'J',
      name: 'Joule(s) / Julio(s)',
      category: 'Energía / Trabajo / Calor',
      description: 'Unidad del SI para energía y trabajo. Trabajo de 1 N desplazado a lo largo de 1 m.',
      equivalence: '1 J = 1 N·m = 1 kg·m²/s²',
    ),
    'W': const PhysicsUnitInfo(
      symbol: 'W',
      name: 'Watt(s) / Vatio(s)',
      category: 'Potencia',
      description: 'Unidad del SI para la rapidez de consumo o transferencia de energía.',
      equivalence: '1 W = 1 J/s = 1 V·A',
    ),
    'V': const PhysicsUnitInfo(
      symbol: 'V',
      name: 'Voltio(s) / Volts',
      category: 'Potencial Eléctrico / Tensión',
      description: 'Unidad del SI para la diferencia de potencial eléctrico o voltaje.',
      equivalence: '1 V = 1 W/A = 1 J/C',
    ),
    'A': const PhysicsUnitInfo(
      symbol: 'A',
      name: 'Amperio(s) / Ampere(s)',
      category: 'Corriente Eléctrica',
      description: 'Unidad fundamental del SI para la intensidad de corriente eléctrica.',
      equivalence: '1 A = 1 Coulomb por segundo (1 C/s)',
    ),
    'Ω': const PhysicsUnitInfo(
      symbol: 'Ω',
      name: 'Ohmio(s) / Ohms',
      category: 'Resistencia Eléctrica',
      description: 'Unidad del SI para medir la oposición al flujo de la corriente eléctrica.',
      equivalence: '1 Ω = 1 V / 1 A',
    ),
    'C': const PhysicsUnitInfo(
      symbol: 'C',
      name: 'Coulomb(s) / Culombio(s)',
      category: 'Carga Eléctrica',
      description: 'Unidad del SI para la cantidad de carga eléctrica acumulada o transportada.',
      equivalence: '1 C = 1 A·s ≈ 6.242×10¹⁸ electrones',
    ),
    'N/C': const PhysicsUnitInfo(
      symbol: 'N/C',
      name: 'Newtons por Coulomb',
      category: 'Campo Eléctrico',
      description: 'Unidad del SI para la fuerza ejercida por unidad de carga en un campo eléctrico.',
      equivalence: '1 N/C = 1 V/m',
    ),
    'T': const PhysicsUnitInfo(
      symbol: 'T',
      name: 'Tesla(s)',
      category: 'Campo Magnético',
      description: 'Unidad del SI para medir la densidad de flujo o campo magnético B.',
      equivalence: '1 T = 1 N/(A·m) = 1 Wb/m²',
    ),
    'F': const PhysicsUnitInfo(
      symbol: 'F',
      name: 'Faradio(s) / Farad(s)',
      category: 'Capacitancia Eléctrica',
      description: 'Unidad del SI para medir la capacidad de almacenar carga por voltio.',
      equivalence: '1 F = 1 C / 1 V',
    ),
    'kg·m/s': const PhysicsUnitInfo(
      symbol: 'kg·m/s',
      name: 'Kilogramos metro por segundo',
      category: 'Momento Lineal',
      description: 'Unidad para la cantidad de movimiento o momento lineal (masa por velocidad).',
      equivalence: '1 kg·m/s = 1 N·s',
    ),
    'deg': const PhysicsUnitInfo(
      symbol: 'deg / °',
      name: 'Grados Sexagesimales',
      category: 'Ángulo Plano',
      description: 'Medida angular basada en dividir la circunferencia en 360 partes iguales.',
      equivalence: '180° = π radianes',
    ),
  };

  static List<PhysicsUnitInfo> getUnitsForFormula(Map<String, dynamic> formula) {
    final Set<String> symbols = {};
    final params = formula['params'] as List<PhysicsParam>? ?? [];
    for (final p in params) {
      symbols.add(p.unit);
    }
    if (formula['resultUnit'] != null) {
      symbols.add(formula['resultUnit'] as String);
    }

    final List<PhysicsUnitInfo> list = [];
    for (final s in symbols) {
      if (unitDictionary.containsKey(s)) {
        list.add(unitDictionary[s]!);
      } else {
        list.add(PhysicsUnitInfo(
          symbol: s,
          name: 'Unidad $s',
          category: 'Magnitud Física',
          description: 'Unidad de medida empleada en esta fórmula.',
          equivalence: 'Unidad del SI',
        ));
      }
    }
    return list;
  }

  // Lista de fórmulas organizadas por rama
  static List<Map<String, dynamic>> getFormulas() {
    return [
      // ---------------- MECÁNICA ----------------
      {
        'id': 'mrua_v',
        'category': PhysicsCategory.mecanica,
        'title': 'Velocidad Final (MRUA)',
        'formula': 'v = v0 + a * t',
        'resultSymbol': 'v',
        'resultUnit': 'm/s',
        'params': [
          PhysicsParam(id: 'v0', name: 'Velocidad inicial', symbol: 'v₀', unit: 'm/s', defaultValue: 0),
          PhysicsParam(id: 'a', name: 'Aceleración', symbol: 'a', unit: 'm/s²', defaultValue: 9.81),
          PhysicsParam(id: 't', name: 'Tiempo', symbol: 't', unit: 's', defaultValue: 5),
        ],
        'calculate': (Map<String, double> inputs) {
          final v0 = inputs['v0'] ?? 0;
          final a = inputs['a'] ?? 0;
          final t = inputs['t'] ?? 0;
          final v = v0 + a * t;
          return PhysicsResult(
            value: v,
            symbol: 'v',
            unit: 'm/s',
            formulaUsed: 'v = v₀ + a · t',
            steps: [
              '1. Sustituir valores: v = $v0 + ($a) · ($t)',
              '2. Multiplicar aceleración y tiempo: ${a * t}',
              '3. Sumar velocidad inicial: $v m/s',
            ],
          );
        },
      },
      {
        'id': 'mrua_d',
        'category': PhysicsCategory.mecanica,
        'title': 'Distancia / Desplazamiento (MRUA)',
        'formula': 'd = v0 * t + 0.5 * a * t²',
        'resultSymbol': 'd',
        'resultUnit': 'm',
        'params': [
          PhysicsParam(id: 'v0', name: 'Velocidad inicial', symbol: 'v₀', unit: 'm/s', defaultValue: 0),
          PhysicsParam(id: 'a', name: 'Aceleración', symbol: 'a', unit: 'm/s²', defaultValue: 2.0),
          PhysicsParam(id: 't', name: 'Tiempo', symbol: 't', unit: 's', defaultValue: 4),
        ],
        'calculate': (Map<String, double> inputs) {
          final v0 = inputs['v0'] ?? 0;
          final a = inputs['a'] ?? 0;
          final t = inputs['t'] ?? 0;
          final d = v0 * t + 0.5 * a * t * t;
          return PhysicsResult(
            value: d,
            symbol: 'd',
            unit: 'm',
            formulaUsed: 'd = v₀ · t + ½ · a · t²',
            steps: [
              '1. Término v₀ · t = $v0 · $t = ${v0 * t}',
              '2. Término ½ · a · t² = 0.5 · $a · ($t²) = ${0.5 * a * t * t}',
              '3. Suma total: $d m',
            ],
          );
        },
      },
      {
        'id': 'newton_f',
        'category': PhysicsCategory.mecanica,
        'title': 'Segunda Ley de Newton (Fuerza)',
        'formula': 'F = m * a',
        'resultSymbol': 'F',
        'resultUnit': 'N',
        'params': [
          PhysicsParam(id: 'm', name: 'Masa', symbol: 'm', unit: 'kg', defaultValue: 10),
          PhysicsParam(id: 'a', name: 'Aceleración', symbol: 'a', unit: 'm/s²', defaultValue: 9.81),
        ],
        'calculate': (Map<String, double> inputs) {
          final m = inputs['m'] ?? 0;
          final a = inputs['a'] ?? 0;
          final f = m * a;
          return PhysicsResult(
            value: f,
            symbol: 'F',
            unit: 'N',
            formulaUsed: 'F = m · a',
            steps: [
              '1. Multiplicar masa por aceleración: $m kg · $a m/s²',
              '2. Resultado de la fuerza: $f N',
            ],
          );
        },
      },
      {
        'id': 'work',
        'category': PhysicsCategory.mecanica,
        'title': 'Trabajo Mecánico',
        'formula': 'W = F * d * cos(θ)',
        'resultSymbol': 'W',
        'resultUnit': 'J',
        'params': [
          PhysicsParam(id: 'f', name: 'Fuerza', symbol: 'F', unit: 'N', defaultValue: 50),
          PhysicsParam(id: 'd', name: 'Distancia', symbol: 'd', unit: 'm', defaultValue: 10),
          PhysicsParam(id: 'theta', name: 'Ángulo', symbol: 'θ', unit: 'deg', defaultValue: 0),
        ],
        'calculate': (Map<String, double> inputs) {
          final f = inputs['f'] ?? 0;
          final d = inputs['d'] ?? 0;
          final theta = inputs['theta'] ?? 0;
          final rad = theta * math.pi / 180;
          final w = f * d * math.cos(rad);
          return PhysicsResult(
            value: w,
            symbol: 'W',
            unit: 'J',
            formulaUsed: 'W = F · d · cos(θ)',
            steps: [
              '1. cos($theta°) = ${math.cos(rad).toStringAsFixed(4)}',
              '2. Multiplicar F · d · cos(θ) = $f · $d · ${math.cos(rad).toStringAsFixed(4)}',
              '3. Trabajo realizado: ${w.toStringAsFixed(4)} Joules',
            ],
          );
        },
      },
      {
        'id': 'kinetic_energy',
        'category': PhysicsCategory.mecanica,
        'title': 'Energía Cinética',
        'formula': 'K = 0.5 * m * v²',
        'resultSymbol': 'K',
        'resultUnit': 'J',
        'params': [
          PhysicsParam(id: 'm', name: 'Masa', symbol: 'm', unit: 'kg', defaultValue: 2),
          PhysicsParam(id: 'v', name: 'Velocidad', symbol: 'v', unit: 'm/s', defaultValue: 15),
        ],
        'calculate': (Map<String, double> inputs) {
          final m = inputs['m'] ?? 0;
          final v = inputs['v'] ?? 0;
          final k = 0.5 * m * v * v;
          return PhysicsResult(
            value: k,
            symbol: 'K',
            unit: 'J',
            formulaUsed: 'K = ½ · m · v²',
            steps: [
              '1. v² = ($v)² = ${v * v}',
              '2. K = 0.5 · $m · ${v * v}',
              '3. Energía cinética: $k J',
            ],
          );
        },
      },
      {
        'id': 'potential_energy',
        'category': PhysicsCategory.mecanica,
        'title': 'Energía Potencial Gravitatoria',
        'formula': 'U = m * g * h',
        'resultSymbol': 'U',
        'resultUnit': 'J',
        'params': [
          PhysicsParam(id: 'm', name: 'Masa', symbol: 'm', unit: 'kg', defaultValue: 5),
          PhysicsParam(id: 'h', name: 'Altura', symbol: 'h', unit: 'm', defaultValue: 10),
        ],
        'calculate': (Map<String, double> inputs) {
          final m = inputs['m'] ?? 0;
          final h = inputs['h'] ?? 0;
          final u = m * g * h;
          return PhysicsResult(
            value: u,
            symbol: 'U',
            unit: 'J',
            formulaUsed: 'U = m · g · h (g = 9.807 m/s²)',
            steps: [
              '1. Multiplicar $m kg · 9.80665 m/s² · $h m',
              '2. Energía potencial: ${u.toStringAsFixed(4)} Joules',
            ],
          );
        },
      },
      {
        'id': 'momentum',
        'category': PhysicsCategory.mecanica,
        'title': 'Momento Lineal (Cantidad de Movimiento)',
        'formula': 'p = m * v',
        'resultSymbol': 'p',
        'resultUnit': 'kg·m/s',
        'params': [
          PhysicsParam(id: 'm', name: 'Masa', symbol: 'm', unit: 'kg', defaultValue: 8),
          PhysicsParam(id: 'v', name: 'Velocidad', symbol: 'v', unit: 'm/s', defaultValue: 12),
        ],
        'calculate': (Map<String, double> inputs) {
          final m = inputs['m'] ?? 0;
          final v = inputs['v'] ?? 0;
          final p = m * v;
          return PhysicsResult(
            value: p,
            symbol: 'p',
            unit: 'kg·m/s',
            formulaUsed: 'p = m · v',
            steps: [
              '1. Multiplicar $m kg · $v m/s',
              '2. Momento lineal: $p kg·m/s',
            ],
          );
        },
      },

      // ---------------- ELECTRICIDAD Y MAGNETISMO ----------------
      {
        'id': 'ohm_v',
        'category': PhysicsCategory.electricidadMagnetismo,
        'title': 'Ley de Ohm (Voltaje)',
        'formula': 'V = I * R',
        'resultSymbol': 'V',
        'resultUnit': 'V',
        'params': [
          PhysicsParam(id: 'i', name: 'Corriente eléctrica', symbol: 'I', unit: 'A', defaultValue: 2.5),
          PhysicsParam(id: 'r', name: 'Resistencia', symbol: 'R', unit: 'Ω', defaultValue: 100),
        ],
        'calculate': (Map<String, double> inputs) {
          final i = inputs['i'] ?? 0;
          final r = inputs['r'] ?? 0;
          final v = i * r;
          return PhysicsResult(
            value: v,
            symbol: 'V',
            unit: 'V',
            formulaUsed: 'V = I · R',
            steps: [
              '1. Multiplicar corriente I por resistencia R: $i A · $r Ω',
              '2. Voltaje resultante: $v Voltios',
            ],
          );
        },
      },
      {
        'id': 'elec_power',
        'category': PhysicsCategory.electricidadMagnetismo,
        'title': 'Potencia Eléctrica',
        'formula': 'P = V * I',
        'resultSymbol': 'P',
        'resultUnit': 'W',
        'params': [
          PhysicsParam(id: 'v', name: 'Voltaje', symbol: 'V', unit: 'V', defaultValue: 120),
          PhysicsParam(id: 'i', name: 'Corriente eléctrica', symbol: 'I', unit: 'A', defaultValue: 5),
        ],
        'calculate': (Map<String, double> inputs) {
          final v = inputs['v'] ?? 0;
          final i = inputs['i'] ?? 0;
          final p = v * i;
          return PhysicsResult(
            value: p,
            symbol: 'P',
            unit: 'W',
            formulaUsed: 'P = V · I',
            steps: [
              '1. Multiplicar $v V · $i A',
              '2. Potencia disipada: $p Watts',
            ],
          );
        },
      },
      {
        'id': 'res_parallel',
        'category': PhysicsCategory.electricidadMagnetismo,
        'title': 'Resistencia Equivalente (2 en Paralelo)',
        'formula': 'Req = (R1 * R2) / (R1 + R2)',
        'resultSymbol': 'Req',
        'resultUnit': 'Ω',
        'params': [
          PhysicsParam(id: 'r1', name: 'Resistencia 1', symbol: 'R₁', unit: 'Ω', defaultValue: 200),
          PhysicsParam(id: 'r2', name: 'Resistencia 2', symbol: 'R₂', unit: 'Ω', defaultValue: 300),
        ],
        'calculate': (Map<String, double> inputs) {
          final r1 = inputs['r1'] ?? 0;
          final r2 = inputs['r2'] ?? 0;
          if (r1 + r2 == 0) throw ArgumentError('Suma de resistencias no puede ser cero.');
          final req = (r1 * r2) / (r1 + r2);
          return PhysicsResult(
            value: req,
            symbol: 'Req',
            unit: 'Ω',
            formulaUsed: '1/Req = 1/R₁ + 1/R₂ ➔ Req = (R₁ · R₂) / (R₁ + R₂)',
            steps: [
              '1. R₁ · R₂ = $r1 · $r2 = ${r1 * r2}',
              '2. R₁ + R₂ = $r1 + $r2 = ${r1 + r2}',
              '3. Req = ${r1 * r2} / ${r1 + r2} = ${req.toStringAsFixed(4)} Ω',
            ],
          );
        },
      },
      {
        'id': 'coulomb_force',
        'category': PhysicsCategory.electricidadMagnetismo,
        'title': 'Ley de Coulomb (Fuerza Electrostática)',
        'formula': 'F = ke * |q1 * q2| / r²',
        'resultSymbol': 'F',
        'resultUnit': 'N',
        'params': [
          PhysicsParam(id: 'q1', name: 'Carga 1', symbol: 'q₁', unit: 'C', defaultValue: 1e-6),
          PhysicsParam(id: 'q2', name: 'Carga 2', symbol: 'q₂', unit: 'C', defaultValue: 2e-6),
          PhysicsParam(id: 'r', name: 'Distancia', symbol: 'r', unit: 'm', defaultValue: 0.05),
        ],
        'calculate': (Map<String, double> inputs) {
          final q1 = inputs['q1'] ?? 0;
          final q2 = inputs['q2'] ?? 0;
          final r = inputs['r'] ?? 0;
          if (r <= 0) throw ArgumentError('La distancia r debe ser mayor que 0.');
          final f = ke * (q1 * q2).abs() / (r * r);
          return PhysicsResult(
            value: f,
            symbol: 'F',
            unit: 'N',
            formulaUsed: 'F = kₑ · |q₁ · q₂| / r² (kₑ ≈ 8.988×10⁹ N·m²/C²)',
            steps: [
              '1. |q₁ · q₂| = |$q1 · $q2| = ${(q1 * q2).abs()}',
              '2. r² = ($r)² = ${r * r}',
              '3. Fuerza electrostática: ${f.toStringAsExponential(4)} N',
            ],
          );
        },
      },
      {
        'id': 'electric_field',
        'category': PhysicsCategory.electricidadMagnetismo,
        'title': 'Campo Eléctrico Puntual',
        'formula': 'E = ke * |q| / r²',
        'resultSymbol': 'E',
        'resultUnit': 'N/C',
        'params': [
          PhysicsParam(id: 'q', name: 'Carga puntual', symbol: 'q', unit: 'C', defaultValue: 5e-9),
          PhysicsParam(id: 'r', name: 'Distancia al punto', symbol: 'r', unit: 'm', defaultValue: 0.1),
        ],
        'calculate': (Map<String, double> inputs) {
          final q = inputs['q'] ?? 0;
          final r = inputs['r'] ?? 0;
          if (r <= 0) throw ArgumentError('La distancia r debe ser mayor que 0.');
          final e = ke * q.abs() / (r * r);
          return PhysicsResult(
            value: e,
            symbol: 'E',
            unit: 'N/C',
            formulaUsed: 'E = kₑ · |q| / r²',
            steps: [
              '1. r² = $r² = ${r * r}',
              '2. E = 8.988×10⁹ · ${q.abs()} / ${r * r}',
              '3. Magnitud del campo eléctrico: ${e.toStringAsFixed(2)} N/C',
            ],
          );
        },
      },
      {
        'id': 'magnetic_force_charge',
        'category': PhysicsCategory.electricidadMagnetismo,
        'title': 'Fuerza Magnética sobre Carga Móvil',
        'formula': 'F = |q| * v * B * sin(θ)',
        'resultSymbol': 'F',
        'resultUnit': 'N',
        'params': [
          PhysicsParam(id: 'q', name: 'Carga', symbol: 'q', unit: 'C', defaultValue: 1.6e-19),
          PhysicsParam(id: 'v', name: 'Velocidad', symbol: 'v', unit: 'm/s', defaultValue: 1e6),
          PhysicsParam(id: 'b', name: 'Campo magnético', symbol: 'B', unit: 'T', defaultValue: 0.5),
          PhysicsParam(id: 'theta', name: 'Ángulo', symbol: 'θ', unit: 'deg', defaultValue: 90),
        ],
        'calculate': (Map<String, double> inputs) {
          final q = inputs['q'] ?? 0;
          final v = inputs['v'] ?? 0;
          final b = inputs['b'] ?? 0;
          final theta = inputs['theta'] ?? 0;
          final rad = theta * math.pi / 180;
          final f = q.abs() * v * b * math.sin(rad);
          return PhysicsResult(
            value: f,
            symbol: 'F',
            unit: 'N',
            formulaUsed: 'F = |q| · v · B · sin(θ)',
            steps: [
              '1. sin($theta°) = ${math.sin(rad).toStringAsFixed(4)}',
              '2. F = |$q| · $v · $b · ${math.sin(rad).toStringAsFixed(4)}',
              '3. Fuerza magnética: ${f.toStringAsExponential(4)} N',
            ],
          );
        },
      },
      {
        'id': 'capacitor_energy',
        'category': PhysicsCategory.electricidadMagnetismo,
        'title': 'Energía Almacenada en un Capacitor',
        'formula': 'U = 0.5 * C * V²',
        'resultSymbol': 'U',
        'resultUnit': 'J',
        'params': [
          PhysicsParam(id: 'c', name: 'Capacitancia', symbol: 'C', unit: 'F', defaultValue: 10e-6),
          PhysicsParam(id: 'v', name: 'Voltaje', symbol: 'V', unit: 'V', defaultValue: 50),
        ],
        'calculate': (Map<String, double> inputs) {
          final c = inputs['c'] ?? 0;
          final v = inputs['v'] ?? 0;
          final u = 0.5 * c * v * v;
          return PhysicsResult(
            value: u,
            symbol: 'U',
            unit: 'J',
            formulaUsed: 'U = ½ · C · V²',
            steps: [
              '1. V² = ($v)² = ${v * v}',
              '2. U = 0.5 · $c · ${v * v}',
              '3. Energía almacenada: ${u.toStringAsFixed(6)} Joules',
            ],
          );
        },
      },
    ];
  }
}
