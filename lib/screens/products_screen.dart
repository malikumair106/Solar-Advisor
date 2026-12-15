import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import 'home_screen.dart';
import 'product_details_screen.dart';
import 'saved_products_screen.dart';

// ---------- Home screen se automatic colour scheme ----------
// Running HomeScreen ka selected palette utha leta hai (home file me koi change nahi).
SolarPalette currentSolarPalette() {
  try {
    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return palettes[0];

    int? found;
    void visit(Element e) {
      if (found != null) return;
      if (e is StatefulElement && e.widget is HomeScreen) {
        final dynamic s = e.state;
        found = s.paletteIndex as int;
        return;
      }
      e.visitChildren(visit);
    }

    root.visitChildren(visit);

    if (found != null && found! >= 0 && found! < palettes.length) {
      return palettes[found!];
    }
  } catch (_) {}
  return palettes[0];
}

// ---------- Shared helpers (details screen bhi use karti hai) ----------
IconData productIcon(String? category) {
  switch (category) {
    case 'Panels':
      return Icons.solar_power;
    case 'Inverters':
      return Icons.electrical_services_rounded;
    case 'Batteries':
      return Icons.battery_charging_full_rounded;
    default:
      return Icons.apps_rounded;
  }
}

// Index into palette.services
int productColorIndex(String? category) {
  switch (category) {
    case 'Panels':
      return 1;
    case 'Inverters':
      return 2;
    case 'Batteries':
      return 3;
    default:
      return 0;
  }
}

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen>
    with TickerProviderStateMixin {
  String selectedCategory = 'All';

  late final SolarPalette p = currentSolarPalette();

  late final AnimationController _enter;
  late final AnimationController _pulse;
  late final AnimationController _spin;

  final List<Map<String, String>> products = [
    {
      'name': 'LONGi Solar Panel',
      'category': 'Panels',
      'brand': 'LONGi',
      'capacity': '550 W',
      'price': 'Price to be updated',
      'description': 'High-capacity solar panel for residential systems.',
    },
    {
      'name': 'Jinko Solar Panel',
      'category': 'Panels',
      'brand': 'Jinko Solar',
      'capacity': '550 W',
      'price': 'Price to be updated',
      'description': 'Solar panel option for home installations.',
    },
    {
      'name': 'Growatt Inverter',
      'category': 'Inverters',
      'brand': 'Growatt',
      'capacity': '5 kW',
      'price': 'Price to be updated',
      'description': 'Converts solar DC power into AC electricity.',
    },
    {
      'name': 'Huawei Inverter',
      'category': 'Inverters',
      'brand': 'Huawei',
      'capacity': '5 kW',
      'price': 'Price to be updated',
      'description': 'Residential solar inverter option.',
    },
    {
      'name': 'Pylontech Battery',
      'category': 'Batteries',
      'brand': 'Pylontech',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
      'description': 'Battery storage option for backup power.',
    },
    {
      'name': 'Dyness Battery',
      'category': 'Batteries',
      'brand': 'Dyness',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
      'description': 'Energy storage option for solar systems.',
    },
  ];

  final List<List<dynamic>> categories = const [
    ['All', Icons.apps_rounded],
    ['Panels', Icons.solar_power],
    ['Inverters', Icons.electrical_services_rounded],
    ['Batteries', Icons.battery_charging_full_rounded],
  ];

  List<Map<String, String>> get filteredProducts {
    if (selectedCategory == 'All') return products;
    return products.where((x) => x['category'] == selectedCategory).toList();
  }

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _enter.dispose();
    _pulse.dispose();
    _spin.dispose();
    super.dispose();
  }

  // ---------- Helpers ----------
  Widget reveal(int index, Widget child) {
    final start = (index * 0.08).clamp(0.0, 0.6);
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
                        Icon(Icons.bolt_rounded, color: p.accent, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          '${filteredProducts.length} PRODUCTS',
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
                    'Explore\nSolar Products',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Panels, inverters and batteries for your home.',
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

  // ---------- Category chips ----------
  Widget buildCategoryChips() {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final name = categories[i][0] as String;
          final icon = categories[i][1] as IconData;
          final color = p.services[productColorIndex(name)].first;
          final selected = selectedCategory == name;

          return Pressable(
            onTap: () => setState(() => selectedCategory = name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(colors: p.services[productColorIndex(name)])
                    : null,
                color: selected ? null : p.surface,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.25)
                      : color.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: selected ? 0.35 : 0.14),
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
                      gradient: selected
                          ? null
                          : LinearGradient(
                              colors: [color, color.withValues(alpha: 0.6)]),
                      color: selected
                          ? Colors.white.withValues(alpha: 0.25)
                          : null,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Colors.white, size: 14),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : p.text,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------- Product card ----------
  Widget specChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: p.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProductCard(Map<String, String> product, int index) {
    final colors = p.services[productColorIndex(product['category'])];

    return TweenAnimationBuilder<double>(
      key: ValueKey('${product['name']}_$selectedCategory'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 90),
      curve: Curves.easeOutBack,
      builder: (context, v, child) {
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - v) * 26),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Pressable(
          onTap: () {
            context.read<UserProvider>().setSelectedProduct(product);
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 350),
                pageBuilder: (context, a, b) =>
                    ProductDetailsScreen(product: product),
                transitionsBuilder: (context, animation, b, child) {
                  final curved = CurvedAnimation(
                      parent: animation, curve: Curves.easeOutCubic);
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
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: colors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: colors.last.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Icon(productIcon(product['category']),
                          color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: colors.first.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              product['category']!.toUpperCase(),
                              style: TextStyle(
                                color: colors.first,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            product['name']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    specChip(Icons.business_rounded, product['brand']!,
                        colors.first),
                    specChip(Icons.flash_on_rounded, product['capacity']!,
                        p.accent),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  product['description']!,
                  style: TextStyle(fontSize: 12, height: 1.45, color: p.sub),
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: p.border),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product['price']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ),
                    Text(
                      'View details',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: p.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = filteredProducts;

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
              'Solar Products',
              style: TextStyle(
                color: p.text,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: roundedIconButton(Icons.bookmark_outline, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SavedProductsScreen(),
                ),
              );
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          children: [
            reveal(0, buildHero()),
            const SizedBox(height: 18),
            reveal(1, buildCategoryChips()),
            const SizedBox(height: 22),
            reveal(
              2,
              Row(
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
                          selectedCategory == 'All'
                              ? 'All Products'
                              : selectedCategory,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: p.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${list.length} items available',
                          style: TextStyle(fontSize: 11, color: p.sub),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...List.generate(list.length, (i) => buildProductCard(list[i], i)),
          ],
        ),
      ),
    );
  }
}