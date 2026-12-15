import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/repositories/auth_repository.dart';

/// Manages Login form state, validation, and local Stage 1 sign-in flow.
class LoginController extends GetxController {
  LoginController(this._authRepository);

  final AuthRepository _authRepository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool obscurePassword = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<bool> login() async {
    errorMessage.value = null;
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    isSubmitting.value = true;
    try {
      await _authRepository.signIn(
        email: emailController.text,
        password: passwordController.text,
      );
      Get.offAllNamed<void>(AppRoutes.shell);
      return true;
    } on AuthFailure catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Could not sign in. Please try again.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Only the local in-memory repository has a demo account.
  bool get isDemoAvailable => _authRepository.isDemoAvailable;

  Future<void> signInWithDemoAccount() async {
    errorMessage.value = null;
    isSubmitting.value = true;
    try {
      await _authRepository.signInWithDemo();
      Get.offAllNamed<void>(AppRoutes.shell);
    } on AuthFailure catch (error) {
      errorMessage.value = error.message;
    } finally {
      isSubmitting.value = false;
    }
  }

  void openCreateAccount() {
    Get.toNamed<void>(AppRoutes.register);
  }
}
