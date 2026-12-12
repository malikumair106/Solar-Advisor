class ApplianceModel {
  final String id;
  final String name;
  final String category;
  final int quantity;
  final double wattage;
  final double hours;

  ApplianceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.wattage,
    required this.hours,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'quantity': quantity,
      'wattage': wattage,
      'hours': hours,
    };
  }

  factory ApplianceModel.fromMap(Map<String, dynamic> map) {
    return ApplianceModel(
      id: map['id'].toString(),
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      quantity: (map['quantity'] as num).toInt(),
      wattage: (map['wattage'] as num).toDouble(),
      hours: (map['hours'] as num).toDouble(),
    );
  }
}
