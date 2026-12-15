# HairTrack – Supabase Integration Roadmap (Revised)

> Companion to [`supabase_integration_plan.md`](supabase_integration_plan.md). That file holds the detailed schema, RLS and storage design, which still apply. This file changes the **order of work** and adds what the original plan missed, based on a review of the Stage 1 code.

**Status legend:** ⬜ not started · 🟨 in progress · ✅ done

---

## 1. Baseline (before Stage 2)

- `flutter analyze`: no issues. `flutter test`: 19/19 passing.
- 7 abstract repositories in `lib/data/repositories/`, each with a `Local*` version backed by `LocalHairTrackStore`.
- Every feature binding registers its repository only if one is not already registered (`if (!Get.isRegistered<X>())`). Registering the Supabase repositories in the root binding therefore replaces the local ones everywhere without touching the feature bindings.
- Controllers refresh by listening to each repository's `Stream<void> changes` and fetching again.

---

## 2. Problems found in the Stage 1 code

### Will break the switch to Supabase

| # | Problem | Where | Fix | Phase |
|---|---|---|---|---|
| 1 | IDs like `session_<micros>`, `tr_…`, `med_…`, `visit_…`, `rx_…` don't fit `uuid` primary keys | Form controllers | Generate UUID v4 on the device (`uuid` package) | 0 |
| 2 | App's own `AuthException` clashes with `supabase_flutter`'s `AuthException` | `auth_repository.dart` | Rename to `AuthFailure` | 0 |
| 3 | `PhotoSessionRepository.treatmentStartDate` is a sync getter; it can't wait for a query | Photo session form controller | Make it `Future<DateTime> fetchTreatmentStartDate()` | 0 |
| 4 | `INTERNET` permission only in the debug manifest; release builds can't reach the network | `android/app/src/main/AndroidManifest.xml` | Add the permission | 0 |
| 5 | `toIso8601String()` on local dates can shift a Postgres `date` by a day | All date fields | Write `yyyy-MM-dd`, read back as a local date | 0 |

### Gaps in the original plan

| # | Gap | Fix | Phase |
|---|---|---|---|
| 6 | Signed URLs in the model change on every fetch, so images download again; they expire after 1 h; saving must map URLs back to paths | Keep the **storage path** in the model; resolve it to a URL when displaying, with an image provider cached by path | 6 |
| 7 | Sample photos/prescriptions are `assets/...` paths, which can't be uploaded | Hide sample pickers in release builds, or upload asset bytes | 6, 7 |
| 8 | Fixed name `<category>.jpg`: replacing writes the same path (stale caches); extension may be wrong | Name objects `<uuid>.<ext>` | 6 |
| 9 | With email confirmation on, `signUp` returns no session but the app goes to the shell; no forgot-password flow | Add a "check your email" result; add password reset | 3 |
| 10 | Permanent repositories keep caches after logout; tests would call Supabase through the root binding | Clear caches on auth change; `HairTrackApp` accepts its root binding | 0, 3 |
| 11 | Every save triggers about 5–8 full network fetches (Reports alone runs 5) | In-memory cache per Supabase repository; fetch returns cache unless forced | 5 |
| 12 | No in-app account deletion (App Store guideline 5.1.1(v)); health data needs a privacy policy | Edge Function with the service role key | 8 |
| 13 | Schema details | `on_auth_user_created` with `SECURITY DEFINER` and `SET search_path = ''`; compute `reminder_schedule_label`/`next_reminder_date` in the app; decide whether `week_number` is stored or derived; optional `treatment_id` FK on `medication_logs`; apply the saved theme at launch | 2, 4 |

---

## 3. Phases

Order goes from simple to hard: the first plain CRUD table sets the repository pattern before the media-heavy features.

### Phase 0 – Prep refactor (no backend) ✅

- [x] Add `uuid`; central `IdGenerator`; replace all client-side ID formats.
- [x] Rename `AuthException` → `AuthFailure`.
- [x] Replace the `treatmentStartDate` getter with `fetchTreatmentStartDate()`.
- [x] Add `INTERNET` permission to the main Android manifest.
- [x] Date helpers for Postgres `date` columns (`DbDate`).
- [x] Row mappers (`toRow` / `fromRow`) for profile, treatment, medication log, doctor visit + attachments, photo session + photos, with unit tests.
- [x] `HairTrackApp` accepts its root binding so tests stay local.

**Done when:** `flutter analyze` clean and all tests pass, with the app behaving the same as before.

### Phase 1 – Supabase setup ✅

- [x] Add `supabase_flutter`.
- [x] `lib/core/config/supabase_config.dart` reads `SUPABASE_URL` / `SUPABASE_PUBLISHABLE_KEY` via `String.fromEnvironment`.
- [x] `.env.json` (git-ignored) + committed `.env.example.json`; run with `--dart-define-from-file=.env.json`. `.vscode/launch.json` has a Supabase and a local-only launch config.
- [x] `supabase/migrations/` created by hand (Supabase CLI not installed yet; `supabase init` can be run later without losing it).
- [x] `main.dart` calls `Supabase.initialize(url, publishableKey)` and uses `SupabaseInitialBinding`, which registers `SupabaseClient` on top of the local bindings. Without config: debug builds run local-only with a warning; release builds stop with an error.
- [x] `com.apple.security.network.client` entitlement added for macOS.

**Verified:** Auth health endpoint returns 200 with the publishable key; `flutter analyze` clean; 40/40 tests; debug APK builds with the config.

