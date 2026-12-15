import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../comparison/views/comparison_view.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../../photo_tracking/views/photo_timeline_view.dart';
import '../../reports/views/reports_view.dart';
import '../../treatment/views/treatment_view.dart';
import '../controllers/shell_controller.dart';

/// Root five-tab navigation shell preserving per-tab state via [IndexedStack].
class ShellView extends GetView<ShellController> {
  const ShellView({super.key});

  static const List<Widget> _pages = [
    DashboardView(),
    PhotoTimelineView(),
    ComparisonView(),
    TreatmentView(),
    ReportsView(),
  ];

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: AppConstants.navHome,
    ),
    NavigationDestination(
      icon: Icon(Icons.photo_library_outlined),
      selectedIcon: Icon(Icons.photo_library_rounded),
      label: AppConstants.navPhotos,
    ),
    NavigationDestination(
      icon: Icon(Icons.compare_outlined),
      selectedIcon: Icon(Icons.compare_rounded),
      label: AppConstants.navCompare,
    ),
    NavigationDestination(
      icon: Icon(Icons.medical_services_outlined),
      selectedIcon: Icon(Icons.medical_services_rounded),
      label: AppConstants.navTreatment,
    ),
    NavigationDestination(
      icon: Icon(Icons.description_outlined),
      selectedIcon: Icon(Icons.description_rounded),
      label: AppConstants.navReports,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: _pages,
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: palette.divider),
            ),
          ),
          child: NavigationBar(
            selectedIndex: controller.currentIndex.value,
            onDestinationSelected: controller.changeTab,
            destinations: _destinations,
          ),
        ),
      ),
    );
  }
}
