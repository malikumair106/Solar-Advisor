import 'package:material_ui/material_ui.dart';

import '../database/hive_database.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, String> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final HiveDatabase database = HiveDatabase();

  bool isSaved = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    checkSavedStatus();
  }

  void checkSavedStatus() {
    isSaved = database.isProductSaved(widget.product);
    isLoading = false;
  }

  Future<void> toggleSaveProduct() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      if (isSaved) {
        await database.deleteSavedProduct(widget.product);
        isSaved = false;
      } else {
        final added = await database.addSavedProduct(widget.product);

        if (!added) {
          isSaved = true;
        } else {
          isSaved = true;
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSaved
                ? 'Product saved successfully!'
                : 'Product removed from saved products.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.solar_power,
                size: 90,
                color: Colors.green.shade700,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.product['category'] ?? 'Solar Product',
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.product['name'] ?? 'Product Name',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Product Specifications',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            detailRow('Brand', widget.product['brand'] ?? 'Not available'),
            detailRow(
              'Capacity',
              widget.product['capacity'] ?? 'Not available',
            ),
            detailRow('Price', widget.product['price'] ?? 'Not available'),
            const SizedBox(height: 20),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.product['description'] ?? 'No description available.',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : toggleSaveProduct,
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                ),
                label: Text(
                  isLoading
                      ? 'Please wait...'
                      : isSaved
                          ? 'Remove Saved Product'
                          : 'Save Product',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSaved ? Colors.grey.shade700 : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Flexible(
            child: Text(value, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
