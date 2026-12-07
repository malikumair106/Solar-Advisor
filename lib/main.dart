import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local Hive database
  await Hive.initFlutter();
  await Hive.openBox('savedPlans');

  // Initialize Supabase cloud database
  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const SolarAdvisorApp());
}

class SolarAdvisorApp extends StatelessWidget {
  const SolarAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Solar Advisor',
      theme: AppTheme.lightTheme,
      home: const AuthScreen(),
    );
  }
}
