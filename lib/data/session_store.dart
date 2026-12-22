import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A signed-in CONNECTS session. Tokens stay in secure storage, not in source.
class StoredSession {
  const StoredSession({
    required this.access,
    required this.refresh,
    required this.admin,
    required this.userId,
    required this.login,
  });

  final String access;
  final String refresh;
  final bool admin;
  final String userId;
  final Map<String, dynamic> login;

  StoredSession copyWith({String? access, String? refresh}) {
    return StoredSession(
      access: access ?? this.access,
      refresh: refresh ?? this.refresh,
      admin: admin,
      userId: userId,
      login: login,
    );
  }
}

abstract class SessionStore {
  Future<StoredSession?> read();
  Future<void> save(StoredSession session);
  Future<void> clear();
}

class MemorySessionStore implements SessionStore {
  StoredSession? session;

  @override
  Future<void> clear() async => session = null;

  @override
  Future<StoredSession?> read() async => session;

  @override
  Future<void> save(StoredSession session) async => this.session = session;
}

class SecureSessionStore implements SessionStore {
  SecureSessionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _access = 'connects.access';
  static const _refresh = 'connects.refresh';
  static const _admin = 'connects.admin';
  static const _userId = 'connects.userId';
  static const _login = 'connects.login';

  @override
  Future<StoredSession?> read() async {
    try {
      final access = await _storage.read(key: _access);
      final refresh = await _storage.read(key: _refresh);
      final admin = await _storage.read(key: _admin);
      final userId = await _storage.read(key: _userId);
      final login = await _storage.read(key: _login);
      if (access == null ||
          access.isEmpty ||
          refresh == null ||
          refresh.isEmpty ||
          login == null) {
        return null;
      }
      final decoded = jsonDecode(login);
      if (decoded is! Map) return null;
      return StoredSession(
        access: access,
        refresh: refresh,
        admin: admin == 'true',
        userId: userId ?? '',
        login: Map<String, dynamic>.from(decoded),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(StoredSession session) async {
    await _storage.write(key: _access, value: session.access);
    await _storage.write(key: _refresh, value: session.refresh);
    await _storage.write(key: _admin, value: session.admin ? 'true' : 'false');
    await _storage.write(key: _userId, value: session.userId);
    await _storage.write(key: _login, value: jsonEncode(session.login));
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
    await _storage.delete(key: _admin);
    await _storage.delete(key: _userId);
    await _storage.delete(key: _login);
  }
}
