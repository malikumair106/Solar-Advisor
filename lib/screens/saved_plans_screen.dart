import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../database/hive_database.dart';
import '../providers/user_provider.dart';

class SavedPlansScreen extends StatefulWidget {
  const SavedPlansScreen({super.key});

  @override
  State<SavedPlansScreen> createState() => _SavedPlansScreenState();
}

class _SavedPlansScreenState extends State<SavedPlansScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        loadPlans();
      }
    });
  }

  void loadPlans() {
    context.read<UserProvider>().updateSavedPlans(
      HiveDatabase().getSavedPlans(),
    );
  }

  String readValue(
    Map<String, String> plan,
    List<String> keys, {
    String fallback = '0',
  }) {
    for (final key in keys) {
      final value = plan[key];

      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    return fallback;
  }

  List<Map<String, dynamic>> readAppliances(Map<String, String> plan) {
    try {
      final rawData = plan['appliances'];

      if (rawData == null || rawData.isEmpty) {
        return [];
      }

      final decoded = jsonDecode(rawData);

      if (decoded is List) {
        return decoded
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      }
    } catch (_) {
      return [];
    }

    return [];
  }

  Future<void> deletePlan(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Solar Plan'),
          content: const Text(
            'Are you sure you want to delete this saved plan?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await HiveDatabase().deleteSavedPlan(index);

    if (!mounted) return;

    loadPlans();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Plan deleted successfully!')),
    );
  }

  Widget buildInfo(String title, String value, IconData icon) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPlanCard(Map<String, String> plan, int index) {
    final name = readValue(
      plan,
      ['name'],
      fallback: 'Solar Plan ${index + 1}',
    );

    final dailyUnits = readValue(
      plan,
      ['dailyUnits', 'daily_units'],
    );

    final monthlyUnits = readValue(
      plan,
      ['monthlyUnits', 'monthly_units'],
      fallback: (double.tryParse(dailyUnits) ?? 0 * 30).toStringAsFixed(1),
    );

    final capacity = readValue(
      plan,
      ['capacity', 'solarCapacity', 'solar_capacity'],
    );

    final panels = readValue(
      plan,
      ['panels', 'panelCount', 'panel_count'],
    );

    final totalLoad = readValue(
      plan,
      ['total_load', 'totalLoad'],
    );

    final appliances = readAppliances(plan);

    final createdAt = DateTime.tryParse(
      readValue(plan, ['created_at', 'createdAt'], fallback: ''),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.solar_power,
                  color: Colors.green,
                  size: 29,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => deletePlan(index),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                buildInfo(
                  'Daily Units',
                  '$dailyUnits kWh',
                  Icons.today,
                ),
                buildInfo(
                  'Monthly Units',
                  '$monthlyUnits kWh',
                  Icons.calendar_month,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                buildInfo(
                  'Solar Capacity',
                  '$capacity kW',
                  Icons.bolt,
                ),
                buildInfo(
                  'Solar Panels',
                  panels,
                  Icons.grid_view,
                ),
              ],
            ),
            if (totalLoad != '0') ...[
              const SizedBox(height: 14),
              Text(
                'Total Load: $totalLoad W',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (createdAt != null) ...[
              const SizedBox(height: 10),
              Text(
                'Saved: ${createdAt.day}/${createdAt.month}/${createdAt.year}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
            if (appliances.isNotEmpty) ...[
              const Divider(height: 20),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 8),
                title: Text(
                  'Appliances (${appliances.length})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: appliances.map((appliance) {
                  final applianceName =
                      appliance['name']?.toString() ?? 'Appliance';
                  final quantity =
                      appliance['quantity']?.toString() ?? '1';
                  final wattage =
                      appliance['wattage']?.toString() ?? '0';
                  final hours =
                      appliance['hours']?.toString() ?? '0';

                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(applianceName),
                    subtitle: Text(
                      'Quantity: $quantity | $wattage W | $hours hours/day',
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedPlans = context.watch<UserProvider>().savedPlans;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Solar Plans'),
        centerTitle: true,
      ),
      body: savedPlans.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bookmark_border,
                      size: 75,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No Saved Plans Yet',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Calculate your solar requirements and tap '
                      '"Save This Plan" to save your results here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedPlans.length,
              itemBuilder: (context, index) {
                return buildPlanCard(savedPlans[index], index);
              },
            ),
    );
  }
}
