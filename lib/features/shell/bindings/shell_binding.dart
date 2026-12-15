import 'package:get/get.dart';

import '../../comparison/bindings/comparison_binding.dart';
import '../../dashboard/bindings/dashboard_binding.dart';
import '../../photo_tracking/bindings/photo_timeline_binding.dart';
import '../../reports/bindings/reports_binding.dart';
import '../../treatment/bindings/treatment_binding.dart';
import '../controllers/shell_controller.dart';

/// Registers dependencies required by the main bottom navigation shell.
class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShellController>(ShellController.new);
    DashboardBinding().dependencies();
    PhotoTimelineBinding().dependencies();
    ComparisonBinding().dependencies();
    TreatmentBinding().dependencies();
    ReportsBinding().dependencies();
  }
}
