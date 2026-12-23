import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../products/home_screen.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), _go);
  }

  Future<void> _go() async {
    Widget next = const LoginScreen();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await user.reload();
      } catch (_) {}
      final fresh = FirebaseAuth.instance.currentUser;
      if (fresh != null) {
        next = fresh.emailVerified ? const HomeScreen() : const VerifyEmailScreen();
      }
    }
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F766E),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.loop, size: 56, color: Color(0xFF0F766E)),
            ),
            const SizedBox(height: 20),
            const Text(
              'StudyLoop',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Buy. Sell. Reuse.',
              style: TextStyle(fontSize: 16, color: Color(0xFFCCFBF1)),
            ),
          ],
        ),
      ),
    );
  }
}
