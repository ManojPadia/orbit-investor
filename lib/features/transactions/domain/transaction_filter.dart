import '../../../core/enums/api_enums.dart';

/// TXN-05: the type and status chips on Transaction History. `null` means
/// "All". Filtering happens on the server (query parameters), so paging and
/// `hasMore` stay correct for the filtered list.
class TransactionFilter {
  const TransactionFilter({this.type, this.status});

  static const none = TransactionFilter();

  /// Types and statuses offered as chips: every known value, never `unknown`.
  static final typeOptions = TransactionType.values
      .where((t) => t != TransactionType.unknown)
      .toList(growable: false);
  static final statusOptions = TransactionStatus.values
      .where((s) => s != TransactionStatus.unknown)
      .toList(growable: false);

  final TransactionType? type;
  final TransactionStatus? status;

  bool get isActive => type != null || status != null;

  TransactionFilter withType(TransactionType? value) =>
      TransactionFilter(type: value, status: status);

  TransactionFilter withStatus(TransactionStatus? value) =>
      TransactionFilter(type: type, status: value);

  @override
  bool operator ==(Object other) =>
      other is TransactionFilter &&
      other.type == type &&
      other.status == status;

  @override
  int get hashCode => Object.hash(type, status);
}
