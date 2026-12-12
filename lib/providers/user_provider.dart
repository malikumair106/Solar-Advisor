import 'package:flutter/foundation.dart';

class UserProvider extends ChangeNotifier {
  String userName;
  String userEmail;

  List<Map<String, dynamic>> selectedAppliances = [];

  double solarSystemSize = 0;

  Map<String, String>? selectedProduct;

  List<Map<String, String>> selectedCompareProducts = [];

  List<Map<String, String>> savedPlans = [];

  UserProvider({this.userName = '', this.userEmail = ''});

  void setUserName(String name) {
    userName = name;
    notifyListeners();
  }

  void setUserEmail(String email) {
    userEmail = email;
    notifyListeners();
  }

  void updateAppliances(List<Map<String, dynamic>> appliances) {
    selectedAppliances = List<Map<String, dynamic>>.from(appliances);
    notifyListeners();
  }

  void setSolarSystemSize(double size) {
    solarSystemSize = size;
    notifyListeners();
  }

  void setSelectedProduct(Map<String, String>? product) {
    selectedProduct = product == null
        ? null
        : Map<String, String>.from(product);
    notifyListeners();
  }

  void setCompareProducts(
    Map<String, String> first,
    Map<String, String> second,
  ) {
    selectedCompareProducts = [
      Map<String, String>.from(first),
      Map<String, String>.from(second),
    ];
    notifyListeners();
  }

  void updateSavedPlans(List<Map<String, String>> plans) {
    savedPlans = plans.map((plan) => Map<String, String>.from(plan)).toList();
    notifyListeners();
  }

  void addSavedPlan(Map<String, String> plan) {
    savedPlans.add(Map<String, String>.from(plan));
    notifyListeners();
  }

  void removeSavedPlan(int index) {
    savedPlans.removeAt(index);
    notifyListeners();
  }
}
