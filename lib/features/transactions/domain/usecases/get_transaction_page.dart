import '../../../../core/domain/fetched.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/transaction.dart';
import '../entities/transaction_filter.dart';
import '../repositories/transaction_repository.dart';

class TransactionPageParams {
  const TransactionPageParams({
    required this.page,
    required this.pageSize,
    this.filter = TransactionFilter.none,
  });

  /// 1-based.
  final int page;
  final int pageSize;
  final TransactionFilter filter;
}

/// TXN-01/02/05: one page of the history, filtered on the server.
class GetTransactionPage
    implements UseCase<Fetched<TransactionPage>, TransactionPageParams> {
  const GetTransactionPage(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Fetched<TransactionPage>> call(TransactionPageParams params) =>
      _repository.fetchPage(
        page: params.page,
        pageSize: params.pageSize,
        filter: params.filter,
      );
}
