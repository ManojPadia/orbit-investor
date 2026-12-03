import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/fetched.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/providers.dart';
import '../../../auth/presentation/providers/session_controller.dart';
import '../../di.dart';
import '../../domain/entities/transaction_details.dart';

/// TXD-01: Details always requests the transaction from the API and renders
/// that response, even when the list row was passed along for the loading header.
/// Auto-disposed: leaving the screen drops it, so reopening fetches fresh.
final transactionDetailsProvider = FutureProvider.autoDispose
    .family<Fetched<TransactionDetails>, String>((ref, transactionId) {
      requireSignedIn(ref);
      return ref.watch(getTransactionDetailsProvider)(transactionId);
    });

/// TXD-06: copy the transaction ID and share a short summary.
class TransactionDetailsActions extends Notifier<void> {
  @override
  void build() {}

  void reload(String transactionId) =>
      ref.invalidate(transactionDetailsProvider(transactionId));

  Future<void> copyId(String transactionId) =>
      ref.read(copyToClipboardProvider)(transactionId);

  Future<void> share(TransactionDetails details) =>
      ref.read(shareTextProvider)(shareTextFor(details));

  /// The shared text: what happened, never payment or account details.
  static String shareTextFor(TransactionDetails details) =>
      AppStrings.transactionShareText(
        type: details.type.label,
        scheme: details.schemeName,
        amount: Fmt.money(details.amount),
        date: Fmt.date(details.date),
        status: details.status.label,
        transactionId: details.transactionId,
      );
}

final transactionDetailsActionsProvider =
    NotifierProvider<TransactionDetailsActions, void>(
      TransactionDetailsActions.new,
    );
