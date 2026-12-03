import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/fetched.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

/// HOM-12: the latest transactions for Home - the first page of the
/// unfiltered history, [AppConstants.homeRecentTransactionCount] rows.
class GetRecentTransactions
    implements UseCase<Fetched<List<TransactionSummary>>, NoParams> {
  const GetRecentTransactions(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Fetched<List<TransactionSummary>>> call(NoParams params) async {
    final fetched = await _repository.fetchPage(
      page: 1,
      pageSize: AppConstants.homeRecentTransactionCount,
    );
    return Fetched(fetched.data.items, cachedAt: fetched.cachedAt);
  }
}
