import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/auth_user_model.dart';
import 'auth_repository.dart';

/// [AuthRepository] backed by Supabase Auth (email + password).
///
/// The `profiles` row is created by the `on_auth_user_created` database
/// trigger from the `name` passed in sign-up metadata, so sign-up needs no
/// second request.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  AuthUserModel? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : mapSupabaseUser(user);
  }

  @override
  Stream<AuthUserModel?> get authStateChanges =>
      _auth.onAuthStateChange.map((state) {
        final user = state.session?.user;
        return user == null ? null : mapSupabaseUser(user);
      });

  @override
  bool get isDemoAvailable => false;

  @override
  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Could not sign in. Please try again.');
      }
      return mapSupabaseUser(user);
    } on AuthException catch (error) {
      throw mapAuthException(error, isSignUp: false);
    }
  }

  @override
  Future<AuthUserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        data: {'name': name.trim()},
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Could not create account. Please try again.');
      }
      // Email confirmation is off for this project, so sign-up returns a
      // session. If it is turned on later, there is no session until the
      // user confirms, and the app must not enter the shell.
      if (response.session == null) {
        throw const AuthFailure(
          'Account created. Check your email to confirm it, then log in.',
        );
      }
      return mapSupabaseUser(user);
    } on AuthException catch (error) {
      throw mapAuthException(error, isSignUp: true);
    }
  }

  @override
  Future<AuthUserModel> signInWithDemo() async {
    throw const AuthFailure('The demo account is only available offline.');
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException catch (error) {
      // The local session is already cleared before the server call, so the
      // user is signed out on this device even if the request failed (for
      // example, offline). Only the server-side token revocation is lost.
      debugPrint('SupabaseAuthRepository.signOut server call failed: $error');
    }
  }
}

/// Maps a Supabase [User] to the app's [AuthUserModel].
@visibleForTesting
AuthUserModel mapSupabaseUser(User user) {
  final metaName = user.userMetadata?['name'];
  final email = user.email ?? '';
  final name = metaName is String && metaName.trim().isNotEmpty
      ? metaName.trim()
      : email.split('@').first;
  return AuthUserModel(
    id: user.id,
    name: name,
    email: email,
    createdAt: DateTime.tryParse(user.createdAt)?.toLocal() ?? DateTime.now(),
  );
}

/// Turns a Supabase [AuthException] into a message the login and register
/// screens can show as-is.
@visibleForTesting
AuthFailure mapAuthException(AuthException error, {required bool isSignUp}) {
  if (error is AuthRetryableFetchException || error.statusCode == null) {
    return const AuthFailure(
      'Could not reach the server. Check your connection and try again.',
    );
  }
  switch (error.code) {
    case 'invalid_credentials':
      return const AuthFailure('Incorrect email or password.');
    case 'user_already_exists':
    case 'email_exists':
      return const AuthFailure(
        'An account with this email already exists. Try logging in.',
      );
    case 'weak_password':
      return const AuthFailure(
        'That password is too weak. Use at least 6 characters.',
      );
    case 'email_address_invalid':
    case 'validation_failed':
      return const AuthFailure('Enter a valid email address.');
    case 'email_not_confirmed':
      return const AuthFailure(
        'Confirm your email address first, then log in.',
      );
    case 'over_request_rate_limit':
      return const AuthFailure(
        'Too many attempts. Wait a minute and try again.',
      );
    case 'over_email_send_rate_limit':
      // The email limit is hourly (very low on Supabase's built-in mailer).
      return const AuthFailure(
        'Too many emails have been sent. Please try again later.',
      );
    case 'signup_disabled':
    case 'email_provider_disabled':
      return const AuthFailure('New sign-ups are currently disabled.');
    case 'user_banned':
      return const AuthFailure('This account has been suspended.');
  }
  // Older servers send no code for wrong credentials, only a 400.
  if (!isSignUp && error.statusCode == '400') {
    return const AuthFailure('Incorrect email or password.');
  }
  return AuthFailure(
    isSignUp
        ? 'Could not create account. Please try again.'
        : 'Could not sign in. Please try again.',
  );
}
