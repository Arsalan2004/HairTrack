import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../mappers/profile_row_mapper.dart';
import '../models/user_profile_model.dart';
import 'settings_repository.dart';

/// [SettingsRepository] backed by the `profiles` table (one row per user,
/// `id = auth.uid()`, protected by RLS).
///
/// Keeps the last profile in memory for the signed-in user. The copy belongs
/// to one user id and is dropped as soon as a different user (or nobody) is
/// signed in, so a new account never sees the previous account's profile.
/// Concurrent fetches (Dashboard, Reports and Settings load together) share
/// one request.
class SupabaseSettingsRepository implements SettingsRepository {
  SupabaseSettingsRepository(this._client);

  static const String table = 'profiles';

  final SupabaseClient _client;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  String? _cachedUserId;
  UserProfileModel? _cached;
  Future<UserProfileModel>? _inFlight;

  @override
  Stream<void> get changes => _changes.stream;

  String _requireUserId() {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw StateError('No signed-in user.');
    }
    return id;
  }

  @override
  Future<UserProfileModel> fetchProfile() {
    final userId = _requireUserId();
    if (_cachedUserId != userId) {
      _cachedUserId = userId;
      _cached = null;
      _inFlight = null;
    }
    final cached = _cached;
    if (cached != null) return Future.value(cached);
    return _inFlight ??= _load(userId).whenComplete(() => _inFlight = null);
  }

  Future<UserProfileModel> _load(String userId) async {
    final row = await _client
        .from(table)
        .select()
        .eq('id', userId)
        .maybeSingle();

    final profile = row != null
        ? ProfileRowMapper.fromRow(row)
        // The sign-up trigger normally creates the row. If it is missing
        // (e.g. a user created before the trigger existed), create it with
        // the defaults so the app can continue.
        : await _insertDefault(userId);

    // Ignore the result if the user changed while the request was running.
    if (_cachedUserId == userId) _cached = profile;
    return profile;
  }

  Future<UserProfileModel> _insertDefault(String userId) async {
    final name = _client.auth.currentUser?.userMetadata?['name'];
    final row = await _client
        .from(table)
        .upsert({'id': userId, 'name': name is String ? name.trim() : ''})
        .select()
        .single();
    return ProfileRowMapper.fromRow(row);
  }

  @override
  Future<UserProfileModel> saveProfile(UserProfileModel profile) async {
    final userId = _requireUserId();
    final row = await _client
        .from(table)
        .upsert(ProfileRowMapper.toRow(profile, userId))
        .select()
        .single();
    final saved = ProfileRowMapper.fromRow(row);

    _cachedUserId = userId;
    _cached = saved;
    _inFlight = null;
    _changes.add(null);

    await _syncAuthName(saved.name);
    return saved;
  }

  /// Keeps the auth user's `name` metadata (shown on the Settings account
  /// card) in step with the profile name. A failure here does not fail the
  /// save: the profile row is the source of truth.
  Future<void> _syncAuthName(String name) async {
    final current = _client.auth.currentUser?.userMetadata?['name'];
    if (current == name) return;
    try {
      await _client.auth.updateUser(UserAttributes(data: {'name': name}));
    } catch (error) {
      debugPrint(
        'SupabaseSettingsRepository: name metadata not synced: $error',
      );
    }
  }
}
