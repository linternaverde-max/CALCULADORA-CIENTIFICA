import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/calculator_state.dart';
import '../utils/app_config.dart';
import '../utils/theme_manager.dart';
import 'scientific_screen.dart';
import 'matrix_screen.dart';
import 'financial_screen.dart';
import 'physics_screen.dart';
import 'grapher_screen.dart';
import 'history_screen.dart';
import 'manual_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final CalculatorState _state = CalculatorState();
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedDesktopRightPanel = 0; // 0 para Historial, 1 para Manual
  int _selectedDesktopTool = 0;

  final List<Map<String, dynamic>> _layers = [
    {
      'title': 'Capa 1: Científica',
      'shortTitle': 'Científica',
      'icon': Icons.calculate,
      'color': const Color(0xFFC084FC),
      'desc': 'Trigonométrica, Logaritmos, Factorial, Hiperbólicas',
    },
    {
      'title': 'Capa 2: Matricial & Vectorial',
      'shortTitle': 'Matricial',
      'icon': Icons.grid_on,
      'color': const Color(0xFFFB923C),
      'desc': 'Matrices hasta 4x4, Inversa, Rango y Vectores 2D/3D',
    },
    {
      'title': 'Capa 3: Financiera & Negocios',
      'shortTitle': 'Financiera',
      'icon': Icons.attach_money,
      'color': Colors.greenAccent,
      'desc': 'TVM, Interés, ROI, Punto Equilibrio, Amortización, VAN/TIR',
    },
    {
      'title': 'Capa 4: Ciencia Física',
      'shortTitle': 'Física',
      'icon': Icons.science,
      'color': Colors.cyanAccent,
      'desc': 'Mecánica, MRUA, Leyes de Newton, Ley de Ohm, Coulomb',
    },
    {
      'title': 'Capa 5: Graficadora 4D',
      'shortTitle': 'Graficadora',
      'icon': Icons.show_chart,
      'color': Colors.pinkAccent,
      'desc': 'Plano Cartesiano en los 4 cuadrantes con análisis de raíces',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);

    _tabController.addListener(() {
      if (_tabController.index != _state.activeLayer) {
        _state.setActiveLayer(_tabController.index);
      }
    });

    _state.addListener(() {
      if (_tabController.index != _state.activeLayer) {
        _tabController.animateTo(_state.activeLayer);
      }
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showLayerManualModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF0F0C1B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: ManualScreen(initialLayerIndex: _state.activeLayer),
            ),
          ),
        );
      },
    );
  }

  void _showLayerSelectorModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF0F0C1B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Seleccionar Capa de la Calculadora',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: primaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(_layers.length, (idx) {
                    final layer = _layers[idx];
                    final isSelected = _state.activeLayer == idx;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: InkWell(
                        onTap: () {
                          _state.setActiveLayer(idx);
                          Navigator.of(context).pop();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (layer['color'] as Color).withValues(alpha: 0.15)
                                : (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03)),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? (layer['color'] as Color).withValues(alpha: 0.5)
                                  : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06)),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(layer['icon'] as IconData, color: layer['color'] as Color, size: 22),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      layer['title'] as String,
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? (layer['color'] as Color) : primaryText,
                                      ),
                                    ),
                                    Text(
                                      layer['desc'] as String,
                                      style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        color: isDark ? Colors.white38 : Colors.black45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_circle, color: layer['color'] as Color, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context),
      body: Stack(
        children: [
          _buildBackgroundGradient(),
          _buildBackgroundGlows(context),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 1000) {
                          return _buildDesktopLayout();
                        } else {
                          return _buildMobileLayout();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundGradient() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark 
              ? [const Color(0xFF0F0C1B), const Color(0xFF07050E)]
              : [const Color(0xFFF3F0FA), const Color(0xFFE5E7EB)],
        ),
      ),
    );
  }

  Widget _buildBackgroundGlows(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Stack(
      children: [
        Positioned(
          top: -100,
          left: -100,
          child: Container(
            width: size.width * 0.45,
            height: size.width * 0.45,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.18 : 0.12),
                  const Color(0xFF7C3AED).withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -150,
          right: -150,
          child: Container(
            width: size.width * 0.5,
            height: size.width * 0.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF4F46E5).withValues(alpha: isDark ? 0.22 : 0.12),
                  const Color(0xFF4F46E5).withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F0C1B);
    final currentLayer = _layers[_state.activeLayer];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: () => _scaffoldKey.currentState?.openDrawer(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08),
                  ),
                ),
                child: Icon(Icons.menu, color: primaryText, size: 20),
              ),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Calculadora ',
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                        color: primaryText,
                      ),
                    ),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFC084FC), Color(0xFF6366F1)],
                      ).createShader(bounds),
                      child: Text(
                        'Multicapa 5D',
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () {
                      if (MediaQuery.of(context).size.width >= 1000) {
                        setState(() => _selectedDesktopRightPanel = 1);
                      } else {
                        _showLayerManualModal();
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.menu_book, color: Color(0xFFC084FC), size: 16),
                          const SizedBox(width: 6),
                          Text(
                            '📖 Manual',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _showLayerSelectorModal,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: (currentLayer['color'] as Color).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: (currentLayer['color'] as Color).withValues(alpha: 0.4), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: (currentLayer['color'] as Color).withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(currentLayer['icon'] as IconData, color: currentLayer['color'] as Color, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            currentLayer['title'] as String,
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: currentLayer['color'] as Color,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.unfold_more, color: currentLayer['color'] as Color, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: [
              _buildTabBarHeader(),
              const SizedBox(height: 12),
              Expanded(
                child: _buildActiveLayerScreen(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildRightPanelTabHeader(),
              const SizedBox(height: 12),
              Expanded(
                child: _selectedDesktopRightPanel == 0
                    ? HistoryScreen(
                        state: _state,
                        onTabChangeRequested: (type) {
                          if (type == 'sci') _state.setActiveLayer(0);
                          else if (type == 'matrix' || type == 'vector') _state.setActiveLayer(1);
                          else if (type == 'financial' || type == 'business' || type == 'accounting') _state.setActiveLayer(2);
                          else if (type == 'physics') _state.setActiveLayer(3);
                          else if (type == 'grapher' || type == 'graph') _state.setActiveLayer(4);
                        },
                      )
                    : ManualScreen(initialLayerIndex: _state.activeLayer),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        _buildTabBarHeader(),
        const SizedBox(height: 12),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              ScientificScreen(state: _state),
              MatrixScreen(state: _state),
              FinancialScreen(state: _state),
              PhysicsScreen(state: _state),
              GrapherScreen(state: _state),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabBarHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06)),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicator: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08)),
        ),
        labelColor: const Color(0xFFC084FC),
        unselectedLabelColor: secondaryText,
        labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12),
        tabs: _layers.map((l) {
          return Tab(
            child: Row(
              children: [
                Icon(l['icon'] as IconData, size: 16),
                const SizedBox(width: 6),
                Text(l['shortTitle'] as String),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActiveLayerScreen() {
    switch (_state.activeLayer) {
      case 0: return ScientificScreen(state: _state);
      case 1: return MatrixScreen(state: _state);
      case 2: return FinancialScreen(state: _state);
      case 3: return PhysicsScreen(state: _state);
      case 4: return GrapherScreen(state: _state);
      default: return ScientificScreen(state: _state);
    }
  }

  Widget _buildRightPanelTabHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? Colors.white60 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedDesktopRightPanel = 0),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedDesktopRightPanel == 0
                      ? (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05))
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Historial',
                  style: GoogleFonts.outfit(
                    fontWeight: _selectedDesktopRightPanel == 0 ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                    color: _selectedDesktopRightPanel == 0 ? const Color(0xFFC084FC) : secondaryText,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedDesktopRightPanel = 1),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedDesktopRightPanel == 1
                      ? (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05))
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Manual',
                  style: GoogleFonts.outfit(
                    fontWeight: _selectedDesktopRightPanel == 1 ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                    color: _selectedDesktopRightPanel == 1 ? const Color(0xFFC084FC) : secondaryText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeManager = ThemeManager();

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0F0C1B) : const Color(0xFFF3F4F6),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFC084FC), Color(0xFF6366F1)],
                      ).createShader(bounds),
                      child: Text(
                        'Suite Multicapa 5D',
                        style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Selecciona la herramienta deseada', style: GoogleFonts.outfit(fontSize: 12, color: isDark ? Colors.white38 : Colors.black45)),
                  ],
                ),
              ),
              Divider(height: 1, color: isDark ? Colors.white10 : Colors.black12),
              ...List.generate(_layers.length, (idx) {
                final layer = _layers[idx];
                final isSelected = _state.activeLayer == idx;
                return ListTile(
                  leading: Icon(layer['icon'] as IconData, color: layer['color'] as Color),
                  title: Text(layer['title'] as String, style: GoogleFonts.outfit(fontSize: 14, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? layer['color'] as Color : (isDark ? Colors.white : Colors.black87))),
                  onTap: () {
                    _state.setActiveLayer(idx);
                    Navigator.of(context).pop();
                  },
                );
              }),
              const SizedBox(height: 12),
              Divider(height: 1, color: isDark ? Colors.white10 : Colors.black12),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.brightness_6, color: Color(0xFFC084FC)),
                title: Text('Alternar Tema', style: GoogleFonts.outfit(fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
                onTap: () {
                  themeManager.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
                },
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Calculadora Científica Potente 5D\nVersión 2.0.0',
                  style: GoogleFonts.outfit(fontSize: 11, color: isDark ? Colors.white24 : Colors.black38),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
