import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hairtrack/app/app.dart';
import 'package:hairtrack/app/bindings/initial_binding.dart';
import 'package:hairtrack/app/routes/app_routes.dart';
import 'package:hairtrack/core/services/auth_session_service.dart';
import 'package:hairtrack/core/services/theme_preference_service.dart';
import 'package:hairtrack/data/local/local_hair_track_store.dart';
import 'package:hairtrack/data/models/auth_user_model.dart';
import 'package:hairtrack/data/models/user_profile_model.dart';
import 'package:hairtrack/data/repositories/auth_repository.dart';
import 'package:hairtrack/data/repositories/settings_repository.dart';

/// Stands in for SupabaseAuthRepository: no demo account, session events
/// pushed by the test.
class _FakeRemoteAuthRepository implements AuthRepository {
  _FakeRemoteAuthRepository({this.currentUser});

  final StreamController<AuthUserModel?> events =
      StreamController<AuthUserModel?>.broadcast();

  @override
  AuthUserModel? currentUser;

  @override
  Stream<AuthUserModel?> get authStateChanges => events.stream;

  @override
  bool get isDemoAvailable => false;

  @override
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) => throw const AuthFailure('Incorrect email or password.');

  @override
  Future<AuthUserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<AuthUserModel> signInWithDemo() => throw UnimplementedError();

  @override
  Future<void> signOut() async {
    currentUser = null;
    events.add(null);
  }
}

class _RemoteLikeBinding extends Bindings {
  _RemoteLikeBinding(this.repository);

  final _FakeRemoteAuthRepository repository;

  @override
  void dependencies() {
    InitialBinding().dependencies();
    Get.put<AuthRepository>(repository, permanent: true);
    Get.put<AuthSessionService>(
      AuthSessionService(repository),
      permanent: true,
    );
  }
}

final _user = AuthUserModel(
  id: 'u1',
  name: 'Sam',
  email: 'sam@example.com',
  createdAt: DateTime(2026, 12, 1),
);

void main() {
  tearDown(Get.reset);

  testWidgets('an ended session returns the user to login', (tester) async {
    final repository = _FakeRemoteAuthRepository(currentUser: _user);
    await tester.pumpWidget(
      HairTrackApp(
        initialRoute: AppRoutes.shell,
        initialBinding: _RemoteLikeBinding(repository),
      ),
    );
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.shell);

    // A repeated signed-in event (e.g. token refreshed) does not navigate.
    repository.events.add(_user);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.shell);

    // Session ends (expired refresh token, user removed on the server, ...).
    repository.events.add(null);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.login);
    expect(find.text('Log In'), findsOneWidget);
  });

  testWidgets('a signed-out event at startup does not navigate', (
    tester,
  ) async {
    final repository = _FakeRemoteAuthRepository();
    await tester.pumpWidget(
      HairTrackApp(initialBinding: _RemoteLikeBinding(repository)),
    );
    await tester.pumpAndSettle();

    repository.events.add(null);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.login);
  });

  testWidgets('login hides the demo button without a demo account', (
    tester,
  ) async {
    await tester.pumpWidget(
      HairTrackApp(
        initialBinding: _RemoteLikeBinding(_FakeRemoteAuthRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Continue with Demo Account'), findsNothing);
  });

  testWidgets('local mode still shows the demo button', (tester) async {
    await tester.pumpWidget(const HairTrackApp());
    await tester.pumpAndSettle();
    expect(find.text('Continue with Demo Account'), findsOneWidget);
  });

  testWidgets('saved theme is applied on sign-in and reset on sign-out', (
    tester,
  ) async {
    final repository = _FakeRemoteAuthRepository(currentUser: _user);
    final store = LocalHairTrackStore();
    store.profile.value = store.profile.value.copyWith(
      themePreference: AppThemePreference.dark,
    );
    final settings = LocalSettingsRepository(store);

    await tester.pumpWidget(
      HairTrackApp(
        initialRoute: AppRoutes.shell,
        initialBinding: _ThemeBinding(repository, store, settings),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);

    repository.events.add(null);
    await tester.pumpAndSettle();
    final loginContext = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(loginContext).brightness, Brightness.light);
  });
}

class _ThemeBinding extends _RemoteLikeBinding {
  _ThemeBinding(super.repository, this.store, this.settings);

  final LocalHairTrackStore store;
  final SettingsRepository settings;

  @override
  void dependencies() {
    Get.put<LocalHairTrackStore>(store, permanent: true);
    Get.put<SettingsRepository>(settings, permanent: true);
    super.dependencies();
    Get.put<ThemePreferenceService>(
      ThemePreferenceService(
        authRepository: repository,
        settingsRepository: settings,
      ),
      permanent: true,
    );
  }
}
