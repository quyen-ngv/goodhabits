import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// One earlier message of the conversation, as plain text.
typedef AssistantTurn = ({bool isUser, String text});

/// Runs the tool [name] with [input] and says in words how it went.
typedef AssistantToolRunner =
    Future<String> Function(String name, Map<String, Object?> input);

/// What a finished day of chat is folded into: a few sentences about it,
/// lasting facts to keep, and the ids of memories that stopped being true.
typedef ChatCompaction = ({
  String summary,
  List<String> remember,
  List<int> forget,
});

/// One thing the companion remembers, as the model is shown it.
typedef AssistantMemory = ({int id, String fact, String day});

/// What was read off a photo of a bill. [category] is a name of
/// `ExpenseCategory`; [day] is null when no date could be read.
typedef ReceiptReading = ({
  double amount,
  String note,
  String category,
  DateTime? day,
});

/// The longest texts the server accepts. They mirror the settings in
/// `server/app/config.py`: change both together.
abstract final class AssistantLimits {
  /// One message the person writes.
  static const messageChars = 600;

  /// One earlier answer of the companion, sent back as text.
  static const replyChars = 1200;

  /// The state of the day that goes with each message.
  static const contextChars = 6000;

  /// What one tool reports back.
  static const toolResultChars = 3000;

  /// [text] cut to at most [max] characters.
  static String clip(String text, int max) =>
      text.length > max ? text.substring(0, max) : text;
}

/// How many requests may still be made today. One request is one credit.
typedef CreditCount = ({int left, int limit});

/// The same with what the plans screen tells about it: what a paying user
/// gets a day, and when the count starts over.
typedef CreditStatus = ({
  int left,
  int limit,
  int proLimit,
  DateTime? resetsAt,
});

/// Knows the day's allowance of answers.
abstract interface class CreditSource {
  /// What is left, each time an answer came with it.
  Stream<CreditCount> get creditCounts;

  /// Asks the server, or returns null when it cannot say. With [fresh] a
  /// plan bought a moment ago is counted.
  Future<CreditStatus?> loadCredits({bool fresh = false});
}

class AssistantException implements Exception {
  const AssistantException(
    this.message, {
    this.statusCode,
    this.isOffline = false,
  });

  /// Whether the server was never reached, as opposed to it answering
  /// with something that could not be used.
  final bool isOffline;

  /// Whether the day's allowance of answers is used up.
  bool get isLimit => statusCode == 429;

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AssistantException($statusCode): $message';
}

/// The language model behind the companion's chat.
abstract interface class AssistantService {
  /// Whether there is a model to talk to at all.
  bool get isAvailable;

  /// Answers the last turn of [history]. [context] is what is true right
  /// now, and [tools] are the names of the tools [runTool] can run.
  Future<String> reply({
    required String companionName,
    required String context,
    required List<AssistantTurn> history,
    required List<String> tools,
    required AssistantToolRunner runTool,
  });

  /// Folds the conversation of [day] (`YYYY-MM-DD`) into a recap and the
  /// changes it brings to [memories].
  Future<ChatCompaction> compact({
    required String companionName,
    required String day,
    required String language,
    required List<AssistantTurn> transcript,
    required List<AssistantMemory> memories,
  });

  /// Reads one expense off the photo [bytes] of a bill, or null when the
  /// photo shows no total that can be read.
  Future<ReceiptReading?> readReceipt({
    required List<int> bytes,
    required String mediaType,
    required String language,
    required String currency,
    required String today,
  });
}

/// Talks to the app's own server (see `server/`), which holds the model's
/// key, who the companion is and what each tool looks like.
///
/// The server keeps nothing: the conversation and all the user's data stay
/// here, and when the model wants to read or change something, the server
/// hands the request back and this class runs it on the device.
class ServerAssistantService implements AssistantService, CreditSource {
  ServerAssistantService({
    required String Function() baseUrl,
    String accessCode = '',
    String Function()? installId,
    Future<String?> Function()? userId,
    bool Function()? isAllowed,
    HttpClient? httpClient,
  }) : _baseUrl = baseUrl,
       _accessCode = accessCode,
       _installId = installId,
       _userId = userId,
       _isAllowed = isAllowed,
       _httpClient = httpClient ?? HttpClient();

  /// Tool rounds allowed for one answer before giving up.
  static const _maxRounds = 4;

  /// The model may think for a while before it answers.
  static const _timeout = Duration(seconds: 100);

  final String Function() _baseUrl;

  /// The server's `COMPANION_APP_TOKEN`: good for asking for a token.
  final String _accessCode;