### Phase 2 – Schema migrations & RLS ✅

Applied **through the dashboard SQL editor** (no Supabase CLI). Email confirmation must be **off** (Authentication → Sign In / Providers → Email → Confirm email); on 2026-12-15 it was found still on, which made sign-up hit the built-in mailer's hourly limit.

- [x] `supabase/migrations/20261215000000_initial_schema.sql`: all 7 tables, `set_updated_at` triggers, indexes, `on_auth_user_created` (`SECURITY DEFINER`, empty `search_path`), RLS with `(select auth.uid())`, `anon` privileges revoked.
- [x] Child rows (`session_photos`, `prescription_attachments`) use composite foreign keys `(parent_id, user_id)` so they can only point at the same user's parent row.
- [x] `supabase/checks/phase2_verify.sql`: read-only checks with expected results.
- [x] Migration applied in the dashboard (2026-12-15).
- [x] Checked from outside: all 7 tables exist; anonymous `select` and `insert` refused (42501); `handle_new_user` not callable over the API.
- [ ] Signed-in RLS (own rows only, profile created on sign-up): checked in Phase 3 and by the two-account test in Phase 8.

Kept as in the original plan for now: `reminder_schedule_label` / `next_reminder_date` stored, `week_number` stored, no `treatment_id` on `medication_logs`.

### Phase 3 – Auth ✅ (forgot password deferred)

- [x] `SupabaseAuthRepository`: sign in, sign up (name in metadata → `profiles` trigger), sign out (works offline; local session cleared first), auth state stream. Supabase errors mapped to readable messages (`mapAuthException`).
- [x] `AuthRepository.isDemoAvailable`; the demo button is shown only with the local repository.
- [x] `main.dart` opens the shell when a saved session exists, otherwise login.
- [x] `AuthSessionService` returns to login whenever a signed-in session ends (logout, failed refresh, user removed); handles auth stream errors.
- [x] Tests: user/error mapping, redirect on session end, no redirect at startup, demo button visibility.
- [ ] Verify on a device: register → row in `profiles`; kill and reopen app → still signed in; logout → login.
- [ ] ~~Forgot password~~ deferred by decision on 2026-12-15 (needs custom SMTP; see below).
- [x] Per-user caches: each Supabase repository ties its cache to the signed-in user id and drops it when the user changes (first used in Phase 4).

**Until Phase 4/5:** after a real login, screens other than auth still show the local sample data ("Alex").

**Forgot password needs a decision:** Supabase's built-in email service only delivers to the project's team members and is heavily rate-limited, so reset emails will not reach real users without custom SMTP (e.g. Resend, SendGrid, Amazon SES). The reset link also needs a deep link into the app, or the email template can send a 6-digit code entered in the app instead (no deep links).

### Phase 4 – Profile & Settings 🟨

- [x] `SupabaseSettingsRepository` on `profiles`: in-memory copy per user id (dropped when the user changes), concurrent fetches share one request, missing row created from sign-up metadata, `upsert` on save, `changes` emitted after save, profile name synced to auth metadata.
- [x] `CombinedDashboardRepository` (replaces `LocalDashboardRepository`): dashboard built from `SettingsRepository` + `PhotoSessionRepository`, so it follows whichever versions are registered. Greeting, tracking duration and next reminder now come from the real profile.
- [x] `ThemePreferenceService`: applies the saved theme on sign-in / restored session and after saving; resets to light on sign-out. Mapping shared with `SettingsController`.
- [x] "Preferences saved locally." → "Preferences saved."
- [x] Tests: repository against a fake HTTP backend (mapping, shared request, user switch, missing row, save); theme applied and reset.
- [ ] Verify on a device: change name/theme/reminder in Settings → row updated in `profiles`; reopen app → theme kept.

**Known until Phase 6:** the photo session form still works out the week number from the *local* sample start date, because photo sessions are still local.

**Limitation:** the profile is cached for the session. A change made on another device shows after the app is restarted.

### Phase 5 – Treatments & Medication logs ⬜

- `SupabaseTreatmentRepository`, `SupabaseMedicationRepository`.
- Set the shared pattern: in-memory cache, `changes` stream emitted after mutations, error mapping.

### Phase 6 – Storage & Photo sessions ⬜

- `hair-photos` private bucket + storage RLS (path prefix = `auth.uid()`).
- `SupabaseStorageService` (upload, batch signed URLs with cache, delete).
- `AppSessionImage` resolves storage paths to signed URLs; cache keyed by path.
- `SupabasePhotoSessionRepository` with upload/delete diffing; objects named `<uid>/<session_id>/<uuid>.<ext>`.
- `SupabaseDashboardRepository` (built from the settings and photo repositories); Comparison works through the same repository.

### Phase 7 – Doctor visits & prescriptions ⬜

- `prescriptions` private bucket + storage RLS.
- `SupabaseDoctorVisitRepository` with attachment upload/cleanup.
- Remote PDF preview: download to a temp file, then open or print.

### Phase 8 – Reports & hardening ⬜

- `ReportPdfGenerator._loadImage` downloads remote images.
- `api_error_mapper.dart` for `AuthException`, `PostgrestException`, `StorageException`, `SocketException`, `TimeoutException`.
- Delete uploaded files if the database write fails; safe retry from forms.
- Account deletion Edge Function.
- Two-account RLS test (user A cannot read, change or sign URLs for user B's data).
- `flutter analyze` and `flutter test` clean.
