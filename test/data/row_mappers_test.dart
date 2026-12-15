import 'package:flutter_test/flutter_test.dart';
import 'package:hairtrack/data/mappers/doctor_visit_row_mapper.dart';
import 'package:hairtrack/data/mappers/medication_log_row_mapper.dart';
import 'package:hairtrack/data/mappers/photo_session_row_mapper.dart';
import 'package:hairtrack/data/mappers/profile_row_mapper.dart';
import 'package:hairtrack/data/mappers/treatment_row_mapper.dart';
import 'package:hairtrack/data/models/doctor_visit_model.dart';
import 'package:hairtrack/data/models/medication_log_model.dart';
import 'package:hairtrack/data/models/photo_category.dart';
import 'package:hairtrack/data/models/photo_session_model.dart';
import 'package:hairtrack/data/models/treatment_model.dart';
import 'package:hairtrack/data/models/user_profile_model.dart';

const _userId = '11111111-1111-4111-8111-111111111111';
final _jan5 = DateTime(2026, 1, 5);
final _jan12 = DateTime(2026, 1, 12);

void main() {
  group('ProfileRowMapper', () {
    final profile = UserProfileModel(
      name: 'Alex',
      treatmentStartDate: _jan5,
      nextReminderDate: _jan12,
      reminderScheduleLabel: 'Every Sunday · 9:00 AM',
      weeklyReminderEnabled: false,
      reminderWeekday: DateTime.monday,
      reminderHour: 20,
      reminderMinute: 30,
      themePreference: AppThemePreference.dark,
    );

    test('writes snake_case columns with the user id as primary key', () {
      final row = ProfileRowMapper.toRow(profile, _userId);
      expect(row['id'], _userId);
      expect(row['treatment_start_date'], '2026-01-05');
      expect(row['next_reminder_date'], '2026-01-12');
      expect(row['weekly_reminder_enabled'], isFalse);
      expect(row['reminder_weekday'], DateTime.monday);
      expect(row['theme_preference'], 'dark');
    });

    test('round-trips', () {
      final back = ProfileRowMapper.fromRow(
        ProfileRowMapper.toRow(profile, _userId),
      );
      expect(back.name, profile.name);
      expect(back.treatmentStartDate, profile.treatmentStartDate);
      expect(back.nextReminderDate, profile.nextReminderDate);
      expect(back.reminderScheduleLabel, profile.reminderScheduleLabel);
      expect(back.weeklyReminderEnabled, isFalse);
      expect(back.reminderWeekday, DateTime.monday);
      expect(back.reminderHour, 20);
      expect(back.reminderMinute, 30);
      expect(back.themePreference, AppThemePreference.dark);
    });

    test('falls back to light for an unknown theme', () {
      final row = ProfileRowMapper.toRow(profile, _userId)
        ..['theme_preference'] = 'sepia';
      expect(
        ProfileRowMapper.fromRow(row).themePreference,
        AppThemePreference.light,
      );
    });
  });

  group('TreatmentRowMapper', () {
    test('round-trips an ongoing treatment with a null end date', () {
      final treatment = TreatmentModel(
        id: 'a0000000-0000-4000-8000-000000000001',
        name: 'Minoxidil',
        dosage: '1 mL',
        frequency: 'Twice daily',
        startDate: _jan5,
        doctorInstructions: 'Apply to dry scalp',
        personalNotes: 'OK',
      );
      final row = TreatmentRowMapper.toRow(treatment, _userId);
      expect(row['user_id'], _userId);
      expect(row['start_date'], '2026-01-05');
      expect(row.containsKey('end_date'), isTrue);
      expect(row['end_date'], isNull);

      final back = TreatmentRowMapper.fromRow(row);
      expect(back.id, treatment.id);
      expect(back.name, treatment.name);
      expect(back.startDate, treatment.startDate);
      expect(back.endDate, isNull);
      expect(back.doctorInstructions, treatment.doctorInstructions);
      expect(back.personalNotes, treatment.personalNotes);
    });

    test('round-trips an end date', () {
      final treatment = TreatmentModel(
        id: 'a0000000-0000-4000-8000-000000000002',
        name: 'Shampoo',
        dosage: '5 mL',
        frequency: 'Weekly',
        startDate: _jan5,
        endDate: _jan12,
      );
      final back = TreatmentRowMapper.fromRow(
        TreatmentRowMapper.toRow(treatment, _userId),
      );
      expect(back.endDate, _jan12);
    });
  });

  group('MedicationLogRowMapper', () {
    test('round-trips status and date', () {
      final log = MedicationLogModel(
        id: 'b0000000-0000-4000-8000-000000000001',
        medicationName: 'Finasteride',
        date: _jan12,
        status: MedicationStatus.missed,
        notes: 'Travel day',
      );
      final row = MedicationLogRowMapper.toRow(log, _userId);
      expect(row['status'], 'missed');
      expect(row['log_date'], '2026-01-12');

      final back = MedicationLogRowMapper.fromRow(row);
      expect(back.id, log.id);
      expect(back.medicationName, log.medicationName);
      expect(back.date, log.date);
      expect(back.status, MedicationStatus.missed);
      expect(back.notes, log.notes);
    });
  });

  group('PhotoSessionRowMapper', () {
    const sessionId = 'c0000000-0000-4000-8000-000000000001';
    final session = PhotoSessionModel(
      id: sessionId,
      date: _jan12,
      weekNumber: 2,
      photos: const {
        PhotoCategory.crown: '$_userId/$sessionId/crown-uuid.jpg',
        PhotoCategory.left: '$_userId/$sessionId/left-uuid.png',
      },
      notes: 'Partial session',
    );

    test('builds one child row per photo', () {
      final rows = PhotoSessionRowMapper.photoRows(
        sessionId: sessionId,
        userId: _userId,
        storagePaths: session.photos,
      );
      expect(rows, hasLength(2));
      expect(
        rows.map((r) => r['category']),
        containsAll(<String>['crown', 'left']),
      );
      expect(rows.every((r) => r['session_id'] == sessionId), isTrue);
      expect(rows.every((r) => r['user_id'] == _userId), isTrue);
    });

    test('reads nested session_photos back into a partial session', () {
      final row = PhotoSessionRowMapper.toRow(session, _userId)
        ..[PhotoSessionRowMapper.photosRelation] =
            PhotoSessionRowMapper.photoRows(
              sessionId: sessionId,
              userId: _userId,
              storagePaths: session.photos,
            );

      final back = PhotoSessionRowMapper.fromRow(row);
      expect(back.id, sessionId);
      expect(back.date, _jan12);
      expect(back.weekNumber, 2);
      expect(back.notes, 'Partial session');
      expect(back.photos, session.photos);
      expect(back.isComplete, isFalse);
    });

    test('treats a missing relation as a notes-only session', () {
      final back = PhotoSessionRowMapper.fromRow(
        PhotoSessionRowMapper.toRow(session, _userId),
      );
      expect(back.photos, isEmpty);
    });
  });

  group('DoctorVisitRowMapper', () {
    const visitId = 'd0000000-0000-4000-8000-000000000001';
    const attachment = PrescriptionAttachment(
      id: 'e0000000-0000-4000-8000-000000000001',
      path: '/local/tmp/rx.pdf',
      fileName: 'rx.pdf',
      type: PrescriptionFileType.pdf,
    );
    final visit = DoctorVisitModel(
      id: visitId,
      appointmentDate: _jan5,
      doctorName: 'Dr. Rao',
      observations: 'Mild thinning',
      doctorInstructions: 'Continue',
      notes: 'Bring photos',
      prescriptions: const [attachment],
    );

    test('attachment row uses the storage path, not the local path', () {
      const storagePath = '$_userId/$visitId/e000_rx.pdf';
      final row = DoctorVisitRowMapper.attachmentToRow(
        attachment,
        visitId: visitId,
        userId: _userId,
        storagePath: storagePath,
      );
      expect(row['storage_path'], storagePath);
      expect(row['file_type'], 'pdf');
      expect(row['visit_id'], visitId);

      final back = DoctorVisitRowMapper.attachmentFromRow(row);
      expect(back.id, attachment.id);
      expect(back.path, storagePath);
      expect(back.fileName, 'rx.pdf');
      expect(back.isPdf, isTrue);
    });

    test('round-trips a visit with nested attachments', () {
      final row = DoctorVisitRowMapper.toRow(visit, _userId);
      expect(row['appointment_date'], '2026-01-05');
      expect(row['next_appointment_date'], isNull);

      row[DoctorVisitRowMapper.attachmentsRelation] = [
        DoctorVisitRowMapper.attachmentToRow(
          attachment,
          visitId: visitId,
          userId: _userId,
          storagePath: 'p/rx.pdf',
        ),
      ];
      final back = DoctorVisitRowMapper.fromRow(row);
      expect(back.id, visitId);
      expect(back.doctorName, 'Dr. Rao');
      expect(back.observations, 'Mild thinning');
      expect(back.nextAppointmentDate, isNull);
      expect(back.prescriptions.single.path, 'p/rx.pdf');
    });

    test('round-trips a next appointment date', () {
      final back = DoctorVisitRowMapper.fromRow(
        DoctorVisitRowMapper.toRow(
          visit.copyWith(nextAppointmentDate: _jan12),
          _userId,
        ),
      );
      expect(back.nextAppointmentDate, _jan12);
      expect(back.prescriptions, isEmpty);
    });
  });
}