  /// A random name for this install, which its token is made out to.
  final String Function()? _installId;

  /// The token the server gave this install, and when to ask for the next.
  /// With a server from before there were tokens it is the code itself.
  ({String base, String token, DateTime until})? _session;

  /// The store's id of this install: the server asks the store whether it
  /// has a plan, and counts the day's requests under it.
  final Future<String?> Function()? _userId;

  /// Whether the user agreed to what is sent; see [isAvailable].
  final bool Function()? _isAllowed;
  final HttpClient _httpClient;
  final _creditCounts = StreamController<CreditCount>.broadcast();

  @override
  Stream<CreditCount> get creditCounts => _creditCounts.stream;

  @override
  Future<CreditStatus?> loadCredits({bool fresh = false}) async {
    // Counting what is left sends nothing the user wrote.
    if (!_hasServer) return null;
    try {
      final answer = await _send(
        fresh ? '/v1/allowance?fresh=true' : '/v1/allowance',
      );
      if (answer case {
        'left': final int left,
        'limit': final int limit,
        'pro_limit': final int proLimit,
      }) {
        final resetsAt = answer['resets_at'];
        return (
          left: left,
          limit: limit,
          proLimit: proLimit,
          resetsAt: resetsAt is String ? DateTime.tryParse(resetsAt) : null,
        );
      }
    } on AssistantException {
      // Out of reach, or a server from before it could tell.
    }
    return null;
  }

  void _tellCredits(HttpHeaders headers) {
    final left = int.tryParse(headers.value('X-Credits-Left') ?? '');
    final limit = int.tryParse(headers.value('X-Credits-Limit') ?? '');
    if (left != null && limit != null) {
      _creditCounts.add((left: left, limit: limit));
    }
  }

  bool get _hasServer => _baseUrl().trim().isNotEmpty;

  /// Nothing of the user's leaves the phone before they agreed to it.
  @override
  bool get isAvailable => _hasServer && (_isAllowed?.call() ?? true);

  @override
  Future<String> reply({
    required String companionName,
    required String context,
    required List<AssistantTurn> history,
    required List<String> tools,
    required AssistantToolRunner runTool,
  }) async {
    final messages = <Map<String, Object?>>[
      for (final turn in history)
        {
          'role': turn.isUser ? 'user' : 'assistant',
          'content': AssistantLimits.clip(
            turn.text,
            turn.isUser
                ? AssistantLimits.messageChars
                : AssistantLimits.replyChars,
          ),
        },
    ];
    for (var round = 0; round < _maxRounds; round++) {
      final response = await _send('/v1/chat', {
        'messages': messages,
        'context': AssistantLimits.clip(context, AssistantLimits.contextChars),
        'companion_name': companionName,
        'tools': tools,
      });
      final calls = response['tool_calls'];
      if (calls is! List || calls.isEmpty) {
        final text = response['text'];
        if (text is! String || text.isEmpty) {
          throw AssistantException('Empty answer (${response['stop_reason']})');
        }
        return text;
      }
      // The answer goes back exactly as it came, then every result in one
      // message.
      messages.add({'role': 'assistant', 'content': response['content']});
      final results = <Map<String, Object?>>[];
      for (final call in calls) {
        if (call is! Map) continue;
        final input = call['input'];
        String result;
        var isError = false;
        try {
          result = await runTool(
            '${call['name']}',
            input is Map ? input.cast<String, Object?>() : const {},
          );
        } on Exception catch (error) {
          result = 'Failed: $error';
          isError = true;
        }
        results.add({
          'type': 'tool_result',
          'tool_use_id': call['id'],
          'content': AssistantLimits.clip(
            result,
            AssistantLimits.toolResultChars,
          ),
          if (isError) 'is_error': true,
        });
      }
      messages.add({'role': 'user', 'content': results});
    }
    throw const AssistantException('Too many tool rounds');
  }

  @override
  Future<ChatCompaction> compact({
    required String companionName,
    required String day,
    required String language,
    required List<AssistantTurn> transcript,
    required List<AssistantMemory> memories,
  }) async {
    final response = await _send('/v1/compact', {
      'day': day,
      'language': language,
      'companion_name': companionName,
      'transcript': [
        for (final turn in transcript)
          {'role': turn.isUser ? 'user' : 'assistant', 'text': turn.text},
      ],
      'memories': [
        for (final memory in memories)
          {'id': memory.id, 'fact': memory.fact, 'date': memory.day},
      ],
    });
    final summary = response['summary'];
    final remember = response['remember'];
    final forget = response['forget'];
    return (
      summary: summary is String ? summary : '',
      remember: [
        if (remember is List)
          for (final fact in remember)
            if (fact is String && fact.trim().isNotEmpty) fact.trim(),
      ],
      forget: [
        if (forget is List)
          for (final id in forget)
            if (id is int) id,
      ],
    );
  }

