import 'package:material_ui/material_ui.dart';

import 'home_screen.dart';
import 'products_screen.dart' show currentSolarPalette;

class CostEstimationScreen extends StatefulWidget {
  const CostEstimationScreen({super.key});

  @override
  State<CostEstimationScreen> createState() => _CostEstimationScreenState();
}

class _CostEstimationScreenState extends State<CostEstimationScreen>
    with TickerProviderStateMixin {
  // Home screen ka selected colour scheme automatically
  late final SolarPalette p = currentSolarPalette();

  late final AnimationController _enter;
  late final AnimationController _pulse;
  late final AnimationController _spin;

  final TextEditingController panelController =
      TextEditingController(text: '0');

  final TextEditingController inverterController =
      TextEditingController(text: '0');

  final TextEditingController batteryController =
      TextEditingController(text: '0');

  final TextEditingController accessoriesController =
      TextEditingController(text: '0');

  final TextEditingController installationController =
      TextEditingController(text: '0');

  double totalCost = 0;
  bool hasCalculated = false;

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
  }

  @override
  void dispose() {
    panelController.dispose();
    inverterController.dispose();
    batteryController.dispose();
    accessoriesController.dispose();
    installationController.dispose();
    _enter.dispose();
    _pulse.dispose();
    _spin.dispose();
    super.dispose();
  }

  // ---------- Logic (unchanged) ----------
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

  double getAmount(TextEditingController controller) {
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  void calculateCost() {
    final controllers = [
      panelController,
      inverterController,
      batteryController,
      accessoriesController,
      installationController,
    ];

    for (final controller in controllers) {
      final value = controller.text.trim();

      if (value.isEmpty || double.tryParse(value) == null) {
        showMessage('Please enter valid costs in all fields.');
        return;
      }

      if (double.parse(value) < 0) {
        showMessage('Cost cannot be negative.');
        return;
      }
    }

    setState(() {
      totalCost = controllers.fold(
        0,
        (sum, controller) => sum + getAmount(controller),
      );
      hasCalculated = true;
    });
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
                        Icon(Icons.currency_rupee, color: p.accent, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          'COST ESTIMATE',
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
                    'Estimate Your\nSolar Cost',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter estimated prices in Pakistani Rupees (PKR).',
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

  // ---------- Inputs ----------
  Widget costField(String title, TextEditingController controller,
      IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        cursorColor: p.primary,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: TextStyle(
          color: p.text,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          labelText: title,
          labelStyle: TextStyle(color: p.sub, fontSize: 12),
          floatingLabelStyle: TextStyle(color: p.primary),
          prefixIcon: Icon(icon, color: color, size: 22),
          prefixText: 'Rs. ',
          prefixStyle: TextStyle(color: p.sub, fontWeight: FontWeight.w700),
          filled: true,
          fillColor: p.bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: p.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: p.primary, width: 1.6),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Widget buildInputsCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      decoration: cardDecoration(),
      child: Column(
        children: [
          costField('Solar Panels Cost', panelController, Icons.solar_power,
              p.services[1].first),
          costField('Inverter Cost', inverterController,
              Icons.electrical_services_rounded, p.services[2].first),
          costField('Battery Cost', batteryController,
              Icons.battery_charging_full_rounded, p.services[3].first),
          costField('Accessories Cost', accessoriesController,
              Icons.cable_rounded, p.services[4].first),
          costField('Installation Charges', installationController,
              Icons.construction_rounded, p.services[0].first),
        ],
      ),
    );
  }

  Widget buildCalculateButton() {
    return Pressable(
      onTap: calculateCost,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.primary, p.hero.last]),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: p.primary.withValues(alpha: 0.28 + _pulse.value * 0.20),
                  blurRadius: 12 + _pulse.value * 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: child,
          );
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calculate_outlined, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Calculate Total Cost',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Results ----------
  Widget buildTotalCard() {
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
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.accent.withValues(alpha: 0.18),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.payments_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Total Estimated Cost',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: totalCost),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) {
                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Rs. ${v.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 30,
                            color: p.accent,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This is an estimate based on the prices you enter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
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
  }

  Widget breakdownRow(
      String title, double amount, IconData icon, Color color) {
    final percentage = totalCost > 0 ? (amount / totalCost) * 100 : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              iconBubble(icon, color, size: 17),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ),
              Text(
                'Rs. ${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: p.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percentage / 100),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(color: p.sub, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBreakdownCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle('Cost Breakdown', 'Where your money goes'),
          const SizedBox(height: 10),
          breakdownRow(
            'Solar Panels',
            getAmount(panelController),
            Icons.solar_power,
            p.services[1].first,
          ),
          breakdownRow(
            'Inverter',
            getAmount(inverterController),
            Icons.electrical_services_rounded,
            p.services[2].first,
          ),
          breakdownRow(
            'Battery',
            getAmount(batteryController),
            Icons.battery_charging_full_rounded,
            p.services[3].first,
          ),
          breakdownRow(
            'Accessories',
            getAmount(accessoriesController),
            Icons.cable_rounded,
            p.services[4].first,
          ),
          breakdownRow(
            'Installation',
            getAmount(installationController),
            Icons.construction_rounded,
            p.services[0].first,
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
              'Cost Estimation',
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
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              reveal(0, buildHero()),
              const SizedBox(height: 26),
              reveal(
                1,
                buildSectionTitle('Enter Solar System Costs',
                    'Fill in the price of each component'),
              ),
              const SizedBox(height: 14),
              reveal(2, buildInputsCard()),
              const SizedBox(height: 6),
              reveal(3, buildCalculateButton()),
              const SizedBox(height: 26),
              reveal(4, buildTotalCard()),
              AnimatedSize(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: hasCalculated
                    ? Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, child) {
                            return Opacity(
                              opacity: v,
                              child: Transform.translate(
                                offset: Offset(0, (1 - v) * 20),
                                child: child,
                              ),
                            );
                          },
                          child: buildBreakdownCard(),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}