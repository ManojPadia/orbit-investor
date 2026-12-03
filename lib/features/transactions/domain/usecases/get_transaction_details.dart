import '../../../../core/domain/fetched.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/transaction_details.dart';
import '../repositories/transaction_repository.dart';

/// TXD-01: one transaction in full, always from the API.
class GetTransactionDetails
    implements UseCase<Fetched<TransactionDetails>, String> {
  const GetTransactionDetails(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Fetched<TransactionDetails>> call(String transactionId) =>
      _repository.fetchDetails(transactionId);
}
