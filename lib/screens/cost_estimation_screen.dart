import 'package:material_ui/material_ui.dart';

class CostEstimationScreen extends StatefulWidget {
  const CostEstimationScreen({super.key});

  @override
  State<CostEstimationScreen> createState() =>
      _CostEstimationScreenState();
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

  double getAmount(TextEditingController controller) {
    return double.tryParse(controller.text) ?? 0;
  }

  void calculateCost() {
    final panel = getAmount(panelController);
    final inverter = getAmount(inverterController);
    final battery = getAmount(batteryController);
    final accessories = getAmount(accessoriesController);
    final installation = getAmount(installationController);

    if ([panel, inverter, battery, accessories, installation]
        .any((amount) => amount < 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cost cannot be negative.'),
        ),
      );
      return;
    }

    setState(() {
      totalCost =
          panel + inverter + battery + accessories + installation;
    });
  }

  Widget costField(
    String title,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        decoration: InputDecoration(
          labelText: title,
          prefixText: 'Rs. ',
          border: const OutlineInputBorder(),
        ),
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
            const Text(
              'Enter estimated prices in Pakistani Rupees (PKR).',
            ),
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
