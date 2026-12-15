import 'package:get/get.dart';

import '../../features/auth/bindings/login_binding.dart';
import '../../features/auth/bindings/register_binding.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/register_view.dart';
import '../../features/doctor_visits/bindings/doctor_visit_detail_binding.dart';
import '../../features/doctor_visits/bindings/doctor_visit_form_binding.dart';
import '../../features/doctor_visits/views/doctor_visit_detail_view.dart';
import '../../features/doctor_visits/views/doctor_visit_form_view.dart';
import '../../features/medication/bindings/medication_form_binding.dart';
import '../../features/medication/views/medication_form_view.dart';
import '../../features/photo_tracking/bindings/photo_session_detail_binding.dart';
import '../../features/photo_tracking/bindings/photo_session_form_binding.dart';
import '../../features/photo_tracking/views/photo_session_detail_view.dart';
import '../../features/photo_tracking/views/photo_session_form_view.dart';
import '../../features/settings/bindings/settings_binding.dart';
import '../../features/settings/views/settings_view.dart';
import '../../features/shell/bindings/shell_binding.dart';
import '../../features/shell/views/shell_view.dart';
import '../../features/treatment/bindings/treatment_detail_binding.dart';
import '../../features/treatment/bindings/treatment_form_binding.dart';
import '../../features/treatment/views/treatment_detail_view.dart';
import '../../features/treatment/views/treatment_form_view.dart';
import 'app_routes.dart';

/// Application route table mapped to GetX pages and bindings.
abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
      name: AppRoutes.login,
      page: LoginView.new,
      binding: LoginBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.register,
      page: RegisterView.new,
      binding: RegisterBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.shell,
      page: ShellView.new,
      binding: ShellBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.photoSessionForm,
      page: PhotoSessionFormView.new,
      binding: PhotoSessionFormBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.photoSessionDetail,
      page: PhotoSessionDetailView.new,
      binding: PhotoSessionDetailBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.treatmentForm,
      page: TreatmentFormView.new,
      binding: TreatmentFormBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.treatmentDetail,
      page: TreatmentDetailView.new,
      binding: TreatmentDetailBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.medicationForm,
      page: MedicationFormView.new,
      binding: MedicationFormBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.doctorVisitForm,
      page: DoctorVisitFormView.new,
      binding: DoctorVisitFormBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.doctorVisitDetail,
      page: DoctorVisitDetailView.new,
      binding: DoctorVisitDetailBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.settings,
      page: SettingsView.new,
      binding: SettingsBinding(),
    ),
  ];
}
