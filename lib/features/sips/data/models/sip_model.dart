import 'package:json_annotation/json_annotation.dart';

import '../../../../core/data/api_enum_codec.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/entities/sip.dart';

part 'sip_model.g.dart';

/// The body of `GET /sips/active` (brief 5.7). The count and monthly total
/// come from the API's `summary`.
@JsonSerializable()
class ActiveSipsModel {
  const ActiveSipsModel({
    required this.activeCount,
    required this.totalMonthlyAmount,
    required this.sips,
  });

  factory ActiveSipsModel.fromJson(Map<String, dynamic> json) =>
      _$ActiveSipsModelFromJson(json);

  /// Without a summary the count falls back to the number of SIPs listed.
  @JsonKey(readValue: _readActiveCount)
  final int activeCount;

  @JsonKey(readValue: _readFromSummary, defaultValue: 0)
  final double totalMonthlyAmount;

  /// In API order: sorted by next instalment date (HOM-09).
  @JsonKey(defaultValue: <SipModel>[])
  final List<SipModel> sips;

  ActiveSips toEntity() => ActiveSips(
        activeCount: activeCount,
        totalMonthlyAmount: totalMonthlyAmount,
        sips: [for (final sip in sips) sip.toEntity()],
      );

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
class SipModel {
  const SipModel({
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

  factory SipModel.fromJson(Map<String, dynamic> json) => _$SipModelFromJson(json);

  final String sipId;
  final String schemeCode;
  final String schemeName;
  @JsonKey(defaultValue: '')
  final String folioNumber;
  final double amount;

  /// COM-04: an unknown frequency becomes `SipFrequency.unknown`.
  @JsonKey(fromJson: parseSipFrequency)
  final SipFrequency frequency;
  final DateTime? startDate;

  /// Null for an open-ended SIP.
  final DateTime? endDate;
  final DateTime nextInstalmentDate;
  @JsonKey(defaultValue: 0)
  final int instalmentsPaid;
  final int? totalInstalments;

  Sip toEntity() => Sip(
        sipId: sipId,
        schemeCode: schemeCode,
        schemeName: schemeName,
        folioNumber: folioNumber,
        amount: amount,
        frequency: frequency,
        startDate: startDate,
        endDate: endDate,
        nextInstalmentDate: nextInstalmentDate,
        instalmentsPaid: instalmentsPaid,
        totalInstalments: totalInstalments,
      );
}
