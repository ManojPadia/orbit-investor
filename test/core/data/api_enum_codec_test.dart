import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/data/api_enum_codec.dart';
import 'package:orbit_investor/core/domain/enums.dart';
import 'package:orbit_investor/core/presentation/enum_labels.dart';

void main() {
  test('known API values map to readable labels', () {
    expect(parseTransactionType('REDEMPTION').label, 'Redemption');
    expect(parseTransactionType('SWITCH_IN').label, 'Switch In');
    expect(parseTransactionStatus('SUCCESS').label, 'Successful');
    expect(parseRiskLevel('VERY_HIGH').label, 'Very High');
    expect(parsePaymentMode('MANDATE'), PaymentMode.mandate);
  });

  test('parsing is tolerant of case and whitespace', () {
    expect(parseTransactionStatus(' pending '), TransactionStatus.pending);
  });

  test('unknown or missing values fall back to "Other" without throwing', () {
    expect(parseTransactionType('DIVIDEND_PAYOUT'), TransactionType.unknown);
    expect(parseTransactionType('DIVIDEND_PAYOUT').label, 'Other');
    expect(parseAssetCategory('GOLD'), AssetCategory.unknown);
    expect(parseSipFrequency(null), SipFrequency.unknown);
    // The empty api value of `unknown` must never match.
    expect(parseTransactionStatus(''), TransactionStatus.unknown);
  });
}
