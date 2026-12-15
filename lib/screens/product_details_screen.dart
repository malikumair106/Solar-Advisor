import 'package:material_ui/material_ui.dart';

import '../database/hive_database.dart';
import 'home_screen.dart';
import 'products_screen.dart'
    show productIcon, productColorIndex, currentSolarPalette;

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, String> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with TickerProviderStateMixin {
  final HiveDatabase database = HiveDatabase();

  bool isSaved = false;
  bool isLoading = true;

  late final SolarPalette p = currentSolarPalette();
  List<Color> get colors =>
      p.services[productColorIndex(widget.product['category'])];

  late final AnimationController _enter;
  late final AnimationController _pulse;
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
    checkSavedStatus();
  }

  @override
  void dispose() {
    _enter.dispose();
    _pulse.dispose();
    _spin.dispose();
    super.dispose();
  }

  void checkSavedStatus() {
    isSaved = database.isProductSaved(widget.product);
    isLoading = false;
  }

  Future<void> toggleSaveProduct() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      if (isSaved) {
        await database.deleteSavedProduct(widget.product);
        isSaved = false;
      } else {
        await database.addSavedProduct(widget.product);
        isSaved = true;
      }

      if (!mounted) return;
      showMessage(
        isSaved
            ? 'Product saved successfully!'
            : 'Product removed from saved products.',
      );
    } catch (e) {
      if (!mounted) return;
      showMessage('Something went wrong: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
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

  // ---------- Helpers ----------
  Widget reveal(int index, Widget child) {
    final start = (index * 0.10).clamp(0.0, 0.6);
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

  Widget roundedIconButton(IconData icon, VoidCallback onTap,
      {Color? iconColor}) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Icon(icon, color: iconColor ?? p.text, size: 22),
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
      height: 230,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.45),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          children: [
            Positioned.fill(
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
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: 14,
              bottom: 10,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) {
                  final dy = (_pulse.value - 0.5) * 12;
                  final rot = (_pulse.value - 0.5) * 0.12;
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: Transform.rotate(angle: rot, child: child),
                  );
                },
                child: Icon(
                  productIcon(widget.product['category']),
                  size: 130,
                  color: Colors.white.withValues(alpha: 0.30),
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 20,
              child: RotationTransition(
                turns: _spin,
                child: Icon(Icons.wb_sunny_rounded, color: p.accent, size: 44),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(productIcon(widget.product['category']),
                            color: Colors.white, size: 13),
                        const SizedBox(width: 5),
                        Text(
                          (widget.product['category'] ?? 'Solar Product')
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.product['name'] ?? 'Product Name',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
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

  // ---------- Spec row ----------
  Widget specRow(IconData icon, Color color, String title, String value) {
    return Row(
      children: [
        iconBubble(icon, color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: p.sub,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: p.text,
            ),
          ),
        ),
      ],
    );
  }

  Widget divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, color: p.border),
    );
  }

  // ---------- Save button ----------
  Widget buildSaveBar() {
    final grad = isSaved
        ? [p.sub, p.sub.withValues(alpha: 0.75)]
        : [p.primary, p.hero.last];

    return SafeArea(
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
        child: Pressable(
          onTap: () {
            if (!isLoading) toggleSaveProduct();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: grad),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: grad.first.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                else
                  Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: Colors.white,
                    size: 20,
                  ),
                const SizedBox(width: 8),
                Text(
                  isLoading
                      ? 'Please wait...'
                      : isSaved
                          ? 'Remove Saved Product'
                          : 'Save Product',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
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
    return Scaffold(
      backgroundColor: p.bg,
      extendBody: true,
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
              'Product Details',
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
            child: roundedIconButton(
              isSaved ? Icons.bookmark : Icons.bookmark_border,
              () {
                if (!isLoading) toggleSaveProduct();
              },
              iconColor: isSaved ? p.primary : p.text,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              reveal(0, buildHero()),
              const SizedBox(height: 28),
              reveal(
                1,
                buildSectionTitle(
                    'Product Specifications', 'Key details at a glance'),
              ),
              const SizedBox(height: 12),
              reveal(
                2,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: cardDecoration(),
                  child: Column(
                    children: [
                      specRow(
                        Icons.business_rounded,
                        colors.first,
                        'Brand',
                        widget.product['brand'] ?? 'Not available',
                      ),
                      divider(),
                      specRow(
                        Icons.flash_on_rounded,
                        p.accent,
                        'Capacity',
                        widget.product['capacity'] ?? 'Not available',
                      ),
                      divider(),
                      specRow(
                        Icons.currency_rupee,
                        p.primary,
                        'Price',
                        widget.product['price'] ?? 'Not available',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              reveal(
                3,
                buildSectionTitle('Description', 'About this product'),
              ),
              const SizedBox(height: 12),
              reveal(
                4,
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: cardDecoration(),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      iconBubble(Icons.info_outline, colors.first, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.product['description'] ??
                              'No description available.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: p.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildSaveBar(),
    );
  }
}