import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hairtrack/data/models/user_profile_model.dart';
import 'package:hairtrack/data/repositories/supabase_settings_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _userA = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const _userB = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';

/// Unsigned JWT that expires in 2100, so the client never tries to refresh.
String _accessToken(String userId) {
  String part(Map<String, dynamic> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'sub': userId, 'exp': 4102444800, 'role': 'authenticated'})}.'
      'sig';
}

String _sessionJson(String userId, {String? name}) => jsonEncode({
  'access_token': _accessToken(userId),
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'refresh-$userId',
  'user': {
    'id': userId,
    'aud': 'authenticated',
    'email': '$userId@example.com',
    'app_metadata': <String, dynamic>{},
    'user_metadata': {'name': ?name},
    'created_at': '2026-12-01T00:00:00Z',
  },
});

Map<String, dynamic> _row(String userId, {String name = 'Sam'}) => {
  'id': userId,
  'name': name,
  'treatment_start_date': '2026-09-01',
  'next_reminder_date': '2026-12-20',
  'reminder_schedule_label': 'Every Sunday · 9:00 AM',
  'weekly_reminder_enabled': true,
  'reminder_weekday': 7,
  'reminder_hour': 9,
  'reminder_minute': 0,
  'theme_preference': 'dark',
};

/// Fake Supabase backend: `profiles` rows keyed by user id, every request
/// recorded.
class _FakeBackend {
  final Map<String, Map<String, dynamic>> rows = {};
  final List<http.Request> requests = [];

  int get profileGets => requests
      .where((r) => r.method == 'GET' && r.url.path == '/rest/v1/profiles')
      .length;

  Future<http.Response> handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path;
    if (path == '/rest/v1/profiles' && request.method == 'GET') {
      final id = request.url.queryParameters['id']!.replaceFirst('eq.', '');
      final row = rows[id];
      return _json(request, row == null ? <Object>[] : [row]);
    }
    if (path == '/rest/v1/profiles' && request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final id = body['id'] as String;
      // Update an existing row, or insert one filled with column defaults.
      final merged = {...(rows[id] ?? _row(id, name: '')), ...body};
      rows[id] = merged;
      return _json(request, merged);
    }
    if (path == '/auth/v1/user' && request.method == 'PUT') {
      return _json(request, {'id': _userA, 'aud': 'authenticated'});
    }
    return http.Response('not found: ${request.method} $path', 404);
  }

  // The client reads response.request, so it must be set.
  http.Response _json(http.Request request, Object body) => http.Response(
    jsonEncode(body),
    200,
    request: request,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  late _FakeBackend backend;
  late SupabaseClient client;
  late SupabaseSettingsRepository repository;

  setUp(() {
    backend = _FakeBackend();
    client = SupabaseClient(
      'https://test.supabase.co',
      'test-key',
      httpClient: MockClient(backend.handle),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    repository = SupabaseSettingsRepository(client);
  });

  tearDown(() => client.dispose());

  test('fails clearly with no signed-in user', () {
    expect(repository.fetchProfile, throwsStateError);
  });

  test('reads the signed-in user\'s row and maps it', () async {
    backend.rows[_userA] = _row(_userA);
    await client.auth.recoverSession(_sessionJson(_userA));

    final profile = await repository.fetchProfile();
    expect(profile.name, 'Sam');
    expect(profile.treatmentStartDate, DateTime(2026, 9, 1));
    expect(profile.themePreference, AppThemePreference.dark);
  });

  test('concurrent and repeated fetches share one request', () async {
    backend.rows[_userA] = _row(_userA);
    await client.auth.recoverSession(_sessionJson(_userA));

    await Future.wait([
      repository.fetchProfile(),
      repository.fetchProfile(),
      repository.fetchProfile(),
    ]);
    await repository.fetchProfile();
    expect(backend.profileGets, 1);
  });

  test('a different user never gets the previous user\'s profile', () async {
    backend.rows[_userA] = _row(_userA, name: 'Alice');
    backend.rows[_userB] = _row(_userB, name: 'Bob');

    await client.auth.recoverSession(_sessionJson(_userA));
    expect((await repository.fetchProfile()).name, 'Alice');

    await client.auth.recoverSession(_sessionJson(_userB));
    expect((await repository.fetchProfile()).name, 'Bob');
    expect(backend.profileGets, 2);
  });

  test('creates the row from sign-up metadata when it is missing', () async {
    await client.auth.recoverSession(_sessionJson(_userA, name: 'Nia'));

    final profile = await repository.fetchProfile();
    expect(profile.name, 'Nia');
    expect(backend.rows[_userA]?['name'], 'Nia');
  });

  test('save upserts, updates the cache and emits a change', () async {
    backend.rows[_userA] = _row(_userA, name: 'Sam');
    await client.auth.recoverSession(_sessionJson(_userA, name: 'Sam'));
    await repository.fetchProfile();

    var changes = 0;
    final subscription = repository.changes.listen((_) => changes++);

    final current = await repository.fetchProfile();
    final saved = await repository.saveProfile(
      current.copyWith(
        name: 'Samir',
        themePreference: AppThemePreference.system,
      ),
    );
    await pumpEventQueue();

    expect(saved.name, 'Samir');
    expect(backend.rows[_userA]?['theme_preference'], 'system');
    expect(changes, 1);
    // Served from the updated cache, no new GET.
    expect((await repository.fetchProfile()).name, 'Samir');
    expect(backend.profileGets, 1);
    // The name change was also sent to auth metadata.
    expect(
      backend.requests.any(
        (r) => r.method == 'PUT' && r.url.path == '/auth/v1/user',
      ),
      isTrue,
    );
    await subscription.cancel();
  });
}
