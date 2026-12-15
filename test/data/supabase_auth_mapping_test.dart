import 'package:flutter_test/flutter_test.dart';
import 'package:hairtrack/data/repositories/supabase_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

User _user({
  Map<String, dynamic>? metadata,
  String? email = 'sam@example.com',
}) {
  return User(
    id: '22222222-2222-4222-8222-222222222222',
    appMetadata: const {},
    userMetadata: metadata,
    aud: 'authenticated',
    email: email,
    createdAt: '2026-12-01T10:30:00Z',
  );
}

void main() {
  group('mapSupabaseUser', () {
    test('uses id, email, name metadata and created_at', () {
      final user = mapSupabaseUser(_user(metadata: {'name': '  Sam  '}));
      expect(user.id, '22222222-2222-4222-8222-222222222222');
      expect(user.email, 'sam@example.com');
      expect(user.name, 'Sam');
      expect(user.createdAt.toUtc(), DateTime.utc(2026, 12, 1, 10, 30));
    });

    test('falls back to the email name when metadata has no name', () {
      expect(mapSupabaseUser(_user()).name, 'sam');
      expect(mapSupabaseUser(_user(metadata: {'name': ' '})).name, 'sam');
    });
  });

  group('mapAuthException', () {
    String message(AuthException e, {bool isSignUp = false}) =>
        mapAuthException(e, isSignUp: isSignUp).message;

    test('wrong credentials', () {
      expect(
        message(
          const AuthApiException(
            'Invalid login credentials',
            statusCode: '400',
            code: 'invalid_credentials',
          ),
        ),
        'Incorrect email or password.',
      );
    });

    test('a 400 with no code on sign-in is treated as wrong credentials', () {
      expect(
        message(const AuthApiException('Bad', statusCode: '400')),
        'Incorrect email or password.',
      );
    });

    test('existing account on sign-up', () {
      expect(
        message(
          const AuthApiException(
            'User already registered',
            statusCode: '422',
            code: 'user_already_exists',
          ),
          isSignUp: true,
        ),
        contains('already exists'),
      );
    });

    test('network failure', () {
      expect(
        message(AuthRetryableFetchException(message: 'SocketException')),
        contains('Could not reach the server'),
      );
    });

    test('rate limit', () {
      expect(
        message(
          const AuthApiException(
            'Too many',
            statusCode: '429',
            code: 'over_request_rate_limit',
          ),
        ),
        contains('Too many attempts'),
      );
    });

    test('email rate limit does not promise a one-minute wait', () {
      final text = message(
        const AuthApiException(
          'email rate limit exceeded',
          statusCode: '429',
          code: 'over_email_send_rate_limit',
        ),
        isSignUp: true,
      );
      expect(text, contains('Too many emails'));
      expect(text, isNot(contains('minute')));
    });

    test('unknown errors get a generic message per screen', () {
      const error = AuthApiException('Boom', statusCode: '500');
      expect(message(error), 'Could not sign in. Please try again.');
      expect(
        message(error, isSignUp: true),
        'Could not create account. Please try again.',
      );
    });
  });
}
