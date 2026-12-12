import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final List<Map<String, String>> products = [
    {
      'name': 'LONGi Solar Panel',
      'category': 'Panel',
      'brand': 'LONGi',
      'capacity': '550 W',
      'price': 'Price to be updated',
    },
    {
      'name': 'Jinko Solar Panel',
      'category': 'Panel',
      'brand': 'Jinko Solar',
      'capacity': '550 W',
      'price': 'Price to be updated',
    },
    {
      'name': 'Growatt Inverter',
      'category': 'Inverter',
      'brand': 'Growatt',
      'capacity': '5 kW',
      'price': 'Price to be updated',
    },
    {
      'name': 'Huawei Inverter',
      'category': 'Inverter',
      'brand': 'Huawei',
      'capacity': '5 kW',
      'price': 'Price to be updated',
    },
    {
      'name': 'Pylontech Battery',
      'category': 'Battery',
      'brand': 'Pylontech',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
    },
    {
      'name': 'Dyness Battery',
      'category': 'Battery',
      'brand': 'Dyness',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
    },
  ];

  String firstProductName = 'LONGi Solar Panel';
  String secondProductName = 'Jinko Solar Panel';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        saveComparison();
      }
    });
  }

  Map<String, String> get firstProduct {
    return products.firstWhere(
      (product) => product['name'] == firstProductName,
    );
  }

  Map<String, String> get secondProduct {
    return products.firstWhere(
      (product) => product['name'] == secondProductName,
    );
  }

  void saveComparison() {
    context.read<UserProvider>().setCompareProducts(
      firstProduct,
      secondProduct,
    );
  }

  Widget comparisonRow(String title, String first, String second) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(flex: 2, child: Text(first, textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text(second, textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compare Products'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Products to Compare',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            const Text('First Product'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: firstProductName,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: products.map((product) {
                return DropdownMenuItem<String>(
                  value: product['name'],
                  child: Text(product['name']!),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    firstProductName = value;
                  });
                  saveComparison();
                }
              },
            ),
            const SizedBox(height: 18),
            const Text('Second Product'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: secondProductName,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: products.map((product) {
                return DropdownMenuItem<String>(
                  value: product['name'],
                  child: Text(product['name']!),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    secondProductName = value;
                  });
                  saveComparison();
                }
              },
            ),
            const SizedBox(height: 28),
            const Text(
              'Comparison Results',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    comparisonRow('Specification', 'Product 1', 'Product 2'),
                    const Divider(),
                    comparisonRow(
                      'Name',
                      firstProduct['name']!,
                      secondProduct['name']!,
                    ),
                    const Divider(),
                    comparisonRow(
                      'Category',
                      firstProduct['category']!,
                      secondProduct['category']!,
                    ),
                    const Divider(),
                    comparisonRow(
                      'Brand',
                      firstProduct['brand']!,
                      secondProduct['brand']!,
                    ),
                    const Divider(),
                    comparisonRow(
                      'Capacity',
                      firstProduct['capacity']!,
                      secondProduct['capacity']!,
                    ),
                    const Divider(),
                    comparisonRow(
                      'Price',
                      firstProduct['price']!,
                      secondProduct['price']!,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Note: Product specifications and prices are sample catalogue data. Verify actual model specifications and market prices before making a purchase.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
