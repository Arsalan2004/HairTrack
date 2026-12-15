# HairTrack – Stage 2: Supabase & API Integration Plan

> **Status:** Planning document only (Stage 1 Frontend UI is complete; **no backend or Supabase packages/code have been added yet**).

---

## 1. Architecture Overview (Stage 1 → Stage 2 Transition)

During Stage 1, every feature was built behind abstract repository contracts in `lib/data/repositories/` backed by `LocalHairTrackStore` (`lib/data/local/local_hair_track_store.dart`). Because GetX controllers only depend on those interfaces, Stage 2 replaces the local implementations with Supabase implementations without rewriting the UI views.

### Current Stage 1 Repositories & Models

| Domain | Dart Model(s) | Abstract Repository | Current Local Impl |
| --- | --- | --- | --- |
| Auth | `AuthUserModel` | `AuthRepository` | `LocalAuthRepository` |
| Profile & Settings | `UserProfileModel`, `AppThemePreference` | `SettingsRepository` | `LocalSettingsRepository` |
| Dashboard | `DashboardSummary` | `DashboardRepository` | `LocalDashboardRepository` |
| Photo Tracking & Compare | `PhotoSessionModel`, `PhotoCategory` | `PhotoSessionRepository` | `LocalPhotoSessionRepository` |
| Treatments | `TreatmentModel` | `TreatmentRepository` | `LocalTreatmentRepository` |
| Medication History | `MedicationLogModel`, `MedicationStatus` | `MedicationRepository` | `LocalMedicationRepository` |
| Doctor Visits & Rx | `DoctorVisitModel`, `PrescriptionAttachment`, `PrescriptionFileType` | `DoctorVisitRepository` | `LocalDoctorVisitRepository` |

---

## 2. Phase-by-Phase Integration Roadmap

---

### Phase 2.1: Supabase Project Setup, Environment Config & Dependencies

**Goal:** Provision the Supabase project, configure secrets safely, and initialize the client at app startup.

1. **Dependencies (`pubspec.yaml`):**
   - Add `supabase_flutter` (core auth, PostgREST database, storage, realtime).
   - Add `http` (or reuse `http` already resolved transitively) if needed for downloading signed image URLs into `ReportPdfGenerator`.
   - Optionally add `flutter_dotenv` (or pass `--dart-define-from-file=.env.json`, keeping secrets out of git).
2. **Environment Configuration:**
   - Create `lib/core/config/supabase_config.dart` reading `SUPABASE_URL` and `SUPABASE_ANON_KEY` via `String.fromEnvironment`.
   - Add `.env.json` / `.env` to `.gitignore`.
3. **App Initialization (`lib/main.dart` & `lib/app/bindings/initial_binding.dart`):**
   - Call `await Supabase.initialize(url: ..., anonKey: ...)` before `runApp(const HairTrackApp())`.
   - Register `SupabaseClient` (`Supabase.instance.client`) and a shared `DataSyncBus` (broadcast `StreamController<void>` or Supabase streams) in `InitialBinding`.
   - Bind Supabase repositories in feature bindings / `InitialBinding`, keeping local implementations available only for widget tests.

---

### Phase 2.2: PostgreSQL Database Schema, Migrations & Row Level Security (RLS)

**Goal:** Create versioned SQL migrations (`supabase/migrations/`) mirroring all Stage 1 models with strict per-user data isolation.

