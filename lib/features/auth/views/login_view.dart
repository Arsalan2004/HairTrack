import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/login_controller.dart';

/// Login screen for entering HairTrack during Stage 1 local UI flow.
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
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
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: palette.primaryContainer,
                            borderRadius: AppRadius.lgAll,
                          ),
                          child: Icon(
                            Icons.spa_outlined,
                            size: 32,
                            color: palette.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Welcome to ${AppConstants.appName}',
                        style: AppTypography.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Sign in to view your weekly hair photos, comparisons, and treatment records.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: palette.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppCard(
                        padding: AppSpacing.cardPaddingLarge,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: controller.emailController,
                              label: 'Email Address',
                              hintText: 'alex@hairtrack.app',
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
                                if (!text.contains('@') ||
                                    !text.contains('.')) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: controller.passwordController,
                              label: 'Password',
                              hintText: 'Enter your password',
                              obscureText: controller.obscurePassword.value,
                              textInputAction: TextInputAction.done,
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
                                if (val == null || val.isEmpty) {
                                  return 'Password is required';
                                }
                                if (val.length < 6) {
                                  return 'Password must be at least 6 characters';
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
                              label: 'Log In',
                              isLoading: controller.isSubmitting.value,
                              isFullWidth: true,
                              onPressed: controller.login,
                            ),
                            if (controller.isDemoAvailable) ...[
                              const SizedBox(height: AppSpacing.sm),
                              AppButton(
                                label: 'Continue with Demo Account',
                                icon: Icons.person_outline_rounded,
                                variant: AppButtonVariant.tonal,
                                isFullWidth: true,
                                onPressed: controller.isSubmitting.value
                                    ? null
                                    : controller.signInWithDemoAccount,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: AppTypography.bodyMedium.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: controller.openCreateAccount,
                            child: const Text('Create Account'),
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
