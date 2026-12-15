import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../data/repositories/auth_repository.dart';

/// Manages Create Account form state, validation, and local Stage 1 registration.
class RegisterController extends GetxController {
  RegisterController(this._authRepository);

  final AuthRepository _authRepository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  Future<bool> createAccount() async {
    errorMessage.value = null;
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    isSubmitting.value = true;
    try {
      final user = await _authRepository.signUp(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
      );
      Get.offAllNamed<void>(AppRoutes.shell);
      AppFeedback.showMessage('Welcome to HairTrack, ${user.name}!');
      return true;
    } on AuthException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Could not create account. Please try again.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void backToLogin() {
    Get.back<void>();
  }
}