1. **Tables & Columns:**
   - **`profiles`** (1:1 with `auth.users`):
     - `id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE`
     - `name text NOT NULL`
     - `treatment_start_date date NOT NULL DEFAULT current_date`
     - `next_reminder_date date NOT NULL DEFAULT (current_date + interval '7 days')`
     - `reminder_schedule_label text NOT NULL DEFAULT 'Every Sunday · 9:00 AM'`
     - `weekly_reminder_enabled boolean NOT NULL DEFAULT true`
     - `reminder_weekday smallint NOT NULL DEFAULT 7 CHECK (reminder_weekday BETWEEN 1 AND 7)`
     - `reminder_hour smallint NOT NULL DEFAULT 9 CHECK (reminder_hour BETWEEN 0 AND 23)`
     - `reminder_minute smallint NOT NULL DEFAULT 0 CHECK (reminder_minute BETWEEN 0 AND 59)`
     - `theme_preference text NOT NULL DEFAULT 'light' CHECK (theme_preference IN ('light', 'dark', 'system'))`
     - `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()`
   - **`photo_sessions`**:
     - `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`
     - `user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE`
     - `session_date date NOT NULL`
     - `week_number integer NOT NULL CHECK (week_number >= 1)`
     - `notes text NOT NULL DEFAULT ''`
     - `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()`
   - **`session_photos`** (supports partial sessions of 0–4 categories):
     - `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`
     - `session_id uuid NOT NULL REFERENCES photo_sessions(id) ON DELETE CASCADE`
     - `user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE`
     - `category text NOT NULL CHECK (category IN ('crown', 'front', 'left', 'right'))`
     - `storage_path text NOT NULL`
     - `created_at timestamptz NOT NULL DEFAULT now()`
     - `UNIQUE (session_id, category)`
   - **`treatments`**:
     - `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`
     - `user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE`
     - `name text NOT NULL`, `dosage text NOT NULL`, `frequency text NOT NULL`
     - `start_date date NOT NULL`, `end_date date NULL`
     - `doctor_instructions text NOT NULL DEFAULT ''`, `personal_notes text NOT NULL DEFAULT ''`
     - `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()`
   - **`medication_logs`**:
     - `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`
     - `user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE`
     - `medication_name text NOT NULL`
     - `log_date date NOT NULL`
     - `status text NOT NULL CHECK (status IN ('taken', 'missed'))`
     - `notes text NOT NULL DEFAULT ''`
     - `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()`
   - **`doctor_visits`**:
     - `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`
     - `user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE`
     - `appointment_date date NOT NULL`
     - `doctor_name text NOT NULL`
     - `observations text NOT NULL DEFAULT ''`, `doctor_instructions text NOT NULL DEFAULT ''`
     - `next_appointment_date date NULL`, `notes text NOT NULL DEFAULT ''`
     - `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()`
   - **`prescription_attachments`**:
     - `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`
     - `visit_id uuid NOT NULL REFERENCES doctor_visits(id) ON DELETE CASCADE`
     - `user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE`
     - `storage_path text NOT NULL`
     - `file_name text NOT NULL`
     - `file_type text NOT NULL CHECK (file_type IN ('image', 'pdf'))`
     - `created_at timestamptz NOT NULL DEFAULT now()`

2. **Database Triggers & Indexes:**
   - Trigger `on_auth_user_created` (`AFTER INSERT ON auth.users`) to insert the initial `profiles` row using `raw_user_meta_data->>'name'`.
   - Trigger `set_updated_at` on mutable tables.
   - Composite indexes on `(user_id, session_date DESC)`, `(user_id, start_date DESC)`, `(user_id, log_date DESC)`, and `(user_id, appointment_date DESC)`.

3. **Row Level Security (RLS):**
   - Enable RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY`) on all 7 tables.
   - Policies on `profiles`: `id = auth.uid()` for `SELECT`, `INSERT`, `UPDATE`.
   - Policies on all user-owned tables: `user_id = auth.uid()` for `SELECT`, `INSERT`, `UPDATE`, `DELETE` (`USING` and `WITH CHECK`).

---

### Phase 2.3: Private Storage Buckets & Media Pipeline

**Goal:** Store sensitive hair photos and medical prescriptions privately with signed URL access.

1. **Create Two Private Buckets:**
   - `hair-photos` (MIME allowlist: `image/jpeg`, `image/png`, `image/heic`, `image/webp`; max file size e.g. 10 MB).
   - `prescriptions` (MIME allowlist: `application/pdf`, `image/jpeg`, `image/png`, `image/heic`, `image/webp`; max file size e.g. 15 MB).
2. **Storage RLS Policies (`storage.objects`):**
   - Enforce folder prefix ownership:
     `(bucket_id IN ('hair-photos', 'prescriptions') AND (storage.foldername(name))[1] = auth.uid()::text)`.
   - Grant `SELECT`, `INSERT`, `UPDATE`, `DELETE` only when the first path segment matches `auth.uid()`.
3. **Storage Helper Service (`lib/core/services/supabase_storage_service.dart`):**
   - `uploadFile(bucket, objectPath, file)` returning `storage_path`.
   - `createSignedUrl(bucket, storagePath, expiresInSeconds: 3600)` with short-lived in-memory caching to avoid redundant signing calls during tab switches.
   - `deleteFiles(bucket, paths)` for cleanup when replacing/removing photos or deleting sessions/visits.
4. **UI Image & PDF Viewer Adaptation:**
   - Update `AppSessionImage` (`lib/core/widgets/app_session_image.dart`) to recognize `http://` / `https://` signed URLs and render `Image.network` with loading progress & error fallback (alongside local `File(...)` previews before upload and `assets/...` in tests).
   - Update `showPrescriptionPreviewDialog` (`lib/features/doctor_visits/widgets/prescription_attachment_tile.dart`) so remote PDFs can display remote status and open/download via system viewer or `printing` if desired.

