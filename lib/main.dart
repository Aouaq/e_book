import 'package:ebook_mvp/controller/navigation_controller.dart';
import 'package:ebook_mvp/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/book.dart';
import 'screens/audio_player_screen.dart';
import 'screens/book_details_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/reader_screen.dart';
import 'screens/splash_screen.dart';
import 'services/supabase_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await SupabaseService.init();
  runApp(const ProviderScope(child: EBookApp()));
}

class EBookApp extends StatelessWidget {
  const EBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the navigation controller
    final navController = Get.put(NavigationController());

    return GetMaterialApp(
      title: 'E‑Book MVP',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/scan', page: () => const QrScannerScreen()),
        GetPage(
          name: '/book',
          page: () {
            final book = Get.arguments as Book;
            return BookDetailsScreen(book: book);
          },
        ),
        GetPage(
          name: '/reader',
          page: () {
            final url = Get.parameters['url']!;
            return ReaderScreen(ebookUrl: url);
          },
        ),
        GetPage(
          name: '/audio',
          page: () {
            final url = Get.parameters['url']!;
            final title = Get.parameters['title'] ?? 'Audio';
            return AudioPlayerScreen(audioUrl: url, title: title);
          },
        ),
        GetPage(
          name: '/quiz',
          page: () {
            final book = Get.arguments as Book;
            return QuizScreen(book: book);
          },
        ),
      ],
    );
  }
}
