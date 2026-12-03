/// Composition root of the portfolio feature: the only file that knows both
/// the domain contract and its data-layer implementation.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/datasources/portfolio_remote_data_source.dart';
import 'data/repositories/portfolio_repository_impl.dart';
import 'domain/repositories/portfolio_repository.dart';
import 'domain/usecases/get_holdings.dart';
import 'domain/usecases/get_portfolio_summary.dart';
import 'domain/usecases/get_scheme_details.dart';

final portfolioRepositoryProvider = Provider<PortfolioRepository>(
  (ref) => PortfolioRepositoryImpl(
    PortfolioRemoteDataSourceImpl(ref.watch(apiClientProvider)),
    ref.watch(cacheStoreProvider),
  ),
);

final getPortfolioSummaryProvider = Provider<GetPortfolioSummary>(
  (ref) => GetPortfolioSummary(ref.watch(portfolioRepositoryProvider)),
);

final getHoldingsProvider = Provider<GetHoldings>(
  (ref) => GetHoldings(ref.watch(portfolioRepositoryProvider)),
);

final getSchemeDetailsProvider = Provider<GetSchemeDetails>(
  (ref) => GetSchemeDetails(ref.watch(portfolioRepositoryProvider)),
);