  @override
  Future<ReceiptReading?> readReceipt({
    required List<int> bytes,
    required String mediaType,
    required String language,
    required String currency,
    required String today,
  }) async {
    final response = await _send('/v1/receipt', {
      'image_base64': base64Encode(bytes),
      'media_type': mediaType,
      'language': language,
      'currency': currency,
      'today': today,
    });
    final amount = response['amount'];
    if (response['found'] != true || amount is! num || amount <= 0) {
      return null;
    }
    final note = response['note'];
    final date = response['date'];
    return (
      amount: amount.toDouble(),
      note: note is String ? note.trim() : '',
      category: '${response['category']}',
      day: date is String ? DateTime.tryParse(date.trim()) : null,
    );
  }

  /// Posts [body] to [path], or reads [path] when there is none.
  Future<Map<String, Object?>> _send(
    String path, [
    Map<String, Object?>? body,
  ]) async {
    final key = await _key();
    try {
      return await _request(path, body, key);
    } on AssistantException catch (error) {
      // The server may have thrown its tokens away; a new one is asked for
      // once.
      if (error.statusCode != HttpStatus.unauthorized || _session == null) {
        rethrow;
      }
      _session = null;
      return _request(path, body, await _key());
    }
  }

  /// What opens the server's doors: this install's token, or the code
  /// itself with a server from before there were tokens.
  Future<String> _key() async {
    final installId = _installId;
    if (installId == null || _accessCode.isEmpty) return _accessCode;
    final base = _baseUrl();
    final session = _session;
    if (session != null &&
        session.base == base &&
        DateTime.now().isBefore(session.until)) {
      return session.token;
    }
    _session = null;
    try {
      final answer = await _request('/v1/session', {
        'install': installId(),
      }, _accessCode);
      if (answer case {
        'token': final String token,
        'expires_in': final int seconds,
      }) {
        _session = (
          base: base,
          token: token,
          // A little early, so that it does not end on the way.
          until: DateTime.now().add(Duration(seconds: seconds - 60)),
        );
        return token;
      }
      throw const AssistantException('Unexpected session');
    } on AssistantException catch (error) {
      if (error.statusCode == HttpStatus.notFound) {
        // Not asked again before every message; now and then it is, for the
        // server may have been replaced by a newer one.
        _session = (
          base: base,
          token: _accessCode,
          until: DateTime.now().add(const Duration(hours: 1)),
        );
        return _accessCode;
      }
      // Being refused a token is not the day's allowance being used up.
      if (error.isLimit) throw AssistantException(error.message);
      rethrow;
    }
  }

  Future<Map<String, Object?>> _request(
    String path,
    Map<String, Object?>? body,
    String key,
  ) async {
    final String raw;
    final int status;
    String? userId;
    try {
      userId = await _userId?.call();
    } on Exception {
      // The store is out of reach: the server falls back to the free
      // allowance.
    }
    try {
      final base = _baseUrl().trim().replaceFirst(RegExp(r'/+$'), '');
      final request = await _httpClient
          .openUrl(body == null ? 'GET' : 'POST', Uri.parse('$base$path'))
          .timeout(_timeout);
      if (key.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $key');
      }
      if (userId != null && userId.isNotEmpty) {
        request.headers.set('X-Companion-User', userId);
      }
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }
      final response = await request.close().timeout(_timeout);
      status = response.statusCode;
      _tellCredits(response.headers);
      raw = await response.transform(utf8.decoder).join().timeout(_timeout);
    } on IOException catch (error) {
      throw AssistantException('Network: $error', isOffline: true);
    } on TimeoutException {
      throw const AssistantException('Timed out', isOffline: true);
    } on FormatException catch (error) {
      throw AssistantException('Bad address or reply: $error');
    } on ArgumentError catch (error) {
      throw AssistantException('Bad address: $error');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw AssistantException('Not JSON', statusCode: status);
    }
    if (decoded is! Map<String, Object?>) {
      throw AssistantException('Unexpected reply', statusCode: status);
    }
    if (status != HttpStatus.ok) {
      final error = decoded['error'];
      throw AssistantException(
        error is Map ? '${error['message']}' : 'Request failed',
        statusCode: status,
      );
    }
    return decoded;
  }
}
