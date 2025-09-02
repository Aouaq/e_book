import 'package:ebook_mvp/controller/navigation_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Use GetX NavigationController to navigate
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        final navController = Get.find<NavigationController>();
        navController.toScan(); // Navigate to scan screen
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_rounded, size: 64),
            SizedBox(height: 12),
            Text('E‑Book', style: TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
