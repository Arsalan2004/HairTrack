import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:hairtrack/app/app.dart';
import 'package:hairtrack/app/routes/app_routes.dart';
import 'package:hairtrack/core/constants/app_constants.dart';
import 'package:hairtrack/core/services/report_export_service.dart';
import 'package:hairtrack/data/local/local_hair_track_store.dart';
import 'package:hairtrack/data/models/photo_category.dart';
import 'package:hairtrack/data/models/photo_session_model.dart';
import 'package:hairtrack/data/repositories/dashboard_repository.dart';
import 'package:hairtrack/data/repositories/photo_session_repository.dart';
import 'package:hairtrack/data/repositories/settings_repository.dart';
import 'package:hairtrack/core/widgets/app_button.dart';
import 'package:hairtrack/features/auth/views/login_view.dart';
import 'package:hairtrack/features/auth/views/register_view.dart';
import 'package:hairtrack/features/comparison/controllers/comparison_controller.dart';
import 'package:hairtrack/features/medication/views/medication_form_view.dart';
import 'package:hairtrack/features/photo_tracking/widgets/photo_picker_sheet.dart';
import 'package:hairtrack/features/reports/controllers/reports_controller.dart';
import 'package:hairtrack/features/reports/services/report_pdf_generator.dart';
import 'package:hairtrack/features/shell/controllers/shell_controller.dart';

class _FakeReportExportService implements ReportExportService {
  int shareCalls = 0;
  int saveCalls = 0;
  int printCalls = 0;
  Uint8List? lastBytes;

  @override
  Future<void> printPdf(Uint8List bytes, String title) async {
    printCalls++;
    lastBytes = bytes;
  }

  @override
  Future<String> savePdf(Uint8List bytes, String fileName) async {
    saveCalls++;
    lastBytes = bytes;
    return '/local/docs/$fileName';
  }

  @override
  Future<void> sharePdf(Uint8List bytes, String fileName) async {
    shareCalls++;
    lastBytes = bytes;
  }
}

class _FlakyDashboardRepository implements DashboardRepository {
  _FlakyDashboardRepository(this._store);

  final LocalHairTrackStore _store;
  bool _shouldFail = true;

  @override
  Stream<void> get changes => _store.sessions.stream.map((_) {});

  @override
  Future<DashboardSummary> fetchDashboardSummary() async {
    if (_shouldFail) {
      _shouldFail = false;
      throw Exception('Simulated local read failure');
    }
    return CombinedDashboardRepository(
      settingsRepository: LocalSettingsRepository(_store),
      photoSessionRepository: LocalPhotoSessionRepository(_store),
    ).fetchDashboardSummary();
  }
}

