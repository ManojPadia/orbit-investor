import '../../../core/presentation/enum_labels.dart';
import '../domain/entities/transaction_details.dart';

extension TransactionDetailsLabels on TransactionDetails {
  /// COM-04: a known category's label, or the API's own wording for one the
  /// app does not know ("Other" when it sent none).
  String get categoryLabel => categoryName ?? category.label;
}
