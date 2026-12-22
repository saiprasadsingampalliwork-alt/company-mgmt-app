import 'package:flutter_test/flutter_test.dart';

import 'package:eswari_connects/app.dart';
import 'package:eswari_connects/data/admin_api.dart';
import 'package:eswari_connects/data/session_store.dart';
import 'package:eswari_connects/models/admin_snapshot.dart';
import 'package:eswari_connects/state/app_model.dart';

void main() {
  const login = {
    'user': {'first_name': 'Eswari', 'last_name': 'Admin', 'role': 'admin'},
    'company': {'id': 1, 'name': 'Eswari Group'},
  };

  test('memory store keeps and clears a session', () async {
    final store = MemorySessionStore();
    expect(await store.read(), isNull);
    await store.save(
      const StoredSession(
        access: 'access',
        refresh: 'refresh',
        admin: false,
        userId: 'staff',
        login: login,
      ),
    );
    final saved = await store.read();
    expect(saved?.userId, 'staff');
    expect(saved?.admin, isFalse);
    await store.clear();
    expect(await store.read(), isNull);
  });

  testWidgets('a saved admin session opens the dashboard', (tester) async {
    final store = MemorySessionStore()
      ..session = const StoredSession(
        access: 'access',
        refresh: 'refresh',
        admin: true,
        userId: 'admin@example.com',
        login: login,
      );
    final api = _FakeApi();
    final model = AppModel(sessions: store, api: api);

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    expect(find.text('Signing you in'), findsOneWidget);

    await model.restore();
    await tester.pumpAndSettle();

    expect(model.loggedIn, isTrue);
    expect(model.isAdmin, isTrue);
    expect(find.text('445'), findsOneWidget);
    expect(find.text('Eswari Group Leads'), findsOneWidget);
    expect(find.text('Staff / Manager'), findsNothing);
  });

  testWidgets('an expired access token is renewed', (tester) async {
    final store = MemorySessionStore()
      ..session = const StoredSession(
        access: 'expired',
        refresh: 'refresh',
        admin: true,
        userId: 'admin@example.com',
        login: login,
      );
    final api = _FakeApi(expired: true);
    final model = AppModel(sessions: store, api: api);

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await model.restore();
    await tester.pumpAndSettle();

    expect(model.loggedIn, isTrue);
    expect(api.loadedAccess, 'renewed');
    expect(store.session?.access, 'renewed');
  });

  testWidgets('a dead refresh token returns to sign in', (tester) async {
    final store = MemorySessionStore()
      ..session = const StoredSession(
        access: 'expired',
        refresh: 'dead',
        admin: true,
        userId: 'admin@example.com',
        login: login,
      );
    final model = AppModel(
      sessions: store,
      api: _FakeApi(expired: true, refreshFails: true),
    );

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await model.restore();
    await tester.pumpAndSettle();

    expect(model.loggedIn, isFalse);
    expect(await store.read(), isNull);
    expect(find.text('Staff / Manager'), findsOneWidget);
  });

  testWidgets('a network failure keeps the session for retry', (tester) async {
    final store = MemorySessionStore()
      ..session = const StoredSession(
        access: 'access',
        refresh: 'refresh',
        admin: true,
        userId: 'admin@example.com',
        login: login,
      );
    final model = AppModel(sessions: store, api: _FakeApi(offline: true));

    await tester.pumpWidget(AppScope(model: model, child: const ConnectsApp()));
    await model.restore();
    await tester.pumpAndSettle();

    expect(model.loggedIn, isFalse);
    expect(store.session, isNotNull);
    expect(find.text('Try again'), findsOneWidget);

    model.signOut();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(await store.read(), isNull);
    expect(find.text('Staff / Manager'), findsOneWidget);
  });

  test('a storage failure still signs the admin in', () async {
    final model = AppModel(sessions: _ThrowingStore(), api: _LoginApi());
    final error = await model.signInAdmin(
      email: 'admin@example.com',
      password: 'secret',
    );
    expect(error, isNull);
    expect(model.loggedIn, isTrue);
    expect(model.isAdmin, isTrue);
  });
}

class _ThrowingStore implements SessionStore {
  @override
  Future<void> clear() async {}

  @override
  Future<StoredSession?> read() async => null;

  @override
  Future<void> save(StoredSession session) {
    throw StateError('storage unavailable');
  }
}

class _LoginApi extends _FakeApi {
  @override
  Future<AuthTokens> openSession({
    required String email,
    required String password,
  }) async {
    return AuthTokens(
      access: 'a',
      refresh: 'r',
      login: {
        'user': {'first_name': 'Eswari', 'last_name': 'Admin', 'role': 'admin'},
      },
    );
  }
}

class _FakeApi extends AdminApi {
  _FakeApi({
    this.expired = false,
    this.refreshFails = false,
    this.offline = false,
  });

  final bool expired;
  final bool refreshFails;
  final bool offline;
  String? loadedAccess;

  @override
  Future<void> assertAccess(String access) async {
    if (offline) {
      throw const AdminApiException('Could not reach eswariconnects.com.');
    }
    if (expired && access != 'renewed') {
      throw const AdminApiException('Token is invalid or expired', status: 401);
    }
  }

  @override
  Future<AuthTokens> refreshSession(String refresh) async {
    if (refreshFails) {
      throw const AdminApiException('Token is invalid or expired', status: 401);
    }
    return AuthTokens(access: 'renewed', refresh: refresh, login: const {});
  }

  @override
  Future<AdminSnapshot> loadAdmin({
    required String access,
    required Map<String, dynamic> login,
  }) async {
    loadedAccess = access;
    return AdminSnapshot.parse(
      login: login,
      feeds: const {
        'groupCalls': {'count': 4492, 'results': []},
        'groupLeads': {'count': 445, 'results': []},
      },
    );
  }
}
