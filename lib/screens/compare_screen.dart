import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import 'home_screen.dart';
import 'products_screen.dart' show currentSolarPalette;

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen>
    with TickerProviderStateMixin {
  // Home screen ka selected colour scheme automatically
  late final SolarPalette p = currentSolarPalette();

  late final AnimationController _enter;
  late final AnimationController _pulse;
  late final AnimationController _spin;

  final List<Map<String, String>> products = [
    {
      'name': 'LONGi Solar Panel',
      'category': 'Panel',
      'brand': 'LONGi',
      'capacity': '550 W',
      'price': 'Price to be updated',
    },
    {
      'name': 'Jinko Solar Panel',
      'category': 'Panel',
      'brand': 'Jinko Solar',
      'capacity': '550 W',
      'price': 'Price to be updated',
    },
    {
      'name': 'Growatt Inverter',
      'category': 'Inverter',
      'brand': 'Growatt',
      'capacity': '5 kW',
      'price': 'Price to be updated',
    },
    {
      'name': 'Huawei Inverter',
      'category': 'Inverter',
      'brand': 'Huawei',
      'capacity': '5 kW',
      'price': 'Price to be updated',
    },
    {
      'name': 'Pylontech Battery',
      'category': 'Battery',
      'brand': 'Pylontech',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
    },
    {
      'name': 'Dyness Battery',
      'category': 'Battery',
      'brand': 'Dyness',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
    },
  ];

  String firstProductName = 'LONGi Solar Panel';
  String secondProductName = 'Jinko Solar Panel';

  @override
  void initState() {
    super.initState();

    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        saveComparison();
      }
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    _pulse.dispose();
    _spin.dispose();
    super.dispose();
  }

  // ---------- Logic (unchanged) ----------
  Map<String, String> get firstProduct {
    return products.firstWhere(
      (product) => product['name'] == firstProductName,
    );
  }

  Map<String, String> get secondProduct {
    return products.firstWhere(
      (product) => product['name'] == secondProductName,
    );
  }

  void saveComparison() {
    context.read<UserProvider>().setCompareProducts(
      firstProduct,
      secondProduct,
    );
  }

  // ---------- Category helpers ----------
  IconData categoryIcon(String? c) {
    switch (c) {
      case 'Panel':
        return Icons.solar_power;
      case 'Inverter':
        return Icons.electrical_services_rounded;
      case 'Battery':
        return Icons.battery_charging_full_rounded;
      default:
        return Icons.apps_rounded;
    }
  }

  List<Color> categoryColors(String? c) {
    switch (c) {
      case 'Panel':
        return p.services[1];
      case 'Inverter':
        return p.services[2];
      case 'Battery':
        return p.services[3];
      default:
        return p.services[0];
    }
  }

  // ---------- UI helpers ----------
  Widget reveal(int index, Widget child) {
    final start = (index * 0.09).clamp(0.0, 0.6);
    final end = (start + 0.4).clamp(0.0, 1.0);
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

  Widget roundedIconButton(IconData icon, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Icon(icon, color: p.text, size: 22),
      ),
    );
  }

  Widget buildSectionTitle(String title, String subtitle) {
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
      ],
    );
  }

  // ---------- Hero ----------
  Widget buildHero() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: p.hero,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: p.hero.first.withValues(alpha: 0.40),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -40,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.9, end: 1.15).animate(
                  CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                ),
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.accent.withValues(alpha: 0.20),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -50,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Positioned(
              right: 18,
              top: 18,
              child: RotationTransition(
                turns: _spin,
                child: Icon(Icons.wb_sunny_rounded, color: p.accent, size: 56),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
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
                        Icon(Icons.compare_arrows_rounded,
                            color: p.accent, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          'SIDE BY SIDE',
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
                  const SizedBox(height: 14),
                  const Text(
                    'Compare\nSolar Products',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pick any two products and see how they stack up.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Product selector ----------
  Widget productSelector({
    required String label,
    required String value,
    required Map<String, String> product,
    required ValueChanged<String?> onChanged,
  }) {
    final colors = categoryColors(product['category']);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: cardDecoration(),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Container(
              key: ValueKey('${label}_${product['name']}'),
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: colors.last.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(categoryIcon(product['category']),
                  color: Colors.white, size: 26),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: colors.first,
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: value,
                  isExpanded: true,
                  dropdownColor: p.surface,
                  borderRadius: BorderRadius.circular(18),
                  icon: Icon(Icons.keyboard_arrow_down_rounded,
                      color: p.primary),
                  style: TextStyle(
                    color: p.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  items: products.map((item) {
                    return DropdownMenuItem<String>(
                      value: item['name'],
                      child: Text(
                        item['name']!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.text,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget vsBadge() {
    return Center(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          return Transform.scale(
            scale: 0.95 + _pulse.value * 0.10,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p.primary, p.hero.last]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: p.primary.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Text(
            'VS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Comparison table ----------
  Widget productHeaderCell(String label, Map<String, String> product) {
    final colors = categoryColors(product['category']);

    return Expanded(
      flex: 3,
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Container(
              key: ValueKey('${label}_${product['name']}'),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: colors.last.withValues(alpha: 0.30),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(categoryIcon(product['category']),
                  color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: p.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget comparisonRow(
      IconData icon, String title, String first, String second) {
    Widget valueCell(String text) {
      return Expanded(
        flex: 3,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            text,
            key: ValueKey(text),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              fontWeight: FontWeight.w700,
              color: p.text,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                iconBubble(icon, p.primary, size: 15),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: p.sub,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          valueCell(first),
          valueCell(second),
        ],
      ),
    );
  }

  Widget rowDivider() {
    return Divider(height: 1, color: p.border);
  }

  Widget buildComparisonCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
      decoration: cardDecoration(),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    'Specification',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: p.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              productHeaderCell('Product 1', firstProduct),
              productHeaderCell('Product 2', secondProduct),
            ],
          ),
          const SizedBox(height: 12),
          rowDivider(),
          comparisonRow(Icons.label_outline_rounded, 'Name',
              firstProduct['name']!, secondProduct['name']!),
          rowDivider(),
          comparisonRow(Icons.category_outlined, 'Category',
              firstProduct['category']!, secondProduct['category']!),
          rowDivider(),
          comparisonRow(Icons.business_rounded, 'Brand',
              firstProduct['brand']!, secondProduct['brand']!),
          rowDivider(),
          comparisonRow(Icons.flash_on_rounded, 'Capacity',
              firstProduct['capacity']!, secondProduct['capacity']!),
          rowDivider(),
          comparisonRow(Icons.currency_rupee, 'Price', firstProduct['price']!,
              secondProduct['price']!),
        ],
      ),
    );
  }

  Widget buildNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: p.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Note: Product specifications and prices are sample catalogue data. Verify actual model specifications and market prices before making a purchase.',
              style: TextStyle(fontSize: 11.5, height: 1.5, color: p.sub),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            roundedIconButton(
                Icons.arrow_back_rounded, () => Navigator.pop(context)),
            const SizedBox(width: 12),
            Text(
              'Compare Products',
              style: TextStyle(
                color: p.text,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              reveal(0, buildHero()),
              const SizedBox(height: 26),
              reveal(
                1,
                buildSectionTitle('Select Products to Compare',
                    'Choose two products from the list'),
              ),
              const SizedBox(height: 14),
              reveal(
                2,
                productSelector(
                  label: 'First Product',
                  value: firstProductName,
                  product: firstProduct,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        firstProductName = value;
                      });
                      saveComparison();
                    }
                  },
                ),
              ),
              const SizedBox(height: 10),
              reveal(3, vsBadge()),
              const SizedBox(height: 10),
              reveal(
                4,
                productSelector(
                  label: 'Second Product',
                  value: secondProductName,
                  product: secondProduct,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        secondProductName = value;
                      });
                      saveComparison();
                    }
                  },
                ),
              ),
              const SizedBox(height: 28),
              reveal(
                5,
                buildSectionTitle(
                    'Comparison Results', 'See the differences at a glance'),
              ),
              const SizedBox(height: 14),
              reveal(6, buildComparisonCard()),
              const SizedBox(height: 16),
              reveal(7, buildNote()),
            ],
          ),
        ),
      ),
    );
  }
}