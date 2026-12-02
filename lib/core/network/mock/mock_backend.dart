import 'dart:convert';

import '../../json/json_reader.dart';
import '../api_endpoints.dart';

/// Loads a mock JSON file by name (e.g. `portfolio.json`).
typedef MockAssetLoader = Future<String> Function(String fileName);

/// A response produced by [MockBackend].
class MockResponse {
  const MockResponse(this.statusCode, this.body);

  final int statusCode;
  final Object body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  static MockResponse error(int status, String code, String message) =>
      MockResponse(status, {
        'error': {'code': code, 'message': message},
      });
}

/// An in-process fake of the REST backend.
///
/// It plays the role of the server: it owns the dataset in `assets/mock/`,
/// shapes responses exactly like the reference responses in the brief, paginates
/// and filters transactions, issues and checks session tokens and returns
/// structured errors (`{"error": {"code", "message"}}`). It has no Flutter
/// dependency, so it is unit-testable and could be replaced by a real server
/// without touching repositories.
class MockBackend {
  MockBackend({required this._loadAsset, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final MockAssetLoader _loadAsset;
  final DateTime Function() _clock;
  final Map<String, Object?> _cache = {};

  static const demoUsername = 'demo.investor';
  static const demoPassword = 'Demo@1234';
  static const sessionLifetime = Duration(minutes: 30);
  static const maxPageSize = 50;

  Future<Object?> _json(String file) async =>
      _cache[file] ??= jsonDecode(await _loadAsset(file));

  Future<Map<String, dynamic>> _portfolio() async =>
      asJsonObject(await _json('portfolio.json'));

  /// Routes one request. [path] has no host, e.g. `/transactions/TXN1`.
  Future<MockResponse> handle({
    required String method,
    required String path,
    Map<String, dynamic> query = const {},
    Object? body,
    Map<String, dynamic> headers = const {},
  }) async {
    if (method == 'POST' && path == ApiEndpoints.login) return _login(body);

    if (!_isAuthorised(headers)) {
      return MockResponse.error(
        401,
        'UNAUTHORIZED',
        'Session token is missing or expired.',
      );
    }

    if (method != 'GET') {
      return MockResponse.error(405, 'METHOD_NOT_ALLOWED', 'Not supported.');
    }

    final segments = Uri.parse(path).pathSegments;
    return switch (segments) {
      ['portfolio', 'summary'] => _summary(),
      ['portfolio', 'holdings'] => _holdings(),
      ['schemes', final code] => _scheme(code, query['folio']?.toString()),
      ['transactions'] => _transactions(query),
      ['transactions', final id] => _transactionDetails(id),
      ['sips', 'active'] => _activeSips(),
      _ => Future.value(
        MockResponse.error(404, 'NOT_FOUND', 'Unknown endpoint.'),
      ),
    };
  }

  // ------------------------------------------------------------------ Auth

  Future<MockResponse> _login(Object? body) async {
    final map = body is Map ? body : const {};
    final username = map['username'];
    final password = map['password'];
    if (username is! String || password is! String) {
      return MockResponse.error(
        400,
        'BAD_REQUEST',
        'Username and password are required.',
      );
    }
    if (username != demoUsername || password != demoPassword) {
      return MockResponse.error(
        401,
        'INVALID_CREDENTIALS',
        'Invalid username or password.',
      );
    }
    final portfolio = await _portfolio();
    final investor = portfolio.obj('investor');
    final expiresAt = _clock().toUtc().add(sessionLifetime);
    return MockResponse(200, {
      'token': issueToken(investor.str('investorId'), expiresAt),
      'expiresAt': expiresAt.toIso8601String(),
      'investor': investor,
    });
  }

  /// A stateless, JWT-like token: `mock.<base64url(json)>`. The mock checks
  /// its expiry on every request, so expiry also works across app restarts.
  static String issueToken(String subject, DateTime expiresAt) {
    final payload = jsonEncode({
      'sub': subject,
      'exp': expiresAt.toUtc().millisecondsSinceEpoch,
    });
    return 'mock.${base64Url.encode(utf8.encode(payload))}';
  }

  bool _isAuthorised(Map<String, dynamic> headers) {
    final header = headers['Authorization'] ?? headers['authorization'];
    if (header is! String || !header.startsWith('Bearer mock.')) return false;
    try {
      final payload = header.substring('Bearer mock.'.length);
      final json = asJsonObject(
        jsonDecode(utf8.decode(base64Url.decode(payload))),
      );
      final exp = DateTime.fromMillisecondsSinceEpoch(
        json.integer('exp'),
        isUtc: true,
      );
      return _clock().toUtc().isBefore(exp);
    } on Object {
      return false;
    }
  }

  // ------------------------------------------------------------- Portfolio

  Future<MockResponse> _summary() async {
    final p = await _portfolio();
    return MockResponse(200, {
      'investor': p['investor'],
      'asOnDate': p['asOnDate'],
      'portfolioSummary': p['summary'],
      'performance': p['performance'],
      'assetAllocation': p['assetAllocation'],
    });
  }

  Future<MockResponse> _holdings() async {
    final p = await _portfolio();
    final holdings = p.list(
      'holdings',
      (h) => Map<String, dynamic>.of(h)..remove('averageNav'),
    );
    return MockResponse(200, {
      'asOnDate': p['asOnDate'],
      'summary': p['summary'],
      'holdings': holdings,
    });
  }

  Future<MockResponse> _scheme(String code, String? folio) async {
    final schemes = asJsonObject(await _json('schemes.json'));
    final scheme = schemes.objOrNull(code);
    final holding = (await _portfolio())
        .list('holdings', (h) => h)
        .where((h) => h['schemeCode'] == code && h['folioNumber'] == folio)
        .firstOrNull;
    if (scheme == null || holding == null) {
      return MockResponse.error(
        404,
        'SCHEME_NOT_FOUND',
        'No holding found for this scheme and folio.',
      );
    }
    final sip = (await _sips())
        .where((s) => s['schemeCode'] == code && s['folioNumber'] == folio)
        .firstOrNull;
    return MockResponse(200, {
      'schemeCode': scheme['schemeCode'],
      'schemeName': scheme['schemeName'],
      'category': scheme['category'],
      'subCategory': scheme['subCategory'],
      'plan': scheme['plan'],
      'option': scheme['option'],
      'riskLevel': scheme['riskLevel'],
      'holding': {
        for (final key in const [
          'folioNumber',
          'units',
          'averageNav',
          'currentNav',
          'navDate',
          'investedAmount',
          'currentValue',
          'returns',
          'absoluteReturnPercent',
        ])
          key: holding[key],
      },
      'fundInfo': scheme['fundInfo'],
      'activeSip': sip == null
          ? null
          : {
              'sipId': sip['sipId'],
              'amount': sip['amount'],
              'frequency': sip['frequency'],
              'nextInstalmentDate': sip['nextInstalmentDate'],
            },
      'navHistory': scheme['navHistory'],
    });
  }

  // ---------------------------------------------------------- Transactions

  Future<List<Map<String, dynamic>>> _allTransactions() async {
    final raw = await _json('transactions.json');
    if (raw is! List) throw const FormatException('transactions.json');
    return [for (final t in raw) asJsonObject(t)];
  }

  static const _listFields = [
    'transactionId',
    'schemeCode',
    'schemeName',
    'folioNumber',
    'transactionType',
    'transactionDate',
    'amount',
    'status',
  ];

  Future<MockResponse> _transactions(Map<String, dynamic> query) async {
    final page = int.tryParse('${query['page'] ?? 1}');
    final pageSize = int.tryParse('${query['pageSize'] ?? 10}');
    if (page == null ||
        page < 1 ||
        pageSize == null ||
        pageSize < 1 ||
        pageSize > maxPageSize) {
      return MockResponse.error(
        400,
        'BAD_REQUEST',
        'page must be >= 1 and pageSize between 1 and $maxPageSize.',
      );
    }
    final type = query['type']?.toString();
    final status = query['status']?.toString();

    final filtered = (await _allTransactions())
        .where(
          (t) => type == null || type.isEmpty || t['transactionType'] == type,
        )
        .where((t) => status == null || status.isEmpty || t['status'] == status)
        .toList();

    final start = (page - 1) * pageSize;
    final items = filtered
        .skip(start)
        .take(pageSize)
        .map((t) => {for (final f in _listFields) f: t[f]})
        .toList();

    return MockResponse(200, {
      'items': items,
      'page': page,
      'pageSize': pageSize,
      'totalItems': filtered.length,
      'hasMore': start + items.length < filtered.length,
    });
  }

  Future<MockResponse> _transactionDetails(String id) async {
    final txn = (await _allTransactions())
        .where((t) => t['transactionId'] == id)
        .firstOrNull;
    if (txn == null) {
      return MockResponse.error(
        404,
        'TRANSACTION_NOT_FOUND',
        'No transaction exists with this ID.',
      );
    }
    return MockResponse(200, txn);
  }

  // ------------------------------------------------------------------ SIPs

  Future<List<Map<String, dynamic>>> _sips() async =>
      asJsonObject(await _json('sips.json')).list('sips', (s) => s);

  Future<MockResponse> _activeSips() async =>
      MockResponse(200, (await _json('sips.json'))!);
}
