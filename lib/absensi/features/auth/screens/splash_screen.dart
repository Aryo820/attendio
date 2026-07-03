import 'package:flutter/material.dart';

import '../../../core/router/app_router.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../di.dart';

/// Layar awal: cek token lalu arahkan ke home atau login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final loggedIn = await getIt<AuthRepository>().isLoggedIn();
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacementNamed(loggedIn ? Routes.home : Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fingerprint, size: 96, color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Attendio',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
