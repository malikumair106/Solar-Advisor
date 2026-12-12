import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'products_screen.dart';
import 'solar_calculator_screen.dart';
import 'compare_screen.dart';
import 'cost_estimation_screen.dart';
import 'saved_plans_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  static const Color primaryGreen = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color gold = Color(0xFFF4B942);
  static const Color backgroundColor = Color(0xFFF4F8F5);

  void openScreen(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget buildStatCard(IconData icon, String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE3ECE6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildServiceCard(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE3ECE6)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget buildBenefit(IconData icon, String title, String description) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: const Color(0xFFE5F3EB),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryGreen, size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final userName =
        user?.userMetadata?['full_name']?.toString() ??
        user?.email?.split('@').first ??
        'User';

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 15,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F3EB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.solar_power,
                color: primaryGreen,
                size: 23,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'Solar Advisor',
              style: TextStyle(
                color: darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              showMessage('Notifications coming soon!');
            },
            icon: const Icon(Icons.notifications_none, color: darkGreen),
          ),
          const SizedBox(width: 5),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $userName!',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Make smarter decisions for your solar energy needs.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),

              const SizedBox(height: 18),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [primaryGreen, darkGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 0,
                      top: 5,
                      child: Icon(
                        Icons.wb_sunny,
                        color: Colors.white.withValues(alpha: 0.13),
                        size: 85,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'SMART SOLAR SOLUTIONS',
                            style: TextStyle(
                              color: gold,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        const Text(
                          'Power Your Home\nWith Solar Energy',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            height: 1.3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Calculate your energy needs and find the right solar solution.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () {
                            openScreen(const CalculatorScreen());
                          },
                          icon: const Icon(Icons.arrow_forward, size: 15),
                          label: const Text('Calculate Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gold,
                            foregroundColor: darkGreen,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 11,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              buildSectionTitle(
                'Your Solar Overview',
                'Explore your solar planning tools',
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  buildStatCard(
                    Icons.calculate_outlined,
                    'Solar Calculator',
                    'Ready',
                    primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  buildStatCard(
                    Icons.inventory_2_outlined,
                    'Products',
                    'Explore',
                    gold,
                  ),
                  const SizedBox(width: 8),
                  buildStatCard(
                    Icons.bookmark_outline,
                    'Saved Plans',
                    'Manage',
                    primaryGreen,
                  ),
                ],
              ),

              const SizedBox(height: 23),

              buildSectionTitle(
                'Explore Services',
                'Everything you need in one place',
              ),

              const SizedBox(height: 11),

              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 9,
                mainAxisSpacing: 9,
                childAspectRatio: MediaQuery.of(context).size.width > 900
                    ? 3.0
                    : 1.35,
                children: [
                  buildServiceCard(
                    Icons.calculate_outlined,
                    'Solar Calculator',
                    'Calculate energy',
                    primaryGreen,
                    () => openScreen(const CalculatorScreen()),
                  ),
                  buildServiceCard(
                    Icons.solar_power,
                    'Solar Products',
                    'Explore panels',
                    const Color(0xFFD99A20),
                    () => openScreen(const ProductsScreen()),
                  ),
                  buildServiceCard(
                    Icons.compare_arrows,
                    'Compare Products',
                    'Compare items',
                    const Color(0xFF3985B5),
                    () => openScreen(const CompareScreen()),
                  ),
                  buildServiceCard(
                    Icons.currency_rupee,
                    'Cost Estimation',
                    'Estimate cost',
                    const Color(0xFF8B68B5),
                    () => openScreen(const CostEstimationScreen()),
                  ),
                  buildServiceCard(
                    Icons.bookmark_outline,
                    'Saved Plans',
                    'View saved plans',
                    primaryGreen,
                    () => openScreen(const SavedPlansScreen()),
                  ),
                  buildServiceCard(
                    Icons.person_outline,
                    'My Profile',
                    'Manage account',
                    const Color(0xFF3985B5),
                    () => openScreen(const ProfileScreen()),
                  ),
                ],
              ),

              const SizedBox(height: 23),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        elevation: 10,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index == 0) {
            return;
          } else if (index == 1) {
            openScreen(const ProductsScreen());
          } else if (index == 2) {
            openScreen(const SavedPlansScreen());
          } else if (index == 3) {
            openScreen(const ProfileScreen());
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border),
            activeIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
