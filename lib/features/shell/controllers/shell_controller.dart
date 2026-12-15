import 'package:get/get.dart';

/// Manages active bottom-navigation tab state for the main application shell.
class ShellController extends GetxController {
  static const int tabCount = 5;

  final RxInt currentIndex = 0.obs;

  /// Switches the active bottom navigation tab if [index] is valid and changed.
  void changeTab(int index) {
    if (index < 0 || index >= tabCount || index == currentIndex.value) {
      return;
    }
    currentIndex.value = index;
  }
}
