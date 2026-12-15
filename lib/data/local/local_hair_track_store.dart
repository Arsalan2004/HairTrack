import 'package:get/get.dart';

import '../models/auth_user_model.dart';
import '../models/doctor_visit_model.dart';
import '../models/medication_log_model.dart';
import '../models/photo_category.dart';
import '../models/photo_session_model.dart';
import '../models/treatment_model.dart';
import '../models/user_profile_model.dart';

/// In-memory Stage 1 data store holding local dummy data across features.
class LocalHairTrackStore {
  LocalHairTrackStore({
    DateTime? referenceDate,
    bool seedDummyData = true,
    bool seedSignedInUser = false,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final demoUser = AuthUserModel(
      id: 'user_demo',
      name: 'Alex',
      email: 'alex@hairtrack.app',
      createdAt: today.subtract(const Duration(days: 84)),
    );
    registeredAccounts[demoUser.email] = (
      user: demoUser,
      password: 'password123',
    );
    if (seedSignedInUser) {
      currentUser.value = demoUser;
    }

    profile = UserProfileModel(
      name: 'Alex',
      treatmentStartDate: today.subtract(const Duration(days: 84)),
      nextReminderDate: today.add(const Duration(days: 3)),
      reminderScheduleLabel: 'Every Sunday · 9:00 AM',
    ).obs;

    if (seedDummyData) {
      sessions.assignAll(_buildDummySessions(today));
      treatments.assignAll(_buildDummyTreatments(today));
      medicationLogs.assignAll(_buildDummyMedicationLogs(today));
      doctorVisits.assignAll(_buildDummyDoctorVisits(today));
    }
  }

  final Rxn<AuthUserModel> currentUser = Rxn<AuthUserModel>();
  final Map<String, ({AuthUserModel user, String password})>
  registeredAccounts = {};

  late final Rx<UserProfileModel> profile;
  final RxList<PhotoSessionModel> sessions = <PhotoSessionModel>[].obs;
  final RxList<TreatmentModel> treatments = <TreatmentModel>[].obs;
  final RxList<MedicationLogModel> medicationLogs = <MedicationLogModel>[].obs;
  final RxList<DoctorVisitModel> doctorVisits = <DoctorVisitModel>[].obs;

  static List<PhotoSessionModel> _buildDummySessions(DateTime today) {
    return [
      PhotoSessionModel(
        id: 'session_wk_12',
        date: today.subtract(const Duration(days: 4)),
        weekNumber: 12,
        photos: const {
          PhotoCategory.crown: 'assets/images/samples/week12_crown.png',
          PhotoCategory.front: 'assets/images/samples/week12_front.png',
          PhotoCategory.left: 'assets/images/samples/week12_left.png',
          PhotoCategory.right: 'assets/images/samples/week12_right.png',
        },
        notes:
            'Crown coverage looks noticeably fuller under overhead light, with less shedding during wash.',
      ),
      PhotoSessionModel(
        id: 'session_wk_6',
        date: today.subtract(const Duration(days: 46)),
        weekNumber: 6,
        photos: const {
          PhotoCategory.crown: 'assets/images/samples/week6_crown.png',
          PhotoCategory.front: 'assets/images/samples/week6_front.png',
          PhotoCategory.left: 'assets/images/samples/week6_left.png',
        },
        notes:
            'Scalp dryness settled this week. Early vellus hairs visible along the front hairline.',
      ),
      PhotoSessionModel(
        id: 'session_wk_1',
        date: today.subtract(const Duration(days: 84)),
        weekNumber: 1,
        photos: const {
          PhotoCategory.crown: 'assets/images/samples/week1_crown.png',
          PhotoCategory.front: 'assets/images/samples/week1_front.png',
          PhotoCategory.left: 'assets/images/samples/week1_left.png',
          PhotoCategory.right: 'assets/images/samples/week1_right.png',
        },
        notes:
            'Baseline photos captured on Day 1 before starting the prescribed treatment routine.',
      ),
    ];
  }

  static List<TreatmentModel> _buildDummyTreatments(DateTime today) {
    return [
      TreatmentModel(
        id: 'tr_minoxidil',
        name: 'Topical Minoxidil 5% Foam',
        dosage: '1 mL (half cap)',
        frequency: 'Twice daily',
        startDate: today.subtract(const Duration(days: 84)),
        doctorInstructions:
            'Apply evenly to dry crown and hairline; wash hands thoroughly afterward.',
        personalNotes: 'Foam formula absorbs quickly with minimal residue.',
      ),
      TreatmentModel(
        id: 'tr_finasteride',
        name: 'Oral Finasteride',
        dosage: '1 mg',
        frequency: 'Once daily',
        startDate: today.subtract(const Duration(days: 84)),
        doctorInstructions:
            'Take one tablet each morning at roughly the same time.',
        personalNotes: 'Well tolerated so far with no noticeable side effects.',
      ),
      TreatmentModel(
        id: 'tr_ketoconazole',
        name: 'Ketoconazole 2% Shampoo',
        dosage: '5 mL',
        frequency: '3 times weekly',
        startDate: today.subtract(const Duration(days: 84)),
        endDate: today.subtract(const Duration(days: 28)),
        doctorInstructions:
            'Massage into scalp and leave for 4 minutes before rinsing during first 8 weeks.',
        personalNotes: 'Cleared initial scalp flakiness by week 4.',
      ),
    ];
  }

  static List<MedicationLogModel> _buildDummyMedicationLogs(DateTime today) {
    return [
      MedicationLogModel(
        id: 'med_log_1',
        medicationName: 'Oral Finasteride',
        date: today,
        status: MedicationStatus.taken,
        notes: 'Morning 1 mg dose taken with breakfast.',
      ),
      MedicationLogModel(
        id: 'med_log_2',
        medicationName: 'Topical Minoxidil 5% Foam',
        date: today.subtract(const Duration(days: 1)),
        status: MedicationStatus.taken,
        notes: 'Morning and evening applications completed on dry scalp.',
      ),
      MedicationLogModel(
        id: 'med_log_3',
        medicationName: 'Oral Finasteride',
        date: today.subtract(const Duration(days: 1)),
        status: MedicationStatus.taken,
        notes: 'Taken at 8:30 AM.',
      ),
      MedicationLogModel(
        id: 'med_log_4',
        medicationName: 'Topical Minoxidil 5% Foam',
        date: today.subtract(const Duration(days: 2)),
        status: MedicationStatus.missed,
        notes: 'Skipped evening dose due to late flight.',
      ),
      MedicationLogModel(
        id: 'med_log_5',
        medicationName: 'Oral Finasteride',
        date: today.subtract(const Duration(days: 3)),
        status: MedicationStatus.taken,
        notes: 'Regular morning dose.',
      ),
    ];
  }

  static List<DoctorVisitModel> _buildDummyDoctorVisits(DateTime today) {
    return [
      DoctorVisitModel(
        id: 'visit_2',
        appointmentDate: today.subtract(const Duration(days: 14)),
        doctorName: 'Dr. Maya Lin, MD',
        observations:
            'Early terminal hair thickening visible across mid-crown; scalp irritation fully resolved.',
        doctorInstructions:
            'Continue Topical Minoxidil 5% twice daily and Oral Finasteride 1 mg daily.',
        nextAppointmentDate: today.add(const Duration(days: 42)),
        notes:
            'Keep taking weekly overhead photos in consistent bathroom lighting.',
        prescriptions: const [
          PrescriptionAttachment(
            id: 'rx_sample_1',
            path: 'assets/images/samples/sample_prescription.png',
            fileName: 'dr_lin_followup_rx.png',
            type: PrescriptionFileType.image,
          ),
        ],
      ),
      DoctorVisitModel(
        id: 'visit_1',
        appointmentDate: today.subtract(const Duration(days: 84)),
        doctorName: 'Dr. Maya Lin, MD',
        observations:
            'Mild vertex thinning with early hairline recession; healthy donor density.',
        doctorInstructions:
            'Begin daily Finasteride 1 mg and topical Minoxidil 5% foam. Use Ketoconazole 2% shampoo for 8 weeks.',
        nextAppointmentDate: today.subtract(const Duration(days: 14)),
        notes: 'Reviewed realistic 3–6 month timeline for early density gains.',
      ),
    ];
  }
}