---

### Phase 2.4: Authentication Integration (`AuthRepository`)

**Goal:** Wire Login, Create Account, Session Persistence, and Logout to Supabase Auth.

1. **Model & DTO Mapping:**
   - Map `supabase.User` (`id`, `email`, `userMetadata['name']`, `createdAt`) to `AuthUserModel`.
2. **Implement `SupabaseAuthRepository` (`lib/data/repositories/supabase_auth_repository.dart`):**
   - `signIn({email, password})` → `client.auth.signInWithPassword(...)`.
   - `signUp({name, email, password})` → `client.auth.signUp(email: ..., password: ..., data: {'name': name})`, then ensure `profiles` row has `name`. Handle email-confirmation-pending edge case cleanly if enabled in Supabase dashboard.
   - `signOut()` → `client.auth.signOut()`, clear signed URL cache and local reactive caches.
   - `authStateChanges` → stream mapped from `client.auth.onAuthStateChange`.
   - Guard or remove `signInWithDemo()` in production builds (`kDebugMode` only, or remove completely once backend auth is live).
3. **Startup Session Routing (`lib/app/app.dart`):**
   - Determine `initialRoute` from `Supabase.instance.client.auth.currentSession != null ? AppRoutes.shell : AppRoutes.login`.
   - Subscribe to `onAuthStateChange` so token invalidation / sign-out redirects safely to `AppRoutes.login`.

---

### Phase 2.5: Profile/Settings, Dashboard & Photo Session Repositories

**Goal:** Replace local stores for Settings, Dashboard, and Photo Tracking/Comparison with PostgreSQL + Storage calls.

1. **`SupabaseSettingsRepository` (`profiles` table):**
   - `fetchProfile()` queries `profiles` by `auth.uid()` and maps to `UserProfileModel`.
   - `saveProfile(UserProfileModel)` upserts profile fields, reminder schedule, and `theme_preference`.
   - Apply saved `theme_preference` automatically on app launch after session restore.
2. **`SupabasePhotoSessionRepository` (`photo_sessions` + `session_photos` + `hair-photos`):**
   - `fetchSessions()` selects `photo_sessions` with nested `session_photos`, ordered by `session_date DESC`, and resolves signed URLs for each angle path.
   - `saveSession(PhotoSessionModel)`:
     - Upserts `photo_sessions` row.
     - Diffs `photos` against existing `session_photos`:
       - New local file paths (`!path.startsWith('http')`) → upload to `hair-photos/<uid>/<session_id>/<category>.jpg` and upsert `session_photos`.
       - Removed categories → delete `session_photos` row and remove object from `hair-photos`.
   - `deleteSession(sessionId)` → collect `storage_path`s, delete `photo_sessions` (cascades `session_photos`), and delete files from `hair-photos`.
3. **`SupabaseDashboardRepository`:**
   - Queries `profiles` + `photo_sessions` (with latest session photos signed) or aggregates directly from `SettingsRepository` + `PhotoSessionRepository` streams so Dashboard updates automatically after mutations.
