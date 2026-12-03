import 'package:intl/intl.dart';

/// The single place where numbers and dates are turned into display text
/// (brief COM-02 / COM-03). Widgets never format values themselves.
abstract final class Fmt {
  static final _money = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );
  static final _rupees = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  static final _date = DateFormat('dd MMM yyyy');
  static final _shortDate = DateFormat('dd MMM');
  static final _monthYear = DateFormat("MMM ''yy");
  static final _dateTime = DateFormat('dd MMM yyyy, hh:mm a');

  /// Uses the true minus sign (U+2212) for display.
  static const minus = '−';

  /// Portfolio and transaction amounts: `₹5,10,273.22`.
  static String money(double value) => _withSign(value, _money, signed: false);

  /// A gain or loss with an explicit sign: `+₹65,273.22`, `−₹1,200.00`.
  static String signedMoney(double value) =>
      _withSign(value, _money, signed: true);

  /// Calculator results in whole rupees: `₹23,23,391`.
  static String rupees(double value) => _withSign(value, _rupees, signed: false);

  /// Percentage with 2 decimals and a sign: `+14.67%`, `−3.10%`.
  static String signedPercent(double value) {
    final text = value.abs().toStringAsFixed(2);
    // -0.00 is shown as +0.00.
    return '${_isNegative(value) ? minus : '+'}$text%';
  }

  /// Percentage with 2 decimals, no sign: `63.39%`.
  static String percent(double value) => '${value.toStringAsFixed(2)}%';

  /// NAV with 4 decimals: `102.4567`.
  static String nav(double value) => value.toStringAsFixed(4);

  /// NAV on a chart axis, where 4 decimals would not fit: `102.5`.
  static String navAxis(double value) => value.toStringAsFixed(1);

  /// Units with 3 decimals: `1,785.432`.
  static String units(double value) =>
      NumberFormat('#,##,##0.000', 'en_IN').format(value);

  /// Dates as `16 Nov 2026`.
  static String date(DateTime value) => _date.format(value);

  /// Short date for compact cards: `05 Dec`.
  static String shortDate(DateTime value) => _shortDate.format(value);

  /// Chart axis label: `Nov '26`.
  static String monthYear(DateTime value) => _monthYear.format(value);

  /// Timestamps (status timeline) in the device's local time.
  static String dateTime(DateTime value) => _dateTime.format(value.toLocal());

  /// Compact Indian notation for chart axes: `₹5.1L`, `₹1.2Cr`, `₹45K`.
  static String compactRupees(double value) {
    final v = value.abs();
    final sign = _isNegative(value) ? minus : '';
    if (v >= 1e7) return '$sign₹${_trim(v / 1e7)}Cr';
    if (v >= 1e5) return '$sign₹${_trim(v / 1e5)}L';
    if (v >= 1e3) return '$sign₹${_trim(v / 1e3)}K';
    return '$sign₹${v.toStringAsFixed(0)}';
  }

  static String _trim(double v) =>
      v.toStringAsFixed(v >= 100 ? 0 : (v >= 10 ? 1 : 2))
          .replaceFirst(RegExp(r'\.?0+$'), '');

  /// Rounding happens here, at display time only.
  static bool _isNegative(double value) =>
      value < 0 && value.abs().toStringAsFixed(2) != '0.00';

  static String _withSign(
    double value,
    NumberFormat format, {
    required bool signed,
  }) {
    final body = format.format(value.abs());
    if (_isNegative(value)) return '$minus$body';
    return signed ? '+$body' : body;
  }
}
