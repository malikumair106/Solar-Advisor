import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../database/hive_database.dart';
import '../database/supabase_database.dart';
import '../models/appliance_model.dart';
import '../models/solar_plan_model.dart';
import '../services/solar_calculator_service.dart';
import 'home_screen.dart';
import 'products_screen.dart' show currentSolarPalette;

class ApplianceTemplate {
  final String id;
  final String name;
  final String category;
  final int wattage;
  final double hours;
  final IconData icon;

  const ApplianceTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.wattage,
    required this.hours,
    required this.icon,
  });
}

class ApplianceEntry {
  final String id;
  final String category;
  final IconData icon;
  final bool isCustom;

  final TextEditingController nameController;
  final TextEditingController quantityController;
  final TextEditingController wattageController;
  final TextEditingController hoursController;

  ApplianceEntry({
    required this.id,
    required this.category,
    required this.icon,
    this.isCustom = false,
    String name = '',
    String quantity = '1',
    String wattage = '',
    String hours = '',
  }) : nameController = TextEditingController(text: name),
       quantityController = TextEditingController(text: quantity),
       wattageController = TextEditingController(text: wattage),
       hoursController = TextEditingController(text: hours);

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    wattageController.dispose();
    hoursController.dispose();
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final SolarPalette p = currentSolarPalette();

  final List<ApplianceEntry> appliances = [];

  final nameController = TextEditingController();
  final wattageController = TextEditingController();
  final hoursController = TextEditingController();

  String selectedCategory = 'All';
  int selectedInputTab = 0;
  SolarCalculationResult? result;
  bool hasCalculated = false;
  int customCounter = 0;
  String? expandedApplianceId;

  final List<ApplianceTemplate> predefinedAppliances = const [
    ApplianceTemplate(
      id: 'wifi_router',
      name: 'Router',
      category: 'Electronics',
      wattage: 15,
      hours: 24,
      icon: Icons.wifi,
    ),
    ApplianceTemplate(
      id: 'led_bulb',
      name: 'Electric Light',
      category: 'Household',
      wattage: 12,
      hours: 6,
      icon: Icons.lightbulb,
    ),
    ApplianceTemplate(
      id: 'led_tv',
      name: 'Television',
      category: 'Electronics',
      wattage: 100,
      hours: 5,
      icon: Icons.tv,
    ),
    ApplianceTemplate(
      id: 'ceiling_fan',
      name: 'Electric Fan',
      category: 'Cooling',
      wattage: 80,
      hours: 8,
      icon: Icons.toys,
    ),
    ApplianceTemplate(
      id: 'laptop',
      name: 'Laptop',
      category: 'Electronics',
      wattage: 65,
      hours: 6,
      icon: Icons.laptop,
    ),
    ApplianceTemplate(
      id: 'desktop_pc',
      name: 'Desktop',
      category: 'Electronics',
      wattage: 250,
      hours: 6,
      icon: Icons.desktop_windows,
    ),
    ApplianceTemplate(
      id: 'pedestal_fan',
      name: 'Pedestal Fan',
      category: 'Cooling',
      wattage: 100,
      hours: 6,
      icon: Icons.toys,
    ),
    ApplianceTemplate(
      id: 'ac_1_ton',
      name: 'AC 1 Ton',
      category: 'Cooling',
      wattage: 1200,
      hours: 8,
      icon: Icons.ac_unit,
    ),
    ApplianceTemplate(
      id: 'ac_1_5_ton',
      name: 'AC 1.5 Ton',
      category: 'Cooling',
      wattage: 1800,
      hours: 8,
      icon: Icons.ac_unit,
    ),
    ApplianceTemplate(
      id: 'ac_2_ton',
      name: 'AC 2 Ton',
      category: 'Cooling',
      wattage: 2400,
      hours: 8,
      icon: Icons.ac_unit,
    ),
    ApplianceTemplate(
      id: 'air_cooler',
      name: 'Air Cooler',
      category: 'Cooling',
      wattage: 200,
      hours: 8,
      icon: Icons.air,
    ),
    ApplianceTemplate(
      id: 'refrigerator',
      name: 'Refrigerator',
      category: 'Kitchen',
      wattage: 200,
      hours: 10,
      icon: Icons.kitchen,
    ),
    ApplianceTemplate(
      id: 'microwave',
      name: 'Microwave',
      category: 'Kitchen',
      wattage: 1200,
      hours: 0.5,
      icon: Icons.microwave,
    ),
    ApplianceTemplate(
      id: 'electric_kettle',
      name: 'Electric Kettle',
      category: 'Kitchen',
      wattage: 1500,
      hours: 0.5,
      icon: Icons.coffee,
    ),
    ApplianceTemplate(
      id: 'blender',
      name: 'Blender',
      category: 'Kitchen',
      wattage: 500,
      hours: 0.5,
      icon: Icons.blender,
    ),
    ApplianceTemplate(
      id: 'electric_oven',
      name: 'Electric Oven',
      category: 'Kitchen',
      wattage: 2000,
      hours: 1,
      icon: Icons.kitchen,
    ),
    ApplianceTemplate(
      id: 'coffee_maker',
      name: 'Coffee Maker',
      category: 'Kitchen',
      wattage: 900,
      hours: 0.5,
      icon: Icons.coffee,
    ),
    ApplianceTemplate(
      id: 'printer',
      name: 'Printer',
      category: 'Electronics',
      wattage: 50,
      hours: 1,
      icon: Icons.print,
    ),
    ApplianceTemplate(
      id: 'tube_light',
      name: 'Tube Light',
      category: 'Household',
      wattage: 20,
      hours: 6,
      icon: Icons.wb_incandescent,
    ),
    ApplianceTemplate(
      id: 'washing_machine',
      name: 'Washing Machine',
      category: 'Household',
      wattage: 500,
      hours: 1,
      icon: Icons.local_laundry_service,
    ),
    ApplianceTemplate(
      id: 'electric_iron',
      name: 'Electric Iron',
      category: 'Household',
      wattage: 1000,
      hours: 0.5,
      icon: Icons.electrical_services,
    ),
    ApplianceTemplate(
      id: 'vacuum_cleaner',
      name: 'Vacuum Cleaner',
      category: 'Household',
      wattage: 1000,
      hours: 0.5,
      icon: Icons.cleaning_services,
    ),
    ApplianceTemplate(
      id: 'water_heater',
      name: 'Water Heater',
      category: 'Household',
      wattage: 2000,
      hours: 1,
      icon: Icons.water,
    ),
    ApplianceTemplate(
      id: 'water_pump',
      name: 'Water Pump',
      category: 'Water',
      wattage: 750,
      hours: 1,
      icon: Icons.water_drop,
    ),
    ApplianceTemplate(
      id: 'phone_charger',
      name: 'Phone Charger',
      category: 'Water',
      wattage: 20,
      hours: 3,
      icon: Icons.charging_station,
    ),
  ];

