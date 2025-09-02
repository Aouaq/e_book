import 'package:ebook_mvp/models/book.dart';
import 'package:get/get.dart';

class NavigationController extends GetxController {
  // Navigate to a route by name
  void toSplash() => Get.toNamed('/splash');
  void toScan() => Get.toNamed('/scan');
  void toBookDetails(Book book) => Get.toNamed('/book', arguments: book);
  void toReader(String url) => Get.toNamed('/reader', parameters: {'url': url});
  void toAudio(String url, String title) =>
      Get.toNamed('/audio', parameters: {'url': url, 'title': title});
  void toQuiz(Book book) => Get.toNamed('/quiz', arguments: book);
}
