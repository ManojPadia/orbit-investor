import '../../../../core/domain/fetched.dart';
import '../entities/transaction.dart';
import '../entities/transaction_details.dart';
import '../entities/transaction_filter.dart';

/// The investor's transactions. Throws only `Failure`s. Each read is fresh
/// from the server or, when it cannot be reached, the last copy saved for
/// offline use (flagged by `Fetched.cachedAt`).
abstract interface class TransactionRepository {
  /// One page of the history, newest first. Pages are 1-based. [filter] is
  /// applied by the server (TXN-05).
  Future<Fetched<TransactionPage>> fetchPage({
    required int page,
    required int pageSize,
    TransactionFilter filter = TransactionFilter.none,
  });

  /// One transaction in full (TXD-01). Throws `NotFoundFailure` for an
  /// unknown id (TXD-05).
  Future<Fetched<TransactionDetails>> fetchDetails(String transactionId);
}
