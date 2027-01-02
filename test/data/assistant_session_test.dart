import 'dart:convert';
import 'dart:io';

import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the app gets in at the chat server: with the code for a token, and
/// with the token for everything else.
void main() {
  const install = '0123456789abcdef0123456789abcdef';
  late HttpServer server;
  late ServerAssistantService service;
  final asked = <String>[];
  var sessions = 0;
  var sessionStatus = 200;
  var lifetime = 3600;
  var good = 'token-1';

  setUp(() async {
    asked.clear();
    sessions = 0;
    sessionStatus = 200;
    lifetime = 3600;
    good = 'token-1';
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final key = request.headers
          .value(HttpHeaders.authorizationHeader)!
          .replaceFirst('Bearer ', '');
      asked.add('${request.uri.path} $key');
      final body = await utf8.decodeStream(request);
      final response = request.response..headers.contentType = ContentType.json;
      if (request.uri.path == '/v1/session') {
        expect(jsonDecode(body), {'install': install});
        response.statusCode = sessionStatus;
        sessions++;
        response.write(
          jsonEncode({'token': 'token-$sessions', 'expires_in': lifetime}),
        );
      } else if (key == good) {
        response.write(jsonEncode({'text': 'Hi', 'tool_calls': <Object>[]}));
      } else {
        response
          ..statusCode = 401
          ..write(jsonEncode({'detail': 'Session required'}));
      }
      await response.close();
    });
    service = ServerAssistantService(
      baseUrl: () => 'http://127.0.0.1:${server.port}',
      accessCode: 'code',
      installId: () => install,
    );
  });

  tearDown(() => server.close(force: true));

  Future<String> chat() => service.reply(
    companionName: 'Momo',
    context: '',
    history: const [(isUser: true, text: 'hello')],
    tools: const [],
    runTool: (_, _) async => '',
  );

  test('one token serves until it runs out', () async {
    expect(await chat(), 'Hi');
    expect(await chat(), 'Hi');
    expect(asked, ['/v1/session code', '/v1/chat token-1', '/v1/chat token-1']);
  });

  test('a token about to end is not used again', () async {
    lifetime = 30;
    await chat();
    good = 'token-2';
    await chat();
    expect(sessions, 2);
  });

  test('a token the server no longer knows is replaced once', () async {
    await chat();
    good = 'token-2';
    expect(await chat(), 'Hi');

    good = 'never';
    await expectLater(chat(), throwsA(isA<AssistantException>()));
    expect(sessions, 3);
  });

  test('a server from before there were tokens gets the code', () async {
    sessionStatus = 404;
    good = 'code';
    expect(await chat(), 'Hi');
    expect(await chat(), 'Hi');
    expect(asked, ['/v1/session code', '/v1/chat code', '/v1/chat code']);

    // Replaced by one that wants a token.
    sessionStatus = 200;
    good = 'token-2';
    expect(await chat(), 'Hi');
  });

  test('too many tokens is not the daily limit', () async {
    sessionStatus = 429;
    await expectLater(
      chat(),
      throwsA(
        isA<AssistantException>().having((e) => e.isLimit, 'isLimit', isFalse),
      ),
    );
  });

  test('the install keeps its random name', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance());
    expect(settings.installId, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(settings.installId, settings.installId);
  });
}
