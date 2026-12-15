import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_bar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/register_controller.dart';

/// Account creation screen storing a local user profile during Stage 1.
class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: const HairTrackAppBar(
        title: 'Create Account',
        subtitle: 'Set up your personal tracker',
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: controller.formKey,
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Start Your HairTrack Journey',
                        style: AppTypography.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Your account details are kept locally in memory during Stage 1.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: AppSpacing.cardPaddingLarge,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: controller.nameController,
                              label: 'Full Name *',
                              hintText: 'e.g. Jordan Taylor',
                              textInputAction: TextInputAction.next,
                              prefixIcon: const Icon(
                                Icons.person_outline_rounded,
                                size: 18,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Enter your name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.emailController,
                              label: 'Email Address *',
                              hintText: 'you@example.com',
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                size: 18,
                              ),
                              validator: (val) {
                                final text = val?.trim() ?? '';
                                if (text.isEmpty) {
                                  return 'Enter your email address';
                                }
                                if (!text.contains('@') || !text.contains('.')) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.passwordController,
                              label: 'Password *',
                              hintText: 'At least 6 characters',
                              obscureText: controller.obscurePassword.value,
                              textInputAction: TextInputAction.next,
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                                size: 18,
                              ),
                              suffixIcon: IconButton(
                                tooltip: controller.obscurePassword.value
                                    ? 'Show password'
                                    : 'Hide password',
                                icon: Icon(
                                  controller.obscurePassword.value
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: controller.togglePasswordVisibility,
                              ),
                              validator: (val) {
                                if (val == null || val.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.confirmPasswordController,
                              label: 'Confirm Password *',
                              hintText: 'Re-enter your password',
                              obscureText:
                                  controller.obscureConfirmPassword.value,
                              textInputAction: TextInputAction.done,
                              prefixIcon: const Icon(
                                Icons.lock_reset_outlined,
                                size: 18,
                              ),
                              suffixIcon: IconButton(
                                tooltip:
                                    controller.obscureConfirmPassword.value
                                        ? 'Show confirm password'
                                        : 'Hide confirm password',
                                icon: Icon(
                                  controller.obscureConfirmPassword.value
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed:
                                    controller.toggleConfirmPasswordVisibility,
                              ),
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return 'Confirm your password';
                                }
                                if (val != controller.passwordController.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
                            ),
                            if (controller.errorMessage.value != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: palette.errorContainer,
                                  borderRadius: AppRadius.mdAll,
                                  border: Border.all(
                                    color: palette.error.withAlpha(90),
                                  ),
                                ),
                                child: Text(
                                  controller.errorMessage.value!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: palette.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: 'Create Account',
                              isLoading: controller.isSubmitting.value,
                              isFullWidth: true,
                              onPressed: controller.createAccount,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Already have an account?',
                            style: AppTypography.bodyMedium.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: controller.backToLogin,
                            child: const Text('Log In'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
