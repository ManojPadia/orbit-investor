import '../../../../core/domain/fetched.dart';
import '../entities/holding.dart';
import '../entities/portfolio_summary.dart';
import '../entities/scheme_details.dart';

/// The investor's portfolio. Throws only `Failure`s. Each read is fresh from
/// the server or, when it cannot be reached, the last copy saved for offline
/// use (flagged by `Fetched.cachedAt`).
abstract interface class PortfolioRepository {
  /// Totals, performance and allocation (brief 5.2).
  Future<Fetched<PortfolioSummary>> fetchSummary();

  /// Every holding with the portfolio totals (POR-01/02).
  Future<Fetched<Holdings>> fetchHoldings();

  /// One scheme in one folio (SCH-01). Throws `NotFoundFailure` when the
  /// scheme is not held in that folio (SCH-04).
  Future<Fetched<SchemeDetails>> fetchScheme({
    required String schemeCode,
    required String folioNumber,
  });
}
