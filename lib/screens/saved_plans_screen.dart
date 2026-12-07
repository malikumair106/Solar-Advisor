import 'package:material_ui/material_ui.dart';
import '../services/hive_service.dart';

class SavedPlansScreen extends StatefulWidget {
  const SavedPlansScreen({super.key});

  @override
  State<SavedPlansScreen> createState() => _SavedPlansScreenState();
}

class _SavedPlansScreenState extends State<SavedPlansScreen> {
  List<Map<String, String>> savedPlans = [];

  @override
  void initState() {
    super.initState();
    loadPlans();
  }

  void loadPlans() {
    setState(() {
      savedPlans = HiveService.getSavedPlans();
    });
  }

  Future<void> addPlan() async {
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
              onPressed: () {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();

                if (name.isEmpty) {
                  return;
                }

                final plan = <String, String>{
                  'name': name,
                  'dailyUnits': '10',
                  'monthlyUnits': '300',
                  'capacity': '3 kW',
                  'panels': '6',
                };

                await HiveService.addSavedPlan(plan);

                if (!mounted) return;

                loadPlans();
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Plan saved successfully!'),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
  }

  Future<void> deletePlan(int index) async {
    await HiveService.deleteSavedPlan(index);

    if (!mounted) return;

    loadPlans();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Plan deleted successfully!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Solar Plans'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addPlan,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
      body: savedPlans.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No Saved Plans Yet',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('Press + to add your first plan.'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedPlans.length,
              itemBuilder: (context, index) {
                final plan = savedPlans[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.solar_power,
                              color: Colors.green,
                              size: 30,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                plan['name']!,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => deletePlan(index),
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        Text('Daily Units: ${plan['dailyUnits']} kWh'),
                        Text('Monthly Units: ${plan['monthlyUnits']} kWh'),
                        Text('Solar Capacity: ${plan['capacity']}'),
                        Text('Panel Count: ${plan['panels']}'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

