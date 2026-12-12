import 'package:material_ui/material_ui.dart';

class CostEstimationScreen extends StatefulWidget {
  const CostEstimationScreen({super.key});

  @override
  State<CostEstimationScreen> createState() => _CostEstimationScreenState();
}

class _CostEstimationScreenState extends State<CostEstimationScreen> {
  final TextEditingController panelController =
      TextEditingController(text: '0');

  final TextEditingController inverterController =
      TextEditingController(text: '0');

  final TextEditingController batteryController =
      TextEditingController(text: '0');

  final TextEditingController accessoriesController =
      TextEditingController(text: '0');

  final TextEditingController installationController =
      TextEditingController(text: '0');

  double totalCost = 0;
  bool hasCalculated = false;

  double getAmount(TextEditingController controller) {
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  void calculateCost() {
    final controllers = [
      panelController,
      inverterController,
      batteryController,
      accessoriesController,
      installationController,
    ];

    for (final controller in controllers) {
      final value = controller.text.trim();

      if (value.isEmpty || double.tryParse(value) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid costs in all fields.'),
          ),
        );
        return;
      }

      if (double.parse(value) < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cost cannot be negative.')),
        );
        return;
      }
    }

    setState(() {
      totalCost = controllers.fold(
        0,
        (sum, controller) => sum + getAmount(controller),
      );
      hasCalculated = true;
    });
  }

  Widget costField(String title, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: title,
          prefixText: 'Rs. ',
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget breakdownRow(String title, double amount) {
    final percentage =
        totalCost > 0 ? (amount / totalCost) * 100 : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(title)),
              Text(
                'Rs. ${amount.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 5),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey.shade200,
            color: Colors.green,
          ),
          const SizedBox(height: 3),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    panelController.dispose();
    inverterController.dispose();
    batteryController.dispose();
    accessoriesController.dispose();
    installationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cost Estimation'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter Solar System Costs',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Enter estimated prices in Pakistani Rupees (PKR).'),
            const SizedBox(height: 22),
            costField('Solar Panels Cost', panelController),
            costField('Inverter Cost', inverterController),
            costField('Battery Cost', batteryController),
            costField('Accessories Cost', accessoriesController),
            costField('Installation Charges', installationController),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: calculateCost,
                child: const Text('Calculate Total Cost'),
              ),
            ),
            const SizedBox(height: 25),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Total Estimated Cost',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Rs. ${totalCost.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 25,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This is an estimate based on the prices you enter.',
                      textAlign: TextAlign.center,
                    ),
                    if (hasCalculated) ...[
                      const Divider(height: 30),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Cost Breakdown',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      breakdownRow(
                        'Solar Panels',
                        getAmount(panelController),
                      ),
                      breakdownRow(
                        'Inverter',
                        getAmount(inverterController),
                      ),
                      breakdownRow(
                        'Battery',
                        getAmount(batteryController),
                      ),
                      breakdownRow(
                        'Accessories',
                        getAmount(accessoriesController),
                      ),
                      breakdownRow(
                        'Installation',
                        getAmount(installationController),
                      ),
                    ],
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
