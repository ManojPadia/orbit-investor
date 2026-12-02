import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/core/enums/api_enums.dart';

void main() {
  test('known API values map to readable labels', () {
    expect(TransactionType.fromApi('REDEMPTION').label, 'Redemption');
    expect(TransactionType.fromApi('SWITCH_IN').label, 'Switch In');
    expect(TransactionStatus.fromApi('SUCCESS').label, 'Successful');
    expect(RiskLevel.fromApi('VERY_HIGH').label, 'Very High');
    expect(PaymentMode.fromApi('MANDATE'), PaymentMode.mandate);
  });

  test('parsing is tolerant of case and whitespace', () {
    expect(TransactionStatus.fromApi(' pending '), TransactionStatus.pending);
  });

  test('unknown or missing values fall back to "Other" without throwing', () {
    expect(TransactionType.fromApi('DIVIDEND_PAYOUT'), TransactionType.unknown);
    expect(TransactionType.fromApi('DIVIDEND_PAYOUT').label, 'Other');
    expect(AssetCategory.fromApi('GOLD'), AssetCategory.unknown);
    expect(SipFrequency.fromApi(null), SipFrequency.unknown);
    // The empty api value of `unknown` must never match.
    expect(TransactionStatus.fromApi(''), TransactionStatus.unknown);
  });
}
