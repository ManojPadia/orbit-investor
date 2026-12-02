import 'package:json_annotation/json_annotation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/enums/api_enums.dart';

part 'sip.g.dart';

/// `GET /sips/active` (brief 5.7). The count and monthly total come from the
/// API's `summary` and are shown as-is (never summed on the device).
@JsonSerializable()
class ActiveSips {
  const ActiveSips({
    required this.activeCount,
    required this.totalMonthlyAmount,
    required this.sips,
  });

  factory ActiveSips.fromJson(Map<String, dynamic> json) =>
      _$ActiveSipsFromJson(json);

  /// Without a summary the count falls back to the number of SIPs listed.
  @JsonKey(readValue: _readActiveCount)
  final int activeCount;

  @JsonKey(readValue: _readFromSummary, defaultValue: 0)
  final double totalMonthlyAmount;

  /// In API order: sorted by next instalment date (HOM-09).
  @JsonKey(defaultValue: <Sip>[])
  final List<Sip> sips;

  bool get isEmpty => sips.isEmpty;

  static Object? _readFromSummary(Map<dynamic, dynamic> json, String key) =>
      switch (json['summary']) {
        final Map<dynamic, dynamic> summary => summary[key],
        _ => null,
      };

  static Object? _readActiveCount(Map<dynamic, dynamic> json, String _) =>
      _readFromSummary(json, 'activeSipCount') ??
      switch (json['sips']) {
        final List<dynamic> sips => sips.length,
        _ => 0,
      };
}

@JsonSerializable()
class Sip {
  const Sip({
    required this.sipId,
    required this.schemeCode,
    required this.schemeName,
    required this.folioNumber,
    required this.amount,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.nextInstalmentDate,
    required this.instalmentsPaid,
    required this.totalInstalments,
  });

  factory Sip.fromJson(Map<String, dynamic> json) => _$SipFromJson(json);

  final String sipId;
  final String schemeCode;
  final String schemeName;
  @JsonKey(defaultValue: '')
  final String folioNumber;
  final double amount;

  /// COM-04: an unknown frequency becomes [SipFrequency.unknown].
  @JsonKey(fromJson: SipFrequency.fromApi)
  final SipFrequency frequency;
  final DateTime? startDate;

  /// Null for an open-ended SIP.
  final DateTime? endDate;
  final DateTime nextInstalmentDate;
  @JsonKey(defaultValue: 0)
  final int instalmentsPaid;
  final int? totalInstalments;

  /// HOM-11: the next instalment is today or within
  /// [AppConstants.sipDueSoonDays] calendar days. Past dates are not "due
  /// soon" (the API should already have moved them forward).
  bool isDueSoon(DateTime today) {
    final from = DateTime(today.year, today.month, today.day);
    final due = DateTime(
      nextInstalmentDate.year,
      nextInstalmentDate.month,
      nextInstalmentDate.day,
    );
    // Days between two local midnights; rounding absorbs DST shifts.
    final days = (due.difference(from).inHours / Duration.hoursPerDay).round();
    return days >= 0 && days <= AppConstants.sipDueSoonDays;
  }
}
