import 'package:hive_ce/hive_ce.dart';

class HiveService {
  static const String savedPlansBoxName = 'savedPlans';

  static Box get savedPlansBox {
    return Hive.box(savedPlansBoxName);
  }

  static Future<void> addSavedPlan(Map<String, String> plan) async {
    await savedPlansBox.add(plan);
  }

  static List<Map<String, String>> getSavedPlans() {
    return savedPlansBox.values.map((item) {
      return Map<String, String>.from(item as Map);
    }).toList();
  }

  static Future<void> deleteSavedPlan(int index) async {
    await savedPlansBox.deleteAt(index);
  }
}