  List<String> get categories {
    return ['All', 'Cooling', 'Kitchen', 'Electronics', 'Household', 'Water'];
  }

  @override
  void dispose() {
    for (int i = 0; i < appliances.length; i++) {
      appliances[i].dispose();
    }

    nameController.dispose();
    wattageController.dispose();
    hoursController.dispose();

    super.dispose();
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

  bool isSelected(String id) {
    return appliances.any((item) => item.id == id);
  }

  ApplianceEntry? getEntryById(String id) {
    final index = appliances.indexWhere((item) => item.id == id);
    return index >= 0 ? appliances[index] : null;
  }

  void toggleAppliance(ApplianceTemplate template) {
    final existingIndex = appliances.indexWhere(
      (item) => item.id == template.id,
    );

    setState(() {
      if (existingIndex >= 0) {
        if (expandedApplianceId == template.id) {
          expandedApplianceId = null;
        }
        appliances[existingIndex].dispose();
        appliances.removeAt(existingIndex);
      } else {
        appliances.add(
          ApplianceEntry(
            id: template.id,
            category: template.category,
            icon: template.icon,
            name: template.name,
            wattage: template.wattage.toString(),
            hours: template.hours.toString(),
          ),
        );
        expandedApplianceId = template.id;
      }

      updateCalculationValue();
    });
  }

  void removeApplianceById(String id) {
    final existingIndex = appliances.indexWhere((item) => item.id == id);
    if (existingIndex < 0) return;

    setState(() {
      if (expandedApplianceId == id) {
        expandedApplianceId = null;
      }
      appliances[existingIndex].dispose();
      appliances.removeAt(existingIndex);
      updateCalculationValue();
    });
  }

  void addCustomAppliance() {
    String name = nameController.text.trim();
    double? wattage = double.tryParse(wattageController.text);
    double? hours = double.tryParse(hoursController.text);

    if (name.isEmpty ||
        wattage == null ||
        hours == null ||
        wattage <= 0 ||
        hours <= 0 ||
        hours > 24) {
      showMessage('Enter a valid name, wattage and daily hours (maximum 24).');
      return;
    }

    setState(() {
      customCounter++;
      final newId = 'custom_$customCounter';

      appliances.add(
        ApplianceEntry(
          id: newId,
          category: 'Custom',
          icon: Icons.electrical_services,
          isCustom: true,
          name: name,
          wattage: wattage.toString(),
          hours: hours.toString(),
        ),
      );

      expandedApplianceId = newId;
      nameController.clear();
      wattageController.clear();
      hoursController.clear();

      updateCalculationValue();
    });

    showMessage('Custom appliance added successfully!');
  }

  SolarCalculationResult? getCalculation() {
    if (appliances.isEmpty) return null;

    List<ApplianceUsage> usageList = [];

    for (int i = 0; i < appliances.length; i++) {
      ApplianceEntry entry = appliances[i];

      String name = entry.nameController.text.trim();
      double? quantity = double.tryParse(entry.quantityController.text);
      double? wattage = double.tryParse(entry.wattageController.text);
      double? hours = double.tryParse(entry.hoursController.text);

      if (name.isEmpty ||
          quantity == null ||
          wattage == null ||
          hours == null ||
          quantity <= 0 ||
          wattage <= 0 ||
          hours <= 0 ||
          hours > 24) {
        return null;
      }

      usageList.add(
        ApplianceUsage(
          name: name,
          quantity: quantity,
          wattage: wattage,
          hours: hours,
        ),
      );
    }

    return SolarCalculatorService.calculate(usageList);
  }

  void updateCalculationValue() {
    result = null;
    hasCalculated = false;
    final currentCalculation = getCalculation();

    final provider = context.read<UserProvider>();

    final applianceData = appliances.map((entry) {
      return {
        'id': entry.id,
        'name': entry.nameController.text,
        'quantity': double.tryParse(entry.quantityController.text) ?? 0,
        'wattage': double.tryParse(entry.wattageController.text) ?? 0,
        'hours': double.tryParse(entry.hoursController.text) ?? 0,
      };
    }).toList();

    provider.updateAppliances(applianceData);
    provider.setSolarSystemSize(currentCalculation?.solarCapacity ?? 0);
  }

  void updateCalculation() {
    setState(() {
      updateCalculationValue();
    });
  }

  Future<void> saveCurrentPlan() async {
    final currentResult = getCalculation();

    if (currentResult == null) {
      showMessage('Please select appliances and enter valid readings first.');
      return;
    }

    final planNameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: p.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Save Solar Plan',
            style: TextStyle(
              color: p.text,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          content: TextField(
            controller: planNameController,
            cursorColor: p.primary,
            style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: 'Enter plan name',
              labelStyle: TextStyle(color: p.sub),
              filled: true,
              fillColor: p.bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.primary, width: 1.6),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: p.sub, fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.dark ? Colors.black : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                final name = planNameController.text.trim();

                if (name.isEmpty) return;

                final applianceModels = appliances.map((entry) {
                  return ApplianceModel(
                    id: entry.id,
                    name: entry.nameController.text.trim(),
                    category: entry.category,
                    quantity: double.parse(entry.quantityController.text).toInt(),
                    wattage: double.parse(entry.wattageController.text),
                    hours: double.parse(entry.hoursController.text),
                  );
                }).toList();

                double totalLoad = 0;

                for (final item in applianceModels) {
                  totalLoad += item.quantity * item.wattage;
                }

                final solarPlan = SolarPlanModel(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  userId: SupabaseDatabase().currentUserId ?? '',
                  appliances: applianceModels,
                  totalLoad: totalLoad,
                  dailyUnits: currentResult.dailyUnits,
                  solarCapacity: currentResult.solarCapacity,
                  panelCount: currentResult.panelCount,
                  createdAt: DateTime.now(),
                );

                final planData = solarPlan.toMap();

                final savedPlan = <String, String>{
                  'id': solarPlan.id,
                  'name': name,
                  'user_id': solarPlan.userId,
                  'appliances': jsonEncode(planData['appliances']),
                  'total_load': solarPlan.totalLoad.toString(),
                  'dailyUnits': solarPlan.dailyUnits.toStringAsFixed(2),
                  'monthlyUnits': currentResult.monthlyUnits.toStringAsFixed(2),
                  'capacity': '${solarPlan.solarCapacity.toStringAsFixed(2)} kW',
                  'panels': solarPlan.panelCount.toString(),
                  'created_at': solarPlan.createdAt.toIso8601String(),
                };

                await HiveDatabase().addSavedPlan(savedPlan);

                if (!mounted) return;

                context.read<UserProvider>().updateSavedPlans(
                  HiveDatabase().getSavedPlans(),
                );

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                showMessage('Solar plan saved successfully!');
              },
              child: const Text(
                'Save',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    planNameController.dispose();
  }

  void calculateSolarRequirement() {
    SolarCalculationResult? calculation = getCalculation();

    if (calculation == null) {
      showMessage(
        'Please select an appliance and enter valid readings. Hours must be between 0 and 24.',
      );
      return;
    }

    setState(() {
      result = calculation;
      hasCalculated = true;
    });

    showMessage('Solar calculation completed!');
  }

  double computeWh(ApplianceEntry? entry, {int defaultWatt = 0, double defaultHours = 1}) {
    if (entry != null) {
      final q = double.tryParse(entry.quantityController.text) ?? 1;
      final w = double.tryParse(entry.wattageController.text) ?? defaultWatt.toDouble();
      final h = double.tryParse(entry.hoursController.text) ?? defaultHours;
      return q * w * h;
    }
    return defaultWatt * defaultHours;
  }

  Widget inputField({
    required TextEditingController controller,
    required String label,
    bool numeric = false,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      cursorColor: p.primary,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      onChanged: onChanged,
      style: TextStyle(
        color: p.text,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: p.sub, fontSize: 11.5),
        floatingLabelStyle: TextStyle(color: p.primary),
        filled: true,
        fillColor: p.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
      ),
    );
  }

  Widget buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        children: [
          Row(
            children: [
              Pressable(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const Expanded(
                child: Text(
                  'Solar Planner',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 34),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                child: const Icon(
                  Icons.event_note_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Add your household devices and runtime to plan a system.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildModeSwitch() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.dark ? p.bg : const Color(0xFFECEEF3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildModeTab('Household Devices', 0),
          ),
          Expanded(
            child: _buildModeTab('Custom Device', 1),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab(String label, int index) {
    final active = selectedInputTab == index;
    return Pressable(
      onTap: () {
        setState(() {
          selectedInputTab = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? p.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? p.text : p.sub,
          ),
        ),
      ),
    );
  }

  Widget buildCategoryChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final active = selectedCategory == category;
          return Pressable(
            onTap: () {
              setState(() {
                selectedCategory = category;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: active
                    ? p.hero.first
                    : (p.dark ? p.bg : const Color(0xFFECEEF3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : p.sub,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildApplianceRowCard({
    required String id,
    required String displayName,
    required IconData icon,
    required Color accentColor,
    required bool selected,
    required ApplianceEntry? entry,
    required double defaultWh,
    required VoidCallback onRowTap,
    required VoidCallback? onDeleteTap,
  }) {
    final bool isExpanded = selected && expandedApplianceId == id;
    final double whValue = selected ? computeWh(entry) : defaultWh;
    final cardFill = p.dark ? p.bg : const Color(0xFFEBECEF);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected
              ? p.primary.withValues(alpha: 0.35)
              : Colors.transparent,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.dark ? 0.18 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onRowTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      icon,
                      color: accentColor,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected && entry != null
                              ? entry.nameController.text
                              : displayName,
                          style: TextStyle(
                            color: p.text,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (selected) ...[
                          const SizedBox(height: 3),
                          Text(
                            '${whValue.toStringAsFixed(1)} Wh',
                            style: TextStyle(
                              color: p.sub,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (selected) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.hero.first.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Saved',
                        style: TextStyle(
                          color: p.dark ? p.accent : p.hero.first,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onDeleteTap,
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.delete_outline,
                          color: Color(0xFFE5383B),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.chevron_right_rounded,
                    color: p.text.withValues(alpha: 0.7),
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded && entry != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  Divider(
                    height: 12,
                    color: p.border.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: inputField(
                          controller: entry.quantityController,
                          label: 'Qty',
                          numeric: true,
                          onChanged: (_) => updateCalculation(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: inputField(
                          controller: entry.wattageController,
                          label: 'Watts',
                          numeric: true,
                          onChanged: (_) => updateCalculation(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: inputField(
                          controller: entry.hoursController,
                          label: 'Hours/day',
                          numeric: true,
                          onChanged: (_) => updateCalculation(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget buildPredefinedList() {
    List<ApplianceTemplate> filteredAppliances = selectedCategory == 'All'
        ? predefinedAppliances
        : predefinedAppliances
            .where((item) => item.category == selectedCategory)
            .toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredAppliances.length,
      itemBuilder: (context, index) {
        final template = filteredAppliances[index];
        final selected = isSelected(template.id);
        final entry = getEntryById(template.id);
        final color = p.services[index % p.services.length].first;

        return buildApplianceRowCard(
          id: template.id,
          displayName: template.name,
          icon: template.icon,
          accentColor: color,
          selected: selected,
          entry: entry,
          defaultWh: template.wattage * template.hours,
          onRowTap: () {
            if (!selected) {
              toggleAppliance(template);
            } else {
              setState(() {
                expandedApplianceId =
                    expandedApplianceId == template.id ? null : template.id;
              });
            }
          },
          onDeleteTap: () => removeApplianceById(template.id),
        );
      },
    );
  }

  Widget buildCustomSection() {
    final customEntries =
        appliances.where((item) => item.isCustom).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.dark ? p.bg : const Color(0xFFEBECEF),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              inputField(controller: nameController, label: 'Appliance Name'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: inputField(
                      controller: wattageController,
                      label: 'Power (Watts)',
                      numeric: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: inputField(
                      controller: hoursController,
                      label: 'Hours per day',
                      numeric: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Pressable(
                onTap: addCustomAppliance,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: p.hero.first,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 19),
                      SizedBox(width: 6),
                      Text(
                        'Add Custom Device',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (customEntries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No custom devices added yet.',
                style: TextStyle(color: p.sub, fontSize: 12.5),
              ),
            ),
          )
        else
          ...customEntries.map((entry) {
            return buildApplianceRowCard(
              id: entry.id,
              displayName: entry.nameController.text,
              icon: entry.icon,
              accentColor: p.primary,
              selected: true,
              entry: entry,
              defaultWh: computeWh(entry),
              onRowTap: () {
                setState(() {
                  expandedApplianceId =
                      expandedApplianceId == entry.id ? null : entry.id;
                });
              },
              onDeleteTap: () => removeApplianceById(entry.id),
            );
          }),
      ],
    );
  }

  Widget buildResultCard() {
    if (!hasCalculated || result == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8, bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: p.hero,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: p.hero.first.withValues(alpha: 0.32),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Your Solar Plan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${result!.solarCapacity.toStringAsFixed(2)} kW',
                  style: TextStyle(
                    color: p.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          buildResultRow(
            'Daily Consumption',
            '${result!.dailyUnits.toStringAsFixed(2)} kWh',
          ),
          buildResultRow(
            'Monthly Consumption',
            '${result!.monthlyUnits.toStringAsFixed(2)} kWh',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Divider(
              height: 1,
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          buildResultRow(
            'Required Solar Capacity',
            '${result!.solarCapacity.toStringAsFixed(2)} kW',
          ),
          buildResultRow(
            '550W Solar Panels',
            '${result!.panelCount} Panels',
          ),
          const SizedBox(height: 10),
          const Text(
            'Based on 4.5 peak sun hours and 80% system efficiency.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 14),
          Pressable(
            onTap: saveCurrentPlan,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: p.accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_add_outlined,
                    size: 18,
                    color: p.dark ? Colors.black : p.deep,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Save This Plan',
                    style: TextStyle(
                      color: p.dark ? Colors.black : p.deep,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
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

  Widget buildResultRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: p.hero.first,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            buildTopHeader(),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildModeSwitch(),
                            const SizedBox(height: 14),
                            if (selectedInputTab == 0) ...[
                              buildCategoryChips(),
                              const SizedBox(height: 14),
                              buildPredefinedList(),
                            ] else ...[
                              buildCustomSection(),
                            ],
                            buildResultCard(),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        10,
                        16,
                        MediaQuery.of(context).padding.bottom + 14,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Pressable(
                        onTap: calculateSolarRequirement,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: p.hero.first,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                appliances.isEmpty
                                    ? 'Get Plan'
                                    : 'Get Plan (${appliances.length})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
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
    );
  }
}