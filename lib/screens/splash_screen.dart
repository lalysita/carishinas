import 'dart:async';
import 'package:flutter/material.dart';
import 'main_navigator.dart';
import '../theme/app_colors.dart';

// --- 3. Pantalla Splash ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Inicia el temporizador
    _startTimer();
  }

  void _startTimer() {
    // Espera 3 segundos
    Timer(const Duration(seconds: 3), () {
      // Navega a la pantalla principal (MainNavigator)
      // Usamos pushReplacement para que el usuario no pueda "volver" al splash
      if (mounted) {
        // Verifica que el widget todavía esté en pantalla
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (ctx) => const MainNavigator()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color.fromARGB(255, 252, 228, 75),
                    const Color.fromARGB(255, 43, 144, 226),
                    const Color.fromARGB(255, 236, 0, 27),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.restaurant_menu, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              'Carishinas',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: AppColors.blue,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              'Sabores del Ecuador',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
