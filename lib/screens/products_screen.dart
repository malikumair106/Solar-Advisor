import 'package:material_ui/material_ui.dart';

import 'product_details_screen.dart';
import 'saved_products_screen.dart';

import 'package:provider/provider.dart';

import '../providers/user_provider.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String selectedCategory = 'All';

  final List<Map<String, String>> products = [
    {
      'name': 'LONGi Solar Panel',
      'category': 'Panels',
      'brand': 'LONGi',
      'capacity': '550 W',
      'price': 'Price to be updated',
      'description': 'High-capacity solar panel for residential systems.',
    },
    {
      'name': 'Jinko Solar Panel',
      'category': 'Panels',
      'brand': 'Jinko Solar',
      'capacity': '550 W',
      'price': 'Price to be updated',
      'description': 'Solar panel option for home installations.',
    },
    {
      'name': 'Growatt Inverter',
      'category': 'Inverters',
      'brand': 'Growatt',
      'capacity': '5 kW',
      'price': 'Price to be updated',
      'description': 'Converts solar DC power into AC electricity.',
    },
    {
      'name': 'Huawei Inverter',
      'category': 'Inverters',
      'brand': 'Huawei',
      'capacity': '5 kW',
      'price': 'Price to be updated',
      'description': 'Residential solar inverter option.',
    },
    {
      'name': 'Pylontech Battery',
      'category': 'Batteries',
      'brand': 'Pylontech',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
      'description': 'Battery storage option for backup power.',
    },
    {
      'name': 'Dyness Battery',
      'category': 'Batteries',
      'brand': 'Dyness',
      'capacity': '5 kWh',
      'price': 'Price to be updated',
      'description': 'Energy storage option for solar systems.',
    },
  ];

  List<Map<String, String>> get filteredProducts {
    if (selectedCategory == 'All') {
      return products;
    }

    return products.where((product) {
      return product['category'] == selectedCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solar Products'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Saved Products',
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SavedProductsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Explore Solar Products',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 8,
              children: ['All', 'Panels', 'Inverters', 'Batteries'].map((
                category,
              ) {
                return ChoiceChip(
                  label: Text(category),
                  selected: selectedCategory == category,
                  selectedColor: Colors.green.shade200,
                  onSelected: (selected) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final product = filteredProducts[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      context.read<UserProvider>().setSelectedProduct(product);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProductDetailsScreen(product: product),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['category']!,
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            product['name']!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Brand: ${product['brand']}'),
                          Text('Capacity: ${product['capacity']}'),
                          Text('Estimated Price: ${product['price']}'),
                          const SizedBox(height: 8),
                          Text(product['description']!),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap to view details',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

