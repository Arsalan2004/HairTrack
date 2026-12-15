import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

/// Root GetX application widget configuring Light/Dark themes, bindings, and routes.
class HairTrackApp extends StatelessWidget {
  const HairTrackApp({
    super.key,
    this.initialRoute = AppRoutes.login,
    this.initialBinding,
  });

  final String initialRoute;

  /// Root dependency binding. Defaults to the local in-memory [InitialBinding]
  /// (used by tests); `main.dart` passes the Supabase binding from Stage 2.
  final Bindings? initialBinding;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      initialBinding: initialBinding ?? InitialBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
