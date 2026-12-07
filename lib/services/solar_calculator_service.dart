class ApplianceUsage {
  final String name;
  final double quantity;
  final double wattage;
  final double hours;

  ApplianceUsage({
    required this.name,
    required this.quantity,
    required this.wattage,
    required this.hours,
  });
}

class SolarCalculationResult {
  final double dailyUnits;
  final double monthlyUnits;
  final double solarCapacity;
  final int panelCount;

  SolarCalculationResult({
    required this.dailyUnits,
    required this.monthlyUnits,
    required this.solarCapacity,
    required this.panelCount,
  });
}

class SolarCalculatorService {

  static SolarCalculationResult calculate(
    List<ApplianceUsage> appliances,
  ) {

    double totalDailyWh = 0;

    for (int i = 0; i < appliances.length; i++) {
      double consumption =
          appliances[i].quantity *
          appliances[i].wattage *
          appliances[i].hours;

      totalDailyWh = totalDailyWh + consumption;
    }

    double dailyUnits = totalDailyWh / 1000;

    double monthlyUnits = dailyUnits * 30;

    // Assumptions: 4.5 peak sun hours and 80% system efficiency.
    double solarCapacity = dailyUnits / (4.5 * 0.80);

    // Assuming 550-watt solar panels.
    int panelCount = (solarCapacity * 1000 / 550).ceil();

    return SolarCalculationResult(
      dailyUnits: dailyUnits,
      monthlyUnits: monthlyUnits,
      solarCapacity: solarCapacity,
      panelCount: panelCount,
    );
  }
}
