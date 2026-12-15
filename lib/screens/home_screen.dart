import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'products_screen.dart';
import 'solar_calculator_screen.dart';
import 'compare_screen.dart';
import 'cost_estimation_screen.dart';
import 'saved_plans_screen.dart';
import 'profile_screen.dart';

// ---------------- Colour schemes ----------------
class SolarPalette {
  final String name;
  final IconData icon;
  final bool dark;
  final Color primary, deep, accent, bg, surface, text, sub, border;
  final List<Color> hero;
  final List<List<Color>> services;

  const SolarPalette({
    required this.name,
    required this.icon,
    required this.dark,
    required this.primary,
    required this.deep,
    required this.accent,
    required this.bg,
    required this.surface,
    required this.text,
    required this.sub,
    required this.border,
    required this.hero,
    required this.services,
  });
}

const List<SolarPalette> palettes = [
  SolarPalette(
    name: 'Emerald',
    icon: Icons.eco_rounded,
    dark: false,
    primary: Color(0xFF087F5B),
    deep: Color(0xFF064E3B),
    accent: Color(0xFFF4B942),
    bg: Color(0xFFF4F8F5),
    surface: Colors.white,
    text: Color(0xFF064E3B),
    sub: Color(0xFF6B7280),
    border: Color(0xFFE3ECE6),
    hero: [Color(0xFF0FA37A), Color(0xFF064E3B)],
    services: [
      [Color(0xFF0FA37A), Color(0xFF064E3B)],
      [Color(0xFFF4B942), Color(0xFFD9820F)],
      [Color(0xFF4FA3D6), Color(0xFF256A9A)],
      [Color(0xFFA582CF), Color(0xFF6A45A0)],
      [Color(0xFF2FBF8F), Color(0xFF087F5B)],
    ],
  ),
  SolarPalette(
    name: 'Sunset',
    icon: Icons.wb_twilight_rounded,
    dark: false,
    primary: Color(0xFFFF6B35),
    deep: Color(0xFF3B1F5C),
    accent: Color(0xFFFFD166),
    bg: Color(0xFFFFF6EE),
    surface: Colors.white,
    text: Color(0xFF2D1B45),
    sub: Color(0xFF7A6A8A),
    border: Color(0xFFF3E1D3),
    hero: [Color(0xFFFF7B3A), Color(0xFF7B2CBF)],
    services: [
      [Color(0xFFFF8A4C), Color(0xFFE5383B)],
      [Color(0xFFFFC145), Color(0xFFF08A24)],
      [Color(0xFFB15CDB), Color(0xFF5A189A)],
      [Color(0xFFF72585), Color(0xFFB5179E)],
      [Color(0xFFFF9E7A), Color(0xFFD9480F)],
    ],
  ),
  SolarPalette(
    name: 'Ocean',
    icon: Icons.water_drop_rounded,
    dark: false,
    primary: Color(0xFF0077B6),
    deep: Color(0xFF03256C),
    accent: Color(0xFF48CAE4),
    bg: Color(0xFFEEF6FB),
    surface: Colors.white,
    text: Color(0xFF03256C),
    sub: Color(0xFF64748B),
    border: Color(0xFFD9E7F1),
    hero: [Color(0xFF0096C7), Color(0xFF023E8A)],
    services: [
      [Color(0xFF00B4D8), Color(0xFF0077B6)],
      [Color(0xFF48CAE4), Color(0xFF0096C7)],
      [Color(0xFF5E60CE), Color(0xFF3A0CA3)],
      [Color(0xFF4EA8DE), Color(0xFF1D4E89)],
      [Color(0xFF2EC4B6), Color(0xFF0B7A75)],
    ],
  ),
  SolarPalette(
    name: 'Midnight',
    icon: Icons.nightlight_round,
    dark: true,
    primary: Color(0xFF22D3A5),
    deep: Color(0xFF0B1020),
    accent: Color(0xFFFBBF24),
    bg: Color(0xFF0B1020),
    surface: Color(0xFF151B30),
    text: Color(0xFFF1F5F9),
    sub: Color(0xFF94A3B8),
    border: Color(0xFF232B47),
    hero: [Color(0xFF6D4AFF), Color(0xFF1E1B4B)],
    services: [
      [Color(0xFF6D4AFF), Color(0xFF3B2BB5)],
      [Color(0xFFF59E0B), Color(0xFFB45309)],
      [Color(0xFF06B6D4), Color(0xFF0E7490)],
      [Color(0xFFEC4899), Color(0xFF9D174D)],
      [Color(0xFF10B981), Color(0xFF047857)],
    ],
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int selectedIndex = 0;
  int paletteIndex = 0;

  SolarPalette get p => palettes[paletteIndex];

  late final AnimationController _enter;
  late final AnimationController _spin;
  late final AnimationController _pulse;
  late final AnimationController _shine;
  late final PageController _tipController;
  Timer? _tipTimer;
  int _tipIndex = 0;

  final List<Map<String, dynamic>> tips = [
    {
      'icon': Icons.wb_sunny_rounded,
      'title': 'Best Panel Direction',
      'text': 'Panels facing south with ~30° tilt work best in Pakistan.',
    },
    {
      'icon': Icons.cleaning_services_rounded,
      'title': 'Keep Panels Clean',
      'text': 'Dust can cut output by 15–25%. Clean them every few weeks.',
    },
    {
      'icon': Icons.battery_charging_full_rounded,
      'title': 'Size Your Battery Right',
      'text': 'Use the calculator to match battery size with your load.',
    },
  ];

  // ---------- Lifecycle ----------
  @override
  void initState() {
    super.initState();

    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _shine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    )..repeat();

    _tipController = PageController(viewportFraction: 0.88);

    _tipTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_tipController.hasClients) return;
      final next = (_tipIndex + 1) % tips.length;
      _tipController.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _tipController.dispose();
    _enter.dispose();
    _spin.dispose();
    _pulse.dispose();
    _shine.dispose();
    super.dispose();
  }

  // ---------- Same logic as before ----------
  Future<void> openScreen(Widget screen) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondary) => screen,
        transitionsBuilder: (context, animation, secondary, child) {
          final curved =
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (mounted) setState(() => selectedIndex = 0);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.dark ? p.surface : p.deep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // ---------- Theme picker (FIXED: no overflow, all cards tappable) ----------
  void openThemePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, // sheet ko zyada height milti hai
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(28),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose Colour Scheme',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pick the look you like best',
                  style: TextStyle(fontSize: 12, color: p.sub),
                ),
                const SizedBox(height: 16),

                // Scrollable list -> overflow nahi hoga
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: List.generate(palettes.length, (i) {
                        final pal = palettes[i];
                        final active = i == paletteIndex;
                        return Pressable(
                          onTap: () {
                            setState(() => paletteIndex = i);
                            Navigator.pop(sheetContext);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: active
                                  ? pal.primary.withValues(alpha: 0.10)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: active ? pal.primary : p.border,
                                width: active ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: pal.hero,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(pal.icon, color: Colors.white),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    pal.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: pal.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: pal.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                if (active) ...[
                                  const SizedBox(width: 10),
                                  Icon(Icons.check_circle_rounded,
                                      color: pal.primary, size: 22),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- Animation helpers ----------
  // Fade + slide up
  Widget reveal(int index, Widget child) {
    final start = (index * 0.06).clamp(0.0, 0.6);
    final end = (start + 0.35).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _enter,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  // Fade + bouncy pop (cards ke liye)
  Widget popIn(double begin, Widget child) {
    final start = begin.clamp(0.0, 0.75);
    final end = (start + 0.3).clamp(0.0, 1.0);
    final fade = CurvedAnimation(
      parent: _enter,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
    final pop = CurvedAnimation(
      parent: _enter,
      curve: Interval(start, end, curve: Curves.easeOutBack),
    );
    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.82, end: 1.0).animate(pop),
        child: child,
      ),
    );
  }

  String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning ☀️';
    if (h < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }

  // ---------- UI helpers ----------
  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: p.surface,
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: p.border),
      boxShadow: [
        BoxShadow(
          color: (p.dark ? Colors.black : p.deep).withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  Widget iconBubble(IconData icon, Color color, {double size = 22}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }

  Widget buildSectionTitle(String title, String subtitle, {Widget? trailing}) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 36,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [p.accent, p.primary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 11, color: p.sub)),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget buildBenefit(IconData icon, String title, String description) {
    return Row(
      children: [
        iconBubble(icon, p.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(fontSize: 11, height: 1.4, color: p.sub),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Floating sparkle dot (hero ke liye)
  Widget floatDot(
      {required double left,
      required double top,
      required double size,
      required double phase}) {
    return Positioned(
      left: left,
      top: top,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final dy = math.sin((_pulse.value + phase) * math.pi) * 8;
          return Transform.translate(
            offset: Offset(0, dy),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------- Hero ----------
  Widget buildHeroCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: p.hero,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: p.hero.first.withValues(alpha: 0.45),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -50,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.9, end: 1.18).animate(
                  CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                ),
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.accent.withValues(alpha: 0.20),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -60,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            floatDot(left: 170, top: 90, size: 6, phase: 0.0),
            floatDot(left: 230, top: 140, size: 4, phase: 0.4),
            floatDot(left: 120, top: 40, size: 5, phase: 0.8),
            // Shine sweep
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _shine,
                  builder: (context, _) {
                    final t = _shine.value;
                    return Transform.translate(
                      offset: Offset((t * 2 - 1) * 420, 0),
                      child: Transform.rotate(
                        angle: -0.5,
                        child: Container(
                          width: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(alpha: 0.10),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 20,
              child: RotationTransition(
                turns: _spin,
                child: Icon(Icons.wb_sunny_rounded, color: p.accent, size: 66),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt_rounded, color: p.accent, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          'SMART SOLAR SOLUTIONS',
                          style: TextStyle(
                            color: p.accent,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Power Your Home\nWith Solar Energy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Calculate your energy needs and find the right solar solution.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Pressable(
                        onTap: () => openScreen(const CalculatorScreen()),
                        child: AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, child) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 13),
                              decoration: BoxDecoration(
                                color: p.accent,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.accent.withValues(
                                        alpha: 0.30 + _pulse.value * 0.30),
                                    blurRadius: 10 + _pulse.value * 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: child,
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Calculate Now',
                                style: TextStyle(
                                  color: p.dark ? Colors.black : p.deep,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(Icons.arrow_forward,
                                  size: 15,
                                  color: p.dark ? Colors.black : p.deep),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Pressable(
                        onTap: () => openScreen(const CostEstimationScreen()),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 13),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            border: Border.all(color: Colors.white38),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'Estimate Cost',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Quick chips ----------
  Widget buildQuickChips() {
    final chips = <List<dynamic>>[
      [Icons.calculate_outlined, 'Calculator', 0,
          () => openScreen(const CalculatorScreen())],
      [Icons.solar_power, 'Products', 1,
          () => openScreen(const ProductsScreen())],
      [Icons.compare_arrows, 'Compare', 2,
          () => openScreen(const CompareScreen())],
      [Icons.currency_rupee, 'Cost', 3,
          () => openScreen(const CostEstimationScreen())],
      [Icons.bookmark_outline, 'Saved', 4,
          () => openScreen(SavedPlansScreen(palette: p))],
    ];

    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: chips.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final c = chips[i];
          final color = p.services[c[2] as int].first;
          return popIn(
            0.15 + i * 0.06,
            Pressable(
              onTap: c[3] as VoidCallback,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withValues(alpha: 0.6)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(c[0] as IconData,
                          color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      c[1] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------- Animated counters ----------
  Widget buildCounter(
    IconData icon,
    String label,
    double value,
    String suffix,
    Color color, {
    int decimals = 0,
    double progress = 0.6,
    double delay = 0.3,
  }) {
    return Expanded(
      child: popIn(
        delay,
        Container(
          padding: const EdgeInsets.all(12),
          decoration: cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              iconBubble(icon, color, size: 18),
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value),
                duration: const Duration(milliseconds: 1800),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${v.toStringAsFixed(decimals)}$suffix',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, height: 1.3, color: p.sub),
              ),
              const SizedBox(height: 10),
              // Animated progress bar
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 1800),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 5,
                      backgroundColor: color.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Bento cards ----------
  Widget bentoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> colors,
    required VoidCallback onTap,
    bool big = false,
    double delay = 0.4,
  }) {
    return popIn(
      delay,
      Pressable(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
            boxShadow: [
              BoxShadow(
                color: colors.last.withValues(alpha: 0.38),
                blurRadius: 20,
                offset: const Offset(0, 11),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Glossy top-left highlight
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.22),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.center,
                        ),
                      ),
                    ),
                  ),
                ),
                // Soft circle
                Positioned(
                  left: -30,
                  top: -30,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                // Floating watermark icon
                Positioned(
                  right: -20,
                  bottom: -20,
                  child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) {
                      final dy = (_pulse.value - 0.5) * 10;
                      final rot = (_pulse.value - 0.5) * 0.12;
                      return Transform.translate(
                        offset: Offset(0, dy),
                        child: Transform.rotate(angle: rot, child: child),
                      );
                    },
                    child: Icon(
                      icon,
                      size: big ? 124 : 78,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(big ? 18 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25)),
                            ),
                            child: Icon(icon,
                                color: Colors.white, size: big ? 24 : 20),
                          ),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_outward_rounded,
                                color: Colors.white, size: 14),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: big ? 21 : 14,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBento() {
    final s = p.services;
    return Column(
      children: [
        SizedBox(
          height: 250,
          child: Row(
            children: [
              Expanded(
                flex: 11,
                child: bentoCard(
                  big: true,
                  delay: 0.42,
                  icon: Icons.calculate_outlined,
                  title: 'Solar\nCalculator',
                  subtitle: 'Calculate energy',
                  colors: s[0],
                  onTap: () => openScreen(const CalculatorScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 10,
                child: Column(
                  children: [
                    Expanded(
                      child: bentoCard(
                        delay: 0.48,
                        icon: Icons.solar_power,
                        title: 'Solar Products',
                        subtitle: 'Explore panels',
                        colors: s[1],
                        onTap: () => openScreen(const ProductsScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: bentoCard(
                        delay: 0.54,
                        icon: Icons.compare_arrows,
                        title: 'Compare Products',
                        subtitle: 'Compare items',
                        colors: s[2],
                        onTap: () => openScreen(const CompareScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 124,
          child: Row(
            children: [
              Expanded(
                child: bentoCard(
                  delay: 0.60,
                  icon: Icons.currency_rupee,
                  title: 'Cost Estimation',
                  subtitle: 'Estimate cost',
                  colors: s[3],
                  onTap: () => openScreen(const CostEstimationScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: bentoCard(
                  delay: 0.66,
                  icon: Icons.bookmark_outline,
                  title: 'Saved Plans',
                  subtitle: 'View saved plans',
                  colors: s[4],
                  onTap: () => openScreen(SavedPlansScreen(palette: p)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        popIn(
          0.72,
          Pressable(
            onTap: () => openScreen(const ProfileScreen()),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: cardDecoration(),
              child: Row(
                children: [
                  iconBubble(Icons.person_outline, p.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Profile',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: p.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text('Manage account',
                            style: TextStyle(fontSize: 11, color: p.sub)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: p.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.chevron_right_rounded,
                        color: p.primary, size: 18),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Tips carousel ----------
  Widget buildTips() {
    return Column(
      children: [
        SizedBox(
          height: 124,
          child: PageView.builder(
            controller: _tipController,
            itemCount: tips.length,
            onPageChanged: (i) => setState(() => _tipIndex = i),
            itemBuilder: (context, i) {
              final tip = tips[i];
              final colors = p.services[(i + 1) % p.services.length];
              return AnimatedPadding(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.only(
                  right: 10,
                  top: i == _tipIndex ? 0 : 10,
                  bottom: i == _tipIndex ? 0 : 10,
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: colors.last.withValues(alpha: 0.30),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 0.94 + _pulse.value * 0.12,
                            child: child,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(tip['icon'] as IconData,
                              color: Colors.white, size: 26),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tip['title'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              tip['text'] as String,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(tips.length, (i) {
            final active = i == _tipIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: active ? 22 : 6,
              decoration: BoxDecoration(
                color: active ? p.primary : p.border,
                borderRadius: BorderRadius.circular(6),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ---------- Bottom nav ----------
  Widget buildNavItem(
      int index, IconData icon, IconData activeIcon, String label) {
    final selected = selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() => selectedIndex = index);
        if (index == 0) {
          return;
        } else if (index == 1) {
          openScreen(const ProductsScreen());
        } else if (index == 2) {
          openScreen(SavedPlansScreen(palette: p));
        } else if (index == 3) {
          openScreen(const ProfileScreen());
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 16 : 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(colors: [p.primary, p.hero.last])
              : null,
          borderRadius: BorderRadius.circular(22),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: p.primary.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: selected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: Icon(
                selected ? activeIcon : icon,
                color: selected ? Colors.white : p.sub,
                size: 22,
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: selected
                  ? Padding(
                      padding: const EdgeInsets.only(left: 7),
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final userName =
        user?.userMetadata?['full_name']?.toString() ??
        user?.email?.split('@').first ??
        'User';

    final initial =
        userName.trim().isNotEmpty ? userName.trim()[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: p.bg,
      extendBody: true,

      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.primary, p.hero.last]),
                borderRadius: BorderRadius.circular(13),
                boxShadow: [
                  BoxShadow(
                    color: p.primary.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child:
                  const Icon(Icons.solar_power, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 10),
            Text(
              'Solar Advisor',
              style: TextStyle(
                color: p.text,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          Pressable(
            onTap: openThemePicker,
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.border),
              ),
              child: Icon(Icons.palette_outlined, color: p.text, size: 22),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Pressable(
              onTap: () => showMessage('Notifications coming soon!'),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border),
                ),
                child: Stack(
                  children: [
                    Icon(Icons.notifications_none, color: p.text, size: 22),
                    Positioned(
                      right: 2,
                      top: 2,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.7, end: 1.2).animate(
                          CurvedAnimation(
                              parent: _pulse, curve: Curves.easeInOut),
                        ),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: p.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              reveal(
                0,
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(greeting(),
                              style: TextStyle(fontSize: 12, color: p.sub)),
                          const SizedBox(height: 3),
                          Text(
                            userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Make smarter decisions for your solar energy needs.',
                            style: TextStyle(fontSize: 12, color: p.sub),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Pressable(
                      onTap: () => openScreen(const ProfileScreen()),
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient:
                              LinearGradient(colors: [p.accent, p.primary]),
                        ),
                        child: CircleAvatar(
                          radius: 23,
                          backgroundColor: p.primary,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              reveal(1, buildHeroCard()),

              const SizedBox(height: 18),
              buildQuickChips(),

              const SizedBox(height: 28),
              reveal(
                4,
                buildSectionTitle(
                    'Solar At A Glance', 'Quick facts to get you started'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  buildCounter(Icons.wb_sunny_outlined,
                      'Avg sun hours\nper day', 6.5, 'h', p.accent,
                      decimals: 1, progress: 0.65, delay: 0.26),
                  const SizedBox(width: 10),
                  buildCounter(Icons.savings_outlined, 'Bill savings\nup to',
                      70, '%', p.primary,
                      progress: 0.70, delay: 0.32),
                  const SizedBox(width: 10),
                  buildCounter(Icons.verified_outlined, 'Panel lifespan\nyears',
                      25, '+', p.services[2].first,
                      progress: 0.80, delay: 0.38),
                ],
              ),

              const SizedBox(height: 28),
              reveal(
                6,
                buildSectionTitle(
                    'Explore Services', 'Everything you need in one place'),
              ),
              const SizedBox(height: 12),
              buildBento(),

              const SizedBox(height: 28),
              reveal(
                9,
                buildSectionTitle(
                    'Smart Tips', 'Get more from your solar system'),
              ),
              const SizedBox(height: 12),
              reveal(10, buildTips()),

              const SizedBox(height: 28),
              reveal(
                11,
                buildSectionTitle(
                    'Why Go Solar?', 'Save money and power your future'),
              ),
              const SizedBox(height: 12),
              reveal(
                12,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: cardDecoration(),
                  child: Column(
                    children: [
                      buildBenefit(
                        Icons.savings_outlined,
                        'Lower Electricity Bills',
                        'Cut your monthly bill by generating your own power.',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: p.border),
                      ),
                      buildBenefit(
                        Icons.eco_outlined,
                        'Clean & Eco-Friendly',
                        'Reduce your carbon footprint with renewable energy.',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: p.border),
                      ),
                      buildBenefit(
                        Icons.bolt_outlined,
                        'Reliable Backup Power',
                        'Stay powered even during load shedding.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // Floating pill navigation
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: p.border),
            boxShadow: [
              BoxShadow(
                color: (p.dark ? Colors.black : p.deep).withValues(alpha: 0.22),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              buildNavItem(0, Icons.home_outlined, Icons.home, 'Home'),
              buildNavItem(1, Icons.shopping_bag_outlined, Icons.shopping_bag,
                  'Products'),
              buildNavItem(2, Icons.bookmark_border, Icons.bookmark, 'Saved'),
              buildNavItem(3, Icons.person_outline, Icons.person, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Press (scale) animation wrapper ----------
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const Pressable({super.key, required this.child, required this.onTap});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => down = true),
      onTapCancel: () => setState(() => down = false),
      onTapUp: (_) => setState(() => down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: down ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}