4. **Comparison Feature:**
   - `ComparisonController` already consumes `PhotoSessionRepository`; once `SupabasePhotoSessionRepository` returns signed URLs and `AppSessionImage` supports `Image.network`, Side-by-Side, Slider, and Timeline modes will work automatically.

---

### Phase 2.6: Treatments, Medication Logs, Doctor Visits & PDF Reports

**Goal:** Migrate clinical tracking tables, prescription file uploads, and remote-image PDF generation.

1. **`SupabaseTreatmentRepository` (`treatments` table):**
   - Implement `fetchTreatments()`, `saveTreatment()`, and `deleteTreatment()` with `toJson` / `fromJson` mappers (handling nullable `end_date`).
2. **`SupabaseMedicationRepository` (`medication_logs` table):**
   - Implement `fetchLogs()`, `saveLog()`, and `deleteLog()`, mapping `MedicationStatus` (`taken`, `missed`).
3. **`SupabaseDoctorVisitRepository` (`doctor_visits` + `prescription_attachments` + `prescriptions` bucket):**
   - `fetchVisits()` selects `doctor_visits` with nested `prescription_attachments` and resolves signed URLs for preview.
   - `saveVisit(DoctorVisitModel)` upserts `doctor_visits`, uploads newly added local image/PDF files to `prescriptions/<uid>/<visit_id>/<attachment_id>_<filename>`, inserts `prescription_attachments` rows, and cleans up removed attachments from DB + Storage.
   - `deleteVisit(visitId)` deletes storage files in `prescriptions` and deletes the `doctor_visits` row.
4. **PDF Report Generation (`ReportPdfGenerator._loadImage`):**
   - Extend `_loadImage(String path)` to download `https://` signed URLs via HTTP `GET` into `Uint8List` → `pw.MemoryImage` so exported PDF reports embed cloud-stored progress photos cleanly.

---

### Phase 2.7: Error Handling, Resilience, Testing & Release Readiness

**Goal:** Harden network failure states, prevent orphaned files, and verify multi-user security.

1. **Unified Error Mapping (`lib/core/errors/api_error_mapper.dart`):**
   - Translate `AuthException`, `PostgrestException`, `StorageException`, `SocketException`, and `TimeoutException` into clear, actionable UI messages (matching existing `AppStateView.error` and `AppFeedback.showMessage` patterns).
2. **Upload Atomicity & Cleanup:**
   - Wrap multi-step uploads (`saveSession`, `saveVisit`) with compensating storage cleanup if database writes fail, and allow safe retry from the form without losing user input.
3. **Loading & Offline Guarding:**
   - Ensure pull-to-refresh (`RefreshIndicator`), button loading spinners (`isSaving`, `isSubmitting`), and empty/error states behave cleanly on slow or offline networks.
4. **Verification Checklist:**
   - Unit tests for JSON serialization (`fromJson`/`toJson`) of all 7 models.
   - Repository integration tests against a staging Supabase project (or mocked Supabase client).
   - Two-account RLS penetration test: verify User A cannot read, update, delete, or sign URLs for User B's rows or Storage objects.
   - Run `flutter analyze` and `flutter test` with zero warnings/errors.

---

## 3. Recommended Execution Order Summary

1. **2.1** Configure Supabase project, keys, and `supabase_flutter` initialization.
2. **2.2** Apply SQL schema migrations, triggers, indexes, and RLS policies.
3. **2.3** Set up private Storage buckets (`hair-photos`, `prescriptions`), Storage RLS, and `AppSessionImage` network support.
4. **2.4** Implement `SupabaseAuthRepository` and session-aware startup routing.
5. **2.5** Implement `SupabaseSettingsRepository`, `SupabasePhotoSessionRepository`, and `SupabaseDashboardRepository`.
6. **2.6** Implement `SupabaseTreatmentRepository`, `SupabaseMedicationRepository`, `SupabaseDoctorVisitRepository`, and remote image loading in `ReportPdfGenerator`.
7. **2.7** Add centralized API error mapping, compensating cleanup, RLS verification, and automated tests.
