import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:turn_page_transition/turn_page_transition.dart';

class ReaderScreen extends StatefulWidget {
  final String ebookUrl;
  const ReaderScreen({super.key, required this.ebookUrl});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  PdfDocument? _pdf;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      // Download file
      final response = await http.get(Uri.parse(widget.ebookUrl));
      if (response.statusCode != 200) {
        throw Exception("Failed to download PDF");
      }

      // Save to temp
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp.pdf');
      await file.writeAsBytes(response.bodyBytes);

      // Open PDF
      final pdf = await PdfDocument.openFile(file.path);

      setState(() {
        _pdf = pdf;
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Error loading PDF: $e");
      setState(() {
        _error = "Failed to load PDF";
        _loading = false;
      });
    }
  }

  Future<ImageProvider?> _renderPage(int pageIndex) async {
    if (_pdf == null) return null;

    try {
      final page = await _pdf!.getPage(pageIndex + 1);
      final pageImage = await page.render(
        width: page.width,
        height: page.height,
        format: PdfPageImageFormat.png,
      );
      await page.close();
      return pageImage != null ? MemoryImage(pageImage.bytes) : null;
    } catch (e) {
      debugPrint("❌ Error rendering page $pageIndex: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Reader")),
        body: Center(child: Text(_error!)),
      );
    }

    final int pageCount = _pdf?.pagesCount ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text("Reader")),
      body: TurnPageView.builder(
        itemCount: pageCount,
        itemBuilder: (context, index) {
          return FutureBuilder<ImageProvider?>(
            future: _renderPage(index),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData) {
                return const Center(child: Text("Error rendering page"));
              }
              return Image(image: snapshot.data!);
            },
          );
        },
        overleafColorBuilder: (index) {
          if (pageCount <= 1) return Colors.grey.shade100;

          final t = index / (pageCount - 1);

          final colors = [
            Colors.grey.shade50,   // almost white
            Colors.grey.shade100,  // light paper
            Colors.grey.shade200,  // inner shade
            Colors.grey.shade300,  // deeper shadow
          ];

          if (t < 0.33) {
            return Color.lerp(colors[0], colors[1], t / 0.33)!;
          } else if (t < 0.66) {
            return Color.lerp(colors[1], colors[2], (t - 0.33) / 0.33)!;
          } else {
            return Color.lerp(colors[2], colors[3], (t - 0.66) / 0.34)!;
          }
        },
        overleafBorderColorBuilder: (index) {
          final t = pageCount <= 1 ? 0.0 : index / (pageCount - 1);
          return Color.lerp(Colors.black12, Colors.black38, t)!;
        },
        animationTransitionPoint: 0.5,
      ),
    );
  }
}