void main() {
  tearDown(Get.reset);

  testWidgets('Shell renders 5 bottom navigation tabs and switches sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HairTrackApp(initialRoute: AppRoutes.shell));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(AppConstants.navHome), findsOneWidget);
    expect(find.text(AppConstants.navPhotos), findsOneWidget);
    expect(find.text(AppConstants.navCompare), findsOneWidget);
    expect(find.text(AppConstants.navTreatment), findsOneWidget);
    expect(find.text(AppConstants.navReports), findsOneWidget);

    expect(find.text('Tracking Duration'), findsOneWidget);

    await tester.tap(find.text(AppConstants.navPhotos));
    await tester.pumpAndSettle();
    expect(Get.find<ShellController>().currentIndex.value, 1);
    expect(find.text('Chronological Photo Timeline'), findsOneWidget);

    await tester.tap(find.text(AppConstants.navCompare));
    await tester.pumpAndSettle();
    expect(Get.find<ShellController>().currentIndex.value, 2);
    expect(find.text('Before & After Review'), findsOneWidget);

    await tester.tap(find.text(AppConstants.navTreatment));
    await tester.pumpAndSettle();
    expect(Get.find<ShellController>().currentIndex.value, 3);
    expect(find.text('Active & Completed Regimens'), findsOneWidget);

    await tester.tap(find.text(AppConstants.navReports));
    await tester.pumpAndSettle();
    expect(Get.find<ShellController>().currentIndex.value, 4);
    expect(find.text('Doctor Appointment PDFs'), findsOneWidget);
  });

  testWidgets(
    'Dashboard displays stats, latest session, photo preview, and quick actions',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      expect(find.text('12 Weeks'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('11 progress photos'), findsOneWidget);
      expect(find.text('Latest Photo Session'), findsOneWidget);
      expect(find.text('Week 12'), findsWidgets);

      // Tap a progress photo thumbnail to open the preview dialog.
      await tester.ensureVisible(find.text('Crown').first);
      await tester.tap(find.text('Crown').first);
      await tester.pumpAndSettle();
      expect(find.text('Crown · Week 12'), findsOneWidget);

      await tester.tap(find.byTooltip('Close preview'));
      await tester.pumpAndSettle();
      expect(find.text('Crown · Week 12'), findsNothing);

      // Quick action: Compare Photos switches to Compare tab (index 2).
      await tester.ensureVisible(find.text('Compare Photos'));
      await tester.tap(find.text('Compare Photos'));
      await tester.pumpAndSettle();
      expect(Get.find<ShellController>().currentIndex.value, 2);

      // Switch back Home and verify Add Weekly Photos opens New Photo Session.
      await tester.tap(find.text(AppConstants.navHome));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add Weekly Photos'));
      await tester.tap(find.text('Add Weekly Photos'));
      await tester.pumpAndSettle();
      expect(find.text('New Photo Session'), findsOneWidget);
    },
  );

  testWidgets(
    'Photo Tracking creates partial session, updates timeline & dashboard, and supports detail/edit/delete',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      // Switch to Photos tab.
      await tester.tap(find.text(AppConstants.navPhotos));
      await tester.pumpAndSettle();

      expect(find.text('3 sessions · 11 total photos'), findsOneWidget);

      // Open New Photo Session form.
      await tester.tap(find.text('New Session'));
      await tester.pumpAndSettle();
      expect(find.text('New Photo Session'), findsOneWidget);

      // Validation prevents completely empty session.
      await tester.ensureVisible(find.text('Save Session'));
      await tester.tap(find.text('Save Session'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Add at least one photograph or a session note before saving.',
        ),
        findsOneWidget,
      );

      // Pick a sample photo for Crown only (incomplete session allowed).
      await tester.ensureVisible(find.text('Add').first);
      await tester.tap(find.text('Add').first);
      await tester.pumpAndSettle();
      expect(find.text('Select Crown Photo'), findsOneWidget);

      // Tap first sample thumbnail in the bottom sheet.
      final sampleThumb = find
          .descendant(
            of: find.byType(PhotoPickerSheet),
            matching: find.byType(Image),
          )
          .first;
      await tester.ensureVisible(sampleThumb);
      await tester.tap(sampleThumb);
      await tester.pumpAndSettle();
      expect(find.text('1/4 added'), findsOneWidget);

      // Add notes and save.
      await tester.enterText(
        find.byType(TextFormField).last,
        'Quick check-in with Crown angle only.',
      );
      await tester.ensureVisible(find.text('Save Session'));
      await tester.tap(find.text('Save Session'));
      await tester.pumpAndSettle();

      expect(find.text('4 sessions · 12 total photos'), findsOneWidget);
      expect(
        find.text('Quick check-in with Crown angle only.'),
        findsOneWidget,
      );

      // Open session detail and navigate between sessions.
      await tester.tap(find.text('Quick check-in with Crown angle only.'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 4'), findsOneWidget);

      await tester.tap(find.text('Older'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 4'), findsOneWidget);

      await tester.tap(find.text('Newer'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 4'), findsOneWidget);

      // Edit session notes.
      await tester.tap(find.byTooltip('Edit session'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Session'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).last,
        'Updated Crown observation note.',
      );
      await tester.ensureVisible(find.text('Update Session'));
      await tester.tap(find.text('Update Session'));
      await tester.pumpAndSettle();
      expect(find.text('Updated Crown observation note.'), findsOneWidget);

      // Delete session with confirmation.
      await tester.tap(find.byTooltip('Delete session'));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('3 sessions · 11 total photos'), findsOneWidget);
    },
  );

  testWidgets(
    'Dashboard renders meaningful empty state when no sessions exist',
    (WidgetTester tester) async {
      Get.put<LocalHairTrackStore>(
        LocalHairTrackStore(seedDummyData: false),
        permanent: true,
      );

      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      expect(find.text('No photo sessions yet'), findsOneWidget);
      expect(find.text('Add First Photo Session'), findsOneWidget);

      await tester.ensureVisible(find.text('Add First Photo Session'));
      await tester.tap(find.text('Add First Photo Session'));
      await tester.pumpAndSettle();
      expect(find.text('New Photo Session'), findsOneWidget);
    },
  );

  testWidgets('Dashboard handles error state and recovers on retry', (
    WidgetTester tester,
  ) async {
    final store = LocalHairTrackStore();
    Get.put<LocalHairTrackStore>(store, permanent: true);
    Get.put<DashboardRepository>(_FlakyDashboardRepository(store));

    await tester.pumpWidget(const HairTrackApp(initialRoute: AppRoutes.shell));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('Latest Photo Session'), findsOneWidget);
  });

  testWidgets(
    'Settings action navigates to Settings screen and saves local profile',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings').first);
      await tester.pumpAndSettle();

      expect(find.text('Profile & Tracking'), findsOneWidget);
      expect(find.text('Weekly Photo Reminder'), findsOneWidget);
      expect(find.text('Theme Preference'), findsOneWidget);
      expect(find.text('About & Privacy'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Jordan');
      await tester.tap(find.text('Save Preferences'));
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.textContaining('Jordan'), findsOneWidget);
    },
  );

  testWidgets(
    'Dashboard and Photo Tracking render without overflow on compact phone width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(AppConstants.navPhotos));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('New Session'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Comparison supports Side-by-Side, Slider, and Timeline modes with category filtering',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      // Switch to Compare tab.
      await tester.tap(find.text(AppConstants.navCompare));
      await tester.pumpAndSettle();

      expect(find.text('Crown (3)'), findsOneWidget);
      expect(find.text('Right (2)'), findsOneWidget);
      expect(find.text('Side-by-Side · Crown'), findsOneWidget);
      expect(find.text('Before'), findsOneWidget);
      expect(find.text('After'), findsOneWidget);

      // Filter to Right category (2 eligible sessions: Week 1 & Week 12).
      await tester.tap(find.text('Right (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Side-by-Side · Right'), findsOneWidget);

      // Switch to Slider mode and adjust slider fraction.
      await tester.tap(find.text('Slider'));
      await tester.pumpAndSettle();
      expect(find.text('Slider Reveal · Right'), findsOneWidget);
      expect(find.text('BEFORE · Wk 1'), findsOneWidget);
      expect(find.text('AFTER · Wk 12'), findsOneWidget);

      final comparisonController = Get.find<ComparisonController>();
      comparisonController.updateSliderFraction(0.75);
      await tester.pumpAndSettle();
      expect(comparisonController.sliderFraction.value, 0.75);

      // Switch to Crown (3 sessions) and browse Timeline mode.
      await tester.tap(find.text('Crown (3)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Timeline'));
      await tester.pumpAndSettle();

      expect(find.text('Timeline Browse · Crown'), findsOneWidget);
      expect(find.text('3 of 3'), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('Older session'));
      await tester.tap(find.byTooltip('Older session'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Older session'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 3'), findsOneWidget);
    },
  );

  testWidgets(
    'Comparison displays helpful empty state when selected category has fewer than 2 photos',
    (WidgetTester tester) async {
      final store = LocalHairTrackStore(seedDummyData: false);
      store.sessions.addAll([
        PhotoSessionModel(
          id: 's1',
          date: DateTime(2026, 10, 1),
          weekNumber: 1,
          photos: const {
            PhotoCategory.crown: 'assets/images/samples/week1_crown.png',
            PhotoCategory.right: 'assets/images/samples/week1_right.png',
          },
        ),
        PhotoSessionModel(
          id: 's2',
          date: DateTime(2026, 12, 1),
          weekNumber: 9,
          photos: const {
            PhotoCategory.crown: 'assets/images/samples/week12_crown.png',
          },
        ),
      ]);
      Get.put<LocalHairTrackStore>(store, permanent: true);

      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navCompare));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Right (1)'));
      await tester.pumpAndSettle();

      expect(find.text('Need 2 Right photos'), findsOneWidget);
      expect(find.text('Switch to Crown'), findsOneWidget);

      await tester.tap(find.text('Switch to Crown'));
      await tester.pumpAndSettle();
      expect(find.text('Side-by-Side · Crown'), findsOneWidget);
    },
  );

  testWidgets(
    'Comparison modes render without overflow on compact phone width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navCompare));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Slider'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Timeline'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Treatment Management supports active/completed filtering, create, detail, edit, and delete',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navTreatment));
      await tester.pumpAndSettle();

      expect(find.text('Active (2)'), findsOneWidget);
      expect(find.text('Completed (1)'), findsOneWidget);
      expect(find.text('All (3)'), findsOneWidget);
      expect(find.text('Topical Minoxidil 5% Foam'), findsOneWidget);
      expect(find.text('Ketoconazole 2% Shampoo'), findsNothing);

      await tester.tap(find.text('Completed (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Ketoconazole 2% Shampoo'), findsOneWidget);

      await tester.tap(find.text('Active (2)'));
      await tester.pumpAndSettle();

      // Add a new treatment.
      await tester.tap(find.text('New Treatment'));
      await tester.pumpAndSettle();
      expect(find.text('New Treatment'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Biotin Supplement');
      await tester.enterText(fields.at(1), '5000 mcg');
      await tester.enterText(fields.at(2), 'Once daily');
      await tester.enterText(fields.at(5), 'Take after lunch');
      await tester.tap(find.text('Save Treatment'));
      await tester.pumpAndSettle();

      expect(find.text('Active (3)'), findsOneWidget);
      expect(find.text('Biotin Supplement'), findsOneWidget);

      // Open detail, edit, and delete.
      await tester.tap(find.text('Biotin Supplement'));
      await tester.pumpAndSettle();
      expect(find.text('Treatment Details'), findsOneWidget);
      expect(find.text('5000 mcg'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit treatment'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(1), '10000 mcg');
      await tester.tap(find.text('Update Treatment'));
      await tester.pumpAndSettle();
      expect(find.text('10000 mcg'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete treatment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Active (2)'), findsOneWidget);
    },
  );

  testWidgets(
    'Medication History displays adherence, filters, and supports add/edit/delete logs',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navTreatment));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Medication'));
      await tester.pumpAndSettle();

      expect(find.text('Recent Medication Adherence'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(find.text('4 taken · 1 missed'), findsOneWidget);

      await tester.tap(find.text('Missed (1)'));
      await tester.pumpAndSettle();
      expect(
        find.text('Skipped evening dose due to late flight.'),
        findsOneWidget,
      );

      await tester.tap(find.text('All (5)'));
      await tester.pumpAndSettle();

      // Log a new medication entry.
      await tester.tap(find.text('Log Medication'));
      await tester.pumpAndSettle();

      await tester.tap(
        find
            .descendant(
              of: find.byType(MedicationFormView),
              matching: find.text('Oral Finasteride'),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(MedicationFormView),
          matching: find.text('Missed'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).last,
        'Forgot during morning rush.',
      );
      await tester.tap(find.text('Save Log'));
      await tester.pumpAndSettle();

      expect(find.text('4 taken · 2 missed'), findsOneWidget);
      expect(find.text('Forgot during morning rush.'), findsOneWidget);

      // Let the transient confirmation snackbar dismiss before opening edit form.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Edit existing log from card tap.
      await tester.tap(find.text('Forgot during morning rush.'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(MedicationFormView),
          matching: find.text('Taken'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update Log'));
      await tester.pumpAndSettle();

      expect(find.text('5 taken · 1 missed'), findsOneWidget);
    },
  );

  testWidgets(
    'Treatment and Medication render without overflow on compact phone width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navTreatment));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Medication'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Visits'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Doctor Visits displays upcoming banner, visits, and supports create, detail, edit, and delete',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navTreatment));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Visits'));
      await tester.pumpAndSettle();

      expect(find.text('Doctor Appointments & Notes'), findsOneWidget);
      expect(find.text('Next Follow-up · In 42 days'), findsOneWidget);
      expect(find.text('Dr. Maya Lin, MD'), findsNWidgets(2));
      expect(find.text('1 prescription attached'), findsOneWidget);

      // Add a new visit with both an image and a PDF prescription.
      await tester.tap(find.text('New Visit'));
      await tester.pumpAndSettle();
      expect(find.text('New Doctor Visit'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Dr. Ethan Park');
      await tester.enterText(fields.at(3), 'Good crown density stabilization.');
      await tester.enterText(fields.at(4), 'Continue current routine.');
      await tester.enterText(fields.at(5), 'Ask about dermarolling next time.');

      // Attach sample PDF prescription.
      await tester.ensureVisible(find.text('Attach Prescription'));
      await tester.tap(find.text('Attach Prescription'));
      await tester.pumpAndSettle();
      expect(find.text('Browse PDF or Image File'), findsOneWidget);
      await tester.tap(find.text('dr_lin_prescription.pdf'));
      await tester.pumpAndSettle();
      expect(find.text('1 attached'), findsOneWidget);

      // Attach sample Image prescription.
      await tester.ensureVisible(find.text('Attach Prescription'));
      await tester.tap(find.text('Attach Prescription'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('sample_prescription.png'));
      await tester.pumpAndSettle();
      expect(find.text('2 attached'), findsOneWidget);

      await tester.tap(find.text('Save Appointment'));
      await tester.pumpAndSettle();

      expect(find.text('Dr. Ethan Park'), findsOneWidget);
      expect(find.text('2 prescriptions attached'), findsOneWidget);

      // Open detail, preview PDF prescription, edit, and delete.
      await tester.tap(find.text('Dr. Ethan Park'));
      await tester.pumpAndSettle();
      expect(find.text('Appointment Details'), findsOneWidget);
      expect(find.text('Good crown density stabilization.'), findsOneWidget);
      expect(find.text('Ask about dermarolling next time.'), findsOneWidget);
      expect(find.text('Doctor Prescriptions (2)'), findsOneWidget);

      await tester.ensureVisible(find.text('dr_lin_prescription.pdf'));
      await tester.tap(find.text('dr_lin_prescription.pdf'));
      await tester.pumpAndSettle();
      expect(
        find.text('PDF prescription attached locally for this visit.'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Close preview'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit appointment'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(3),
        'Updated scalp density observations.',
      );
      await tester.tap(find.text('Update Appointment'));
      await tester.pumpAndSettle();
      expect(find.text('Updated scalp density observations.'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete appointment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Dr. Ethan Park'), findsNothing);
    },
  );

  testWidgets(
    'Reports configures sections, generates real PDF bytes, and exports via Share/Save/Print',
    (WidgetTester tester) async {
      final fakeExport = _FakeReportExportService();
      Get.put<ReportExportService>(fakeExport);

      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navReports));
      await tester.pumpAndSettle();

      expect(find.text('Configure Report'), findsOneWidget);
      expect(find.text('Export PDF Report'), findsOneWidget);
      expect(find.text('Treatment History (3)'), findsOneWidget);
      expect(
        find.text('Photographs Grouped by Date (3 Sessions)'),
        findsOneWidget,
      );
      expect(find.text('Before-and-After Comparisons (4)'), findsOneWidget);
      expect(
        find.text('Medication History (4 taken · 1 missed)'),
        findsOneWidget,
      );
      expect(find.text('Doctor Visit History (2)'), findsOneWidget);

      // Toggle Medications section off and verify preview updates.
      await tester.ensureVisible(find.text('Medications'));
      await tester.tap(find.text('Medications'));
      await tester.pumpAndSettle();
      expect(
        find.text('Medication History (4 taken · 1 missed)'),
        findsNothing,
      );

      // Trigger Share, Save, and Print through ReportsController.
      await tester.ensureVisible(find.text('Share'));
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(fakeExport.shareCalls, 1);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(fakeExport.saveCalls, 1);

      await tester.tap(find.text('Print'));
      await tester.pumpAndSettle();
      expect(fakeExport.printCalls, 1);

      // Verify generated bytes are a valid PDF header.
      final bundle = Get.find<ReportsController>().bundle!;
      final pdfBytes = await ReportPdfGenerator().generate(bundle);
      expect(pdfBytes.length, greaterThan(500));
      expect(String.fromCharCodes(pdfBytes.take(4)), '%PDF');
    },
  );

  testWidgets(
    'Reports and Settings render without overflow on compact phone width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppConstants.navReports));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Settings').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Dark mode switches cleanly across all sections and tablet layout',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const HairTrackApp(initialRoute: AppRoutes.shell),
      );
      await tester.pumpAndSettle();

      expect(Get.isDarkMode, isFalse);

      // Open Settings and select Dark mode.
      await tester.tap(find.byTooltip('Settings').first);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Dark'));
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(Get.isDarkMode, isTrue);

      await tester.tap(find.text('Save Preferences'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Verify all 5 tabs render cleanly in Dark mode on tablet size (800x1024).
      tester.view.physicalSize = const Size(800, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpAndSettle();

      for (final tab in [
        AppConstants.navHome,
        AppConstants.navPhotos,
        AppConstants.navCompare,
        AppConstants.navTreatment,
        AppConstants.navReports,
      ]) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      // Also switch back to Light mode in Settings cleanly.
      await tester.tap(find.byTooltip('Settings').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Light'));
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(Get.isDarkMode, isFalse);
    },
  );

  testWidgets(
    'Auth flow supports Login validation, Create Account, Settings Logout, and re-login',
    (WidgetTester tester) async {
      await tester.pumpWidget(const HairTrackApp());
      await tester.pumpAndSettle();

      // Boots on Login screen.
      expect(find.text('Welcome to HairTrack'), findsOneWidget);
      expect(find.text('Log In'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);

      // Validation triggers on empty submit.
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email address'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);

      // Navigate to Create Account screen.
      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(find.text('Start Your HairTrack Journey'), findsOneWidget);

      final regFields = find.descendant(
        of: find.byType(RegisterView),
        matching: find.byType(TextFormField),
      );
      final regSubmit = find.descendant(
        of: find.byType(RegisterView),
        matching: find.byType(AppButton),
      );

      await tester.enterText(regFields.at(0), 'Jordan Taylor');
      await tester.enterText(regFields.at(1), 'jordan@example.com');
      await tester.enterText(regFields.at(2), 'secret123');
      await tester.enterText(regFields.at(3), 'mismatch');
      await tester.ensureVisible(regSubmit);
      await tester.tap(regSubmit);
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);

      // Fix confirmation password and create account.
      await tester.enterText(regFields.at(3), 'secret123');
      await tester.ensureVisible(regSubmit);
      await tester.tap(regSubmit);
      await tester.pumpAndSettle();

      // Signed in and landed on Home Dashboard with new account name.
      expect(find.textContaining('Jordan Taylor'), findsWidgets);
      expect(find.text('Welcome to HairTrack, Jordan Taylor!'), findsOneWidget);

      // Open Settings, verify Account card, and Log Out.
      await tester.tap(find.byTooltip('Settings').first);
      await tester.pumpAndSettle();
      expect(find.text('jordan@example.com'), findsOneWidget);

      await tester.ensureVisible(find.text('Log Out'));
      await tester.tap(find.text('Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Log out of HairTrack?'), findsOneWidget);

      await tester.tap(find.text('Log Out').last);
      await tester.pumpAndSettle();
      expect(find.text('Welcome to HairTrack'), findsOneWidget);

      // Log back in with newly created account credentials.
      final loginFields = find.descendant(
        of: find.byType(LoginView),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(loginFields.at(0), 'jordan@example.com');
      await tester.enterText(loginFields.at(1), 'secret123');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Jordan Taylor'), findsOneWidget);
    },
  );

  testWidgets(
    'Login and Create Account render without overflow on compact phone width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const HairTrackApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Create Account'));
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
