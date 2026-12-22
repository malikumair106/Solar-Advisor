
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  bool isChecking = true;
  bool hasNavigated = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    verifyUser();
  }

  Future<void> verifyUser() async {
    if (hasNavigated) return;

    setState(() {
      isChecking = true;
      errorMessage = null;
    });

    try {
      final session =
          Supabase.instance.client.auth.currentSession;

      if (session == null) {
        throw Exception('No active session found.');
      }

      final response =
          await Supabase.instance.client.auth.getUser();

      if (!mounted) return;

      if (response.user != null) {
        if (hasNavigated) return;

        hasNavigated = true;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      } else {
        setState(() {
          isChecking = false;
          errorMessage = 'User verification failed.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isChecking = false;
        errorMessage =
            'Unable to verify account. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotationTransition(
                turns: _controller,
                child: Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF22D3A5)
                        .withOpacity(0.12),
                    border: Border.all(
                      color: const Color(0xFF22D3A5),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.wb_sunny_rounded,
                    color: Color(0xFF22D3A5),
                    size: 65,
                  ),
                ),
              ),
              const SizedBox(height: 35),
              const Text(
                'Solar Advisor',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isChecking
                    ? 'Preparing Your Solar Dashboard...'
                    : errorMessage ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFB8C3D9),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 30),
              if (isChecking)
                const SizedBox(
                  width: 180,
                  child: LinearProgressIndicator(
                    minHeight: 5,
                    backgroundColor: Color(0xFF253047),
                    color: Color(0xFF22D3A5),
                  ),
                )
              else
                ElevatedButton(
                  onPressed: verifyUser,
                  child: const Text('Try Again'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
