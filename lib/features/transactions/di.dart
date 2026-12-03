/// Composition root of the transactions feature: the only file that knows
/// both the domain contract and its data-layer implementation.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/datasources/transaction_remote_data_source.dart';
import 'data/repositories/transaction_repository_impl.dart';
import 'domain/repositories/transaction_repository.dart';
import 'domain/usecases/get_recent_transactions.dart';
import 'domain/usecases/get_transaction_details.dart';
import 'domain/usecases/get_transaction_page.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepositoryImpl(
    TransactionRemoteDataSourceImpl(ref.watch(apiClientProvider)),
    ref.watch(cacheStoreProvider),
  ),
);

final getTransactionPageProvider = Provider<GetTransactionPage>(
  (ref) => GetTransactionPage(ref.watch(transactionRepositoryProvider)),
);

final getRecentTransactionsProvider = Provider<GetRecentTransactions>(
  (ref) => GetRecentTransactions(ref.watch(transactionRepositoryProvider)),
);

final getTransactionDetailsProvider = Provider<GetTransactionDetails>(
  (ref) => GetTransactionDetails(ref.watch(transactionRepositoryProvider)),
);
