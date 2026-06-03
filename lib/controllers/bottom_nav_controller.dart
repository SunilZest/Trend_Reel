import 'package:get/get.dart';

class BottomNavController extends GetxController {
  final index = 1.obs; // default to Reels

  void setIndex(int i) => index.value = i;
}
