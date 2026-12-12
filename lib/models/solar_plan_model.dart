import 'appliance_model.dart';

class SolarPlanModel {
  final String id;
  final String userId;
  final List<ApplianceModel> appliances;
  final double totalLoad;
  final double dailyUnits;
  final double solarCapacity;
  final int panelCount;
  final DateTime createdAt;

  SolarPlanModel({
    required this.id,
    required this.userId,
    required this.appliances,
    required this.totalLoad,
    required this.dailyUnits,
    required this.solarCapacity,
    required this.panelCount,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'appliances': appliances.map((item) => item.toMap()).toList(),
      'total_load': totalLoad,
      'daily_units': dailyUnits,
      'solar_capacity': solarCapacity,
      'panel_count': panelCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SolarPlanModel.fromMap(Map<String, dynamic> map) {
    return SolarPlanModel(
      id: map['id'].toString(),
      userId: map['user_id']?.toString() ?? '',
      appliances: (map['appliances'] as List? ?? [])
          .map(
            (item) => ApplianceModel.fromMap(Map<String, dynamic>.from(item)),
          )
          .toList(),
      totalLoad: (map['total_load'] as num).toDouble(),
      dailyUnits: (map['daily_units'] as num).toDouble(),
      solarCapacity: (map['solar_capacity'] as num).toDouble(),
      panelCount: (map['panel_count'] as num).toInt(),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
