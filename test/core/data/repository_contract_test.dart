import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/data/network/api_client.dart';
import 'package:orbit_investor/core/data/storage/cache_store.dart';
import 'package:orbit_investor/core/domain/failures.dart';
import 'package:orbit_investor/core/domain/fetched.dart';
import 'package:orbit_investor/features/portfolio/data/datasources/portfolio_remote_data_source.dart';
import 'package:orbit_investor/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:orbit_investor/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:orbit_investor/features/sips/data/datasources/sip_remote_data_source.dart';
import 'package:orbit_investor/features/sips/data/repositories/sip_repository_impl.dart';
import 'package:orbit_investor/features/sips/domain/repositories/sip_repository.dart';
import 'package:orbit_investor/features/transactions/data/datasources/transaction_remote_data_source.dart';
import 'package:orbit_investor/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:orbit_investor/features/transactions/domain/repositories/transaction_repository.dart';

import '../../helpers/scripted_adapter.dart';

/// Every read endpoint behind every repository, run through every wire
/// failure (brief 4.3): each failure becomes the right typed
/// `Failure`, and only the network-type ones (offline, timeout, 5xx)
/// may fall back to the encrypted cache. 404, 401 and bad bodies are never
/// hidden by an old cached copy.
typedef _Read = Future<Fetched<Object?>> Function(_Repos repos);

class _Repos {
  _Repos(ApiClient api, CacheStore cache)
    : portfolio = PortfolioRepositoryImpl(PortfolioRemoteDataSourceImpl(api), cache),
      sips = SipRepositoryImpl(SipRemoteDataSourceImpl(api), cache),
      transactions = TransactionRepositoryImpl(
        TransactionRemoteDataSourceImpl(api),
        cache,
      );

  final PortfolioRepository portfolio;
  final SipRepository sips;
  final TransactionRepository transactions;
}

final Map<String, _Read> _endpoints = {
  'portfolio summary': (r) => r.portfolio.fetchSummary(),
  'holdings': (r) => r.portfolio.fetchHoldings(),
  'scheme details': (r) =>
      r.portfolio.fetchScheme(schemeCode: 'S104', folioNumber: '2034567891'),
  'active SIPs': (r) => r.sips.fetchActiveSips(),
  'transactions page': (r) => r.transactions.fetchPage(page: 1, pageSize: 10),
  'transaction details': (r) => r.transactions.fetchDetails('TXN26111801'),
};

/// The exception each failure must become, and whether a cached copy may
/// be served instead.
final Map<WireFailure, (TypeMatcher<Failure>, bool)> _expected = {
  WireFailure.offline: (isA<NoInternetFailure>(), true),
  WireFailure.timeout: (isA<TimeoutFailure>(), true),
  WireFailure.serverError: (
    isA<ServerFailure>().having((e) => e.statusCode, 'status', 500),
    true,
  ),
  WireFailure.serviceUnavailable: (
    isA<ServerFailure>().having((e) => e.statusCode, 'status', 503),
    true,
  ),
  WireFailure.notFound: (isA<NotFoundFailure>(), false),
  WireFailure.unauthorized: (isA<UnauthorizedFailure>(), false),
  WireFailure.wrongShape: (isA<InvalidResponseFailure>(), false),
  WireFailure.notJson: (isA<InvalidResponseFailure>(), false),
};

void main() {
  late ScriptedAdapter adapter;
  late InMemoryCacheStore cache;
  late _Repos repos;

  setUp(() {
    adapter = ScriptedAdapter(mockBackendReplies());
    cache = InMemoryCacheStore();
    repos = _Repos(ApiClient(scriptedDio(adapter)), cache);
  });

  test('covers every failure the error mapper distinguishes', () {
    expect(_expected.keys, unorderedEquals(WireFailure.values));
  });

  for (final MapEntry(key: name, value: read) in _endpoints.entries) {
    group(name, () {
      test('success: parsed into models and cached', () async {
        final fetched = await read(repos);
        expect(fetched.isFromCache, isFalse);
        expect(fetched.data, isNotNull);
        expect(cache.entries, hasLength(1));
      });

      for (final MapEntry(key: failure, value: (matcher, fallsBack))
          in _expected.entries) {
        test('${failure.name} with nothing cached → typed error', () async {
          adapter.handler = failure.reply;
          await expectLater(read(repos), throwsA(matcher));
          expect(cache.entries, isEmpty);
        });

        test('${failure.name} with a cached copy → '
            '${fallsBack ? 'served from cache' : 'still the error'}', () async {
          await read(repos);
          adapter.handler = failure.reply;
          if (fallsBack) {
            final fetched = await read(repos);
            expect(fetched.isFromCache, isTrue);
            expect(fetched.cachedAt, isNotNull);
          } else {
            await expectLater(read(repos), throwsA(matcher));
          }
        });
      }
    });
  }
}
