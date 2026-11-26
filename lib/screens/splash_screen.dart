import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:pocket_tracker/screens/dashboard_screen.dart';
import 'package:pocket_tracker/screens/login_screen.dart';
import 'package:pocket_tracker/services/auth_service.dart';
import 'package:pocket_tracker/widgets/pocket_tracker_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _openLoginScreen();
  }

  Future<void> _openLoginScreen() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    final user = kIsWeb ? null : await AuthService.instance.getCurrentUser();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) {
          if (user == null) return const LoginScreen();
          return DashboardScreen(user: user);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          builder: (context, opacity, child) {
            return Opacity(opacity: opacity, child: child);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PocketTrackerLogo(size: 88),
              const SizedBox(height: 24),
              Text(
                'PocketTracker',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Track your money, secure your future.',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(strokeWidth: 3, color: green),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
