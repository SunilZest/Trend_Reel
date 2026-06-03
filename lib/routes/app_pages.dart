import 'package:get/get.dart';
import '../views/root_view.dart';
import '../views/add_reel_view.dart';

class AppPages {
  static final pages = [
    GetPage(name: '/', page: () => const RootView()),
    GetPage(name: '/add', page: () => const AddReelView()),
  ];
}
