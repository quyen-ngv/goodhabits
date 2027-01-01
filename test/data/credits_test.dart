import 'dart:convert';
import 'dart:io';

import 'package:companion/data/repositories/credit_repository.dart';
import 'package:companion/data/services/assistant_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// A server on this machine that answers the way the real one does.
void main() {
  late HttpServer server;
  late ServerAssistantService service;
  late CreditRepository credits;
  final asked = <String>[];
  var left = 60;
  var knowsCredits = true;

  setUp(() async {
    asked.clear();
    left = 60;
    knowsCredits = true;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      asked.add('${request.method} ${request.uri}');
      await request.drain<void>();
      final response = request.response..headers.contentType = ContentType.json;
      if (request.uri.path == '/v1/allowance' && knowsCredits) {
        response.write(
          jsonEncode({
            'left': left,
            'limit': 60,
            'pro_limit': 400,
            'resets_at': '2027-01-02T00:00:00Z',
          }),
        );
      } else if (request.uri.path == '/v1/chat') {
        if (left == 0) response.statusCode = 429;
        if (left > 0) left--;
        response.headers
          ..set('X-Credits-Left', '$left')
          ..set('X-Credits-Limit', '60');
        response.write(jsonEncode({'text': 'Hi', 'tool_calls': <Object>[]}));
      } else {
        response
          ..statusCode = 404
          ..write(jsonEncode({'detail': 'Not Found'}));
      }
      await response.close();
    });
    service = ServerAssistantService(
      baseUrl: () => 'http://127.0.0.1:${server.port}',
    );
    credits = CreditRepository(service);
  });

  tearDown(() async {
    credits.dispose();
    await server.close(force: true);
  });

  Future<String> chat() => service.reply(
    companionName: 'Momo',
    context: '',
    history: const [(isUser: true, text: 'hello')],
    tools: const [],
    runTool: (_, _) async => '',
  );

  test('what is left is read, and goes down with each answer', () async {
    expect(credits.status, isNull);

    await credits.refresh();
    expect(credits.status?.left, 60);
    expect(credits.status?.proLimit, 400);
    expect(credits.status?.resetsAt, DateTime.utc(2027, 1, 2));

    await chat();
    await pumpEventQueue();
    expect(credits.status?.left, 59);
    expect(credits.status?.proLimit, 400);
  });

  test('a refusal says that nothing is left', () async {
    left = 0;
    await expectLater(
      chat(),
      throwsA(
        isA<AssistantException>().having((e) => e.isLimit, 'isLimit', isTrue),
      ),
    );
    await pumpEventQueue();
    expect(credits.status?.left, 0);
  });

  test('a server that cannot tell leaves the number unknown', () async {
    knowsCredits = false;
    await credits.refresh();
    expect(credits.status, isNull);
  });

  test('after a purchase the store is asked afresh', () async {
    await credits.refresh(fresh: true);
    expect(asked, ['GET /v1/allowance?fresh=true']);
  });
}
