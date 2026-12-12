import 'package:hive_ce/hive_ce.dart';

class HiveDatabase {
  static const String savedPlansBoxName = 'savedPlans';
  static const String savedProductsBoxName = 'savedProducts';

  Box get _box => Hive.box(savedPlansBoxName);

  Box get _productsBox => Hive.box(savedProductsBoxName);

  Future<void> addSavedPlan(Map<String, String> plan) async {
    await _box.add(plan);
  }

  List<Map<String, String>> getSavedPlans() {
    final List<Map<String, String>> plans = [];

    for (final item in _box.values) {
      plans.add(Map<String, String>.from(item as Map));
    }

    return plans;
  }

  Future<void> deleteSavedPlan(int index) async {
    await _box.deleteAt(index);
  }

  Future<void> clearAllPlans() async {
    await _box.clear();
  }

  List<Map<String, String>> getSavedProducts() {
    final List<Map<String, String>> products = [];

    for (final item in _productsBox.values) {
      products.add(Map<String, String>.from(item as Map));
    }

    return products;
  }

  bool isProductSaved(Map<String, String> product) {
    for (final item in _productsBox.values) {
      final saved = Map<String, String>.from(item as Map);

      if (saved['name'] == product['name'] &&
          saved['brand'] == product['brand']) {
        return true;
      }
    }

    return false;
  }

  Future<bool> addSavedProduct(Map<String, String> product) async {
    if (isProductSaved(product)) {
      return false;
    }

    await _productsBox.add(Map<String, String>.from(product));
    return true;
  }

  Future<void> deleteSavedProduct(Map<String, String> product) async {
    final keys = _productsBox.keys.toList();

    for (final key in keys) {
      final saved = Map<String, String>.from(
        _productsBox.get(key) as Map,
      );

      if (saved['name'] == product['name'] &&
          saved['brand'] == product['brand']) {
        await _productsBox.delete(key);
        return;
      }
    }
  }
}
