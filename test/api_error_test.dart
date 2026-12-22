import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:eswari_connects/data/admin_api.dart';
import 'package:eswari_connects/models/admin_snapshot.dart';
import 'package:eswari_connects/state/app_model.dart';

void main() {
  test('an empty 400 on a save does not mention the password', () {
    final api = AdminApi(client: _BodyClient(status: 400));
    expect(
      api.send(access: 'token', method: 'POST', path: '/leads/', body: const {}),
      throwsA(
        isA<AdminApiException>().having(
          (error) => error.message,
          'message',
          'That change was not accepted.',
        ),
      ),
    );
  });

  test('an empty 401 on a save asks for a new sign-in', () {
    final api = AdminApi(client: _BodyClient(status: 401));
    expect(
      api.send(access: 'token', method: 'PATCH', path: '/leads/1/'),
      throwsA(
        isA<AdminApiException>().having(
          (error) => error.message,
          'message',
          'Sign in again.',
        ),
      ),
    );
  });

  test('every rejected field is named', () {
    final api = AdminApi(
      client: _BodyClient(
        status: 400,
        body: jsonEncode({
          'phone': ['This field may not be blank.'],
          'company_name': ['This field is required.'],
        }),
      ),
    );
    expect(
      api.send(
        access: 'token',
        method: 'POST',
        path: '/ase-leads/',
        body: const {},
      ),
      throwsA(
        isA<AdminApiException>().having(
          (error) => error.message,
          'message',
          'Phone: This field may not be blank.\n'
              'Company name: This field is required.',
        ),
      ),
    );
  });

  test('an empty sign-in rejection keeps the password sentence', () {
    final api = AdminApi(client: _BodyClient(status: 401));
    expect(
      api.openSession(email: 'a@example.com', password: 'nope'),
      throwsA(
        isA<AdminApiException>().having(
          (error) => error.message,
          'message',
          'That email or password was not accepted.',
        ),
      ),
    );
  });

  test('a save whose reload fails says the change was saved', () async {
    final model = AppModel(api: _ReloadFails());
    final signedIn = await model.signInAdmin(
      email: 'admin@example.com',
      password: 'secret',
    );
    expect(signedIn, isNull);

    final error = await model.writeAdmin(
      method: 'POST',
      path: '/leads/',
      body: const {'name': 'Ravi'},
    );
    expect(error, savedNeedsRefreshMessage);
    expect(model.loggedIn, isTrue);
  });

  test('a sign-in failure outside the api stays a fixed sentence', () async {
    final model = AppModel(api: _BrokenLogin());
    final error = await model.signInStaff(userId: 'staff', password: 'secret');
    expect(error, 'Sign-in could not finish. Try again.');
  });

  test('a raw exception is replaced with the screen fallback', () {
    expect(
      shownError(StateError('socket'), 'Could not load conversion analytics.'),
      'Could not load conversion analytics.',
    );
    expect(
      shownError(
        const AdminApiException('Not found.'),
        'Could not load conversion analytics.',
      ),
      'Not found.',
    );
  });
}

class _BodyClient extends http.BaseClient {
  _BodyClient({required this.status, this.body = ''});

  final int status;
  final String body;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      http.ByteStream.fromBytes(body.codeUnits),
      status,
      headers: const {'content-type': 'application/json'},
      request: request,
    );
  }
}

class _ReloadFails extends AdminApi {
  var _loads = 0;

  @override
  Future<AuthTokens> openSession({
    required String email,
    required String password,
  }) async {
    return const AuthTokens(
      access: 'access',
      refresh: 'refresh',
      login: {
        'user': {'first_name': 'Eswari', 'last_name': 'Admin', 'role': 'admin'},
        'company': {'name': 'Eswari Group'},
      },
    );
  }

  @override
  Future<void> send({
    required String access,
    required String method,
    required String path,
    Map<String, dynamic>? body,
  }) async {}

  @override
  Future<AdminSnapshot> loadAdmin({
    required String access,
    required Map<String, dynamic> login,
  }) async {
    _loads += 1;
    if (_loads > 1) throw StateError('socket closed');
    return AdminSnapshot.parse(login: login, feeds: const {});
  }
}

class _BrokenLogin extends AdminApi {
  @override
  Future<AuthTokens> openSession({
    required String email,
    required String password,
  }) async {
    throw StateError('storage');
  }
}
