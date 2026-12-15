import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Displays consistent floating Material 3 feedback banners without interfering with routes.
abstract final class AppFeedback {
  static void showMessage(String message, {BuildContext? context}) {
    final targetContext = context ?? Get.context;
    if (targetContext == null) return;
    final messenger = ScaffoldMessenger.maybeOf(targetContext);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
