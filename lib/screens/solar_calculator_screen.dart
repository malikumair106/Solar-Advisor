import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../database/hive_database.dart';
import '../database/supabase_database.dart';
import '../models/appliance_model.dart';
import '../models/solar_plan_model.dart';
import '../services/solar_calculator_service.dart';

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
  static const Color primaryGreen = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color backgroundColor = Color(0xFFF4F8F5);

  final List<ApplianceEntry> appliances = [];

  final nameController = TextEditingController();
  final wattageController = TextEditingController();
  final hoursController = TextEditingController();

  String selectedCategory = 'All';
  int selectedInputTab = 0;
  SolarCalculationResult? result;
  bool hasCalculated = false;
  int customCounter = 0;

  final List<ApplianceTemplate> predefinedAppliances = const [
    ApplianceTemplate(
      id: 'ceiling_fan',
      name: 'Ceiling Fan',
      category: 'Cooling',
      wattage: 80,
      hours: 8,
      icon: Icons.toys,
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
      id: 'led_tv',
      name: 'LED TV',
      category: 'Electronics',
      wattage: 100,
      hours: 5,
      icon: Icons.tv,
    ),
    ApplianceTemplate(
      id: 'desktop_pc',
      name: 'Desktop PC',
      category: 'Electronics',
      wattage: 250,
      hours: 6,
      icon: Icons.desktop_windows,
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
      id: 'wifi_router',
      name: 'Wi-Fi Router',
      category: 'Electronics',
      wattage: 15,
      hours: 24,
      icon: Icons.wifi,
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
      id: 'led_bulb',
      name: 'LED Bulb',
      category: 'Household',
      wattage: 12,
      hours: 6,
      icon: Icons.lightbulb,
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

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  bool isSelected(String id) {
    return appliances.any((item) => item.id == id);
  }

  void toggleAppliance(ApplianceTemplate template) {
    final existingIndex = appliances.indexWhere(
      (item) => item.id == template.id,
    );

    setState(() {
      if (existingIndex >= 0) {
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
      }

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

      appliances.add(
        ApplianceEntry(
          id: 'custom_$customCounter',
          category: 'Custom',
          icon: Icons.electrical_services,
          isCustom: true,
          name: name,
          wattage: wattage.toString(),
          hours: hours.toString(),
        ),
      );

      nameController.clear();
      wattageController.clear();
      hoursController.clear();

      updateCalculationValue();
    });

    showMessage('Custom appliance added successfully!');
  }

  void removeAppliance(int index) {
    setState(() {
      appliances[index].dispose();
      appliances.removeAt(index);
      updateCalculationValue();
    });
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

    final nameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Save Solar Plan'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Enter plan name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();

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
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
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

  Widget sectionHeading(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFE2F3E9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryGreen, size: 23),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildCategoryFilters() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          String category = categories[index];
          bool selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            onSelected: (value) {
              setState(() {
                selectedCategory = category;
              });
            },
            selectedColor: primaryGreen,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : darkGreen,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
            side: BorderSide(
              color: selected ? primaryGreen : Colors.grey.shade300,
            ),
          );
        },
      ),
    );
  }

  Widget buildPredefinedGrid() {
    List<ApplianceTemplate> filteredAppliances = selectedCategory == 'All'
        ? predefinedAppliances
        : predefinedAppliances
              .where((item) => item.category == selectedCategory)
              .toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredAppliances.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 3.2,
      ),
      itemBuilder: (context, index) {
        ApplianceTemplate template = filteredAppliances[index];
        bool selected = isSelected(template.id);

        return InkWell(
          onTap: () => toggleAppliance(template),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE4F4EA) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? primaryGreen : const Color(0xFFE3EBE5),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Icon(
                    selected ? Icons.check_circle : Icons.add_circle_outline,
                    color: selected ? primaryGreen : Colors.grey.shade400,
                    size: 18,
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(template.icon, color: primaryGreen, size: 20),
                      const SizedBox(height: 3),
                      Text(
                        template.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${template.wattage} W',
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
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
    );
  }

  Widget inputField({
    required TextEditingController controller,
    required String label,
    bool numeric = false,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFFAFCFA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: Color(0xFFE1EAE3)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 13,
        ),
      ),
    );
  }

  Widget buildSelectedApplianceCard(int index) {
    ApplianceEntry entry = appliances[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE3EBE5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F3E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.icon, color: primaryGreen, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: entry.nameController,
                  onChanged: (_) => updateCalculation(),
                  decoration: const InputDecoration(
                    labelText: 'Appliance Name',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => removeAppliance(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: inputField(
                  controller: entry.quantityController,
                  label: 'Quantity',
                  numeric: true,
                  onChanged: (_) => updateCalculation(),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: inputField(
                  controller: entry.wattageController,
                  label: 'Watts',
                  numeric: true,
                  onChanged: (_) => updateCalculation(),
                ),
              ),
              const SizedBox(width: 9),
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
          const SizedBox(height: 9),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              entry.isCustom
                  ? 'Custom appliance'
                  : 'Predefined appliance ï¿½ Readings are editable',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildManualEntry() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          inputField(controller: nameController, label: 'Appliance Name'),
          const SizedBox(height: 12),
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
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: addCustomAppliance,
              icon: const Icon(Icons.add),
              label: const Text('Add Custom Appliance'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildInputTabs() {
    List<Widget> selectedCards = [];

    for (int i = 0; i < appliances.length; i++) {
      if (selectedInputTab == 0 && !appliances[i].isCustom) {
        selectedCards.add(buildSelectedApplianceCard(i));
      }

      if (selectedInputTab == 1 && appliances[i].isCustom) {
        selectedCards.add(buildSelectedApplianceCard(i));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFFE5EFE8),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildInputTabButton(
                  'Predefined Appliances',
                  Icons.home_work_outlined,
                  0,
                ),
              ),
              Expanded(
                child: _buildInputTabButton('Manual Entry', Icons.edit_note, 1),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        if (selectedInputTab == 0) ...[
          sectionHeading(
            'Choose Appliances',
            'Select appliances commonly used in your home',
            Icons.home_work_outlined,
          ),
          const SizedBox(height: 12),
          buildCategoryFilters(),
          const SizedBox(height: 12),
          buildPredefinedGrid(),
          const SizedBox(height: 22),
          sectionHeading(
            'Selected Appliances',
            '${appliances.where((item) => !item.isCustom).length} predefined appliance(s) selected',
            Icons.checklist,
          ),
        ],

        if (selectedInputTab == 1) ...[
          sectionHeading(
            'Add Your Own Appliance',
            'Enter details of an appliance not listed above',
            Icons.add_circle_outline,
          ),
          const SizedBox(height: 12),
          buildManualEntry(),
          const SizedBox(height: 22),
          sectionHeading(
            'Your Custom Appliances',
            '${appliances.where((item) => item.isCustom).length} custom appliance(s) added',
            Icons.checklist,
          ),
        ],

        const SizedBox(height: 12),

        if (selectedCards.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE3EBE5)),
            ),
            child: Text(
              selectedInputTab == 0
                  ? 'Select appliances from the list above.'
                  : 'No custom appliances added yet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ),

        ...selectedCards,
      ],
    );
  }

  Widget _buildInputTabButton(String title, IconData icon, int index) {
    bool isActive = selectedInputTab == index;

    return InkWell(
      onTap: () {
        setState(() {
          selectedInputTab = index;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
        decoration: BoxDecoration(
          color: isActive ? primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: isActive ? Colors.white : darkGreen),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.white : darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildResultCard() {
    if (!hasCalculated || result == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE3EBE5)),
        ),
        child: Column(
          children: [
            const Icon(Icons.analytics_outlined, color: primaryGreen, size: 35),
            const SizedBox(height: 8),
            const Text(
              'Your Solar Estimate',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: darkGreen,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Enter your appliance details and press Calculate Solar Requirement to see your estimate.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE5F5EB), Color(0xFFF5FBF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFCDE8D5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics, color: primaryGreen, size: 23),
              SizedBox(width: 9),
              Text(
                'Your Solar Estimate',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          buildResultRow(
            'Daily Consumption',
            '${result!.dailyUnits.toStringAsFixed(2)} kWh',
          ),
          buildResultRow(
            'Monthly Consumption',
            '${result!.monthlyUnits.toStringAsFixed(2)} kWh',
          ),
          const Divider(height: 22),
          buildResultRow(
            'Required Solar Capacity',
            '${result!.solarCapacity.toStringAsFixed(2)} kW',
          ),
          buildResultRow('550W Solar Panels', '${result!.panelCount} Panels'),
          const SizedBox(height: 12),
          Text(
            'This estimate is based on your entered appliance readings. '
            'Based on 4.5 peak sun hours and 80% system efficiency. '
            'Actual requirements depend on location, roof conditions, '
            'shading and equipment.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: saveCurrentPlan,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save This Plan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildResultRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: darkGreen, fontSize: 13),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Solar Calculator',
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: darkGreen,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: darkGreen,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.solar_power, color: Colors.white, size: 32),
                  SizedBox(height: 10),
                  Text(
                    'Calculate Your Solar Needs',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Select your home appliances, edit their usage and discover your solar requirements.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            buildInputTabs(),

            const SizedBox(height: 27),

            sectionHeading(
              '4. Your Solar Results',
              'Your estimate updates as you edit valid readings',
              Icons.analytics_outlined,
            ),

            const SizedBox(height: 14),

            buildResultCard(),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: calculateSolarRequirement,
                icon: const Icon(Icons.calculate_outlined),
                label: const Text(
                  'Calculate Solar Requirement',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}






