import 'package:ebook_mvp/controller/navigation_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/book.dart';
import '../services/supabase_service.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _handling = false;
  bool _torchOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Scanner', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(0, 0, 0, 0.5),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Center(
              child: Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          onPressed: () => Get.back(),
        ),
        actions: const [Icon(Icons.more_vert, color: Colors.white)],
      ),
      body: Stack(
        children: [
          /// Camera Scanner
          MobileScanner(
            fit: BoxFit.cover,
            onDetect: (capture) async {
              if (_handling) return;
              _handling = true;
              try {
                final code = capture.barcodes.isNotEmpty
                    ? capture.barcodes.first.rawValue
                    : null;
                if (code == null) return;

                final bookId = _extractBookId(code);
                if (bookId == null) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invalid QR')),
                    );
                  }
                  _handling = false;
                  return;
                }

                final book = await SupabaseService.fetchBookById(bookId);
                if (book == null) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Book not found')),
                    );
                  }
                  _handling = false;
                  return;
                }

                // Use GetX navigation
                if (mounted) {
                  final navController = Get.find<NavigationController>();
                  navController.toBookDetails(book);
                }
              } finally {
                _handling = false;
              }
            },
          ),

          /// Overlay design
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.circle, color: Colors.orange, size: 10),
                    SizedBox(width: 8),
                    Text(
                      "Scanning for objects...",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Position object\nwithin frame",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),

          /// Bottom controls
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton(
                    heroTag: "flash",
                    backgroundColor: Colors.orange,
                    onPressed: () {
                      setState(() => _torchOn = !_torchOn);
                    },
                    child: Icon(
                      _torchOn ? Icons.flash_on : Icons.flash_off,
                      color: Colors.white,
                    ),
                  ),
                  FloatingActionButton(
                    heroTag: "capture",
                    backgroundColor: Colors.white,
                    onPressed: () {},
                    child: const Icon(Icons.camera_alt, color: Colors.black),
                  ),
                  FloatingActionButton(
                    heroTag: "gallery",
                    backgroundColor: Colors.cyan,
                    onPressed: () {},
                    child: const Icon(Icons.photo, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _extractBookId(String raw) {
    final uuidRegex = RegExp(r"[0-9a-fA-F-]{36}");
    final match = uuidRegex.firstMatch(raw);
    return match?.group(0);
  }
}
