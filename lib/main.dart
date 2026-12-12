import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'config/supabase_config.dart';
import 'providers/user_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('savedPlans');
  await Hive.openBox('savedProducts');

  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final user = Supabase.instance.client.auth.currentUser;
  final email = user?.email ?? '';

  final initialName =
      user?.userMetadata?['full_name']?.toString() ??
      (email.contains('@') ? email.split('@')[0] : '');

  runApp(
    ChangeNotifierProvider(
      create: (_) => UserProvider(userName: initialName, userEmail: email),
      child: const SolarAdvisorApp(),
    ),
  );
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

