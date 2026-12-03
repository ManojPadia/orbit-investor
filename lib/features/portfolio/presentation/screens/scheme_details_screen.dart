import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/failures.dart';
import '../../../../core/domain/fetched.dart';
import '../../../../core/presentation/enum_labels.dart';
import '../../../../core/presentation/format/formatters.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../../../core/presentation/widgets/state_views.dart';
import '../../domain/entities/scheme_details.dart';
import '../providers/portfolio_providers.dart';
import '../widgets/category_tag.dart';
import '../widgets/nav_history_chart.dart';

/// SCR-06 Scheme Details, pushed on the Portfolio tab's stack (SCH-01..04).
class SchemeDetailsScreen extends ConsumerWidget {
  const SchemeDetailsScreen({
    super.key,
    required this.schemeCode,
    this.folioNumber,
  });

  final String schemeCode;

  /// From the tapped holding. Null on a restored or deep-linked route.
  final String? folioNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = (schemeCode: schemeCode, folioNumber: folioNumber);
    final value = ref.watch(schemeDetailsProvider(scheme));
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.schemeDetailsTitle)),
      // SCH-04: a scheme not held in this folio gets its own message and a
      // way back; Retry cannot help.
      body: value.error is NotFoundFailure
          ? NotFoundView(
              title: AppStrings.schemeNotFound,
              message: AppStrings.schemeNotFoundMessage,
              backKey: AppKeys.schemeNotFoundBack,
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(Routes.portfolio),
            )
          : AsyncValueView(
              value: value,
              onRetry: () => ref
                  .read(schemeDetailsActionsProvider.notifier)
                  .reload(scheme),
              data: (fetched) => _SchemeBody(fetched: fetched),
            ),
    );
  }
}

class _SchemeBody extends StatelessWidget {
  const _SchemeBody({required this.fetched});

  final Fetched<SchemeDetails> fetched;

  @override
  Widget build(BuildContext context) {
    final scheme = fetched.data;
    final savedAt = fetched.cachedAt;
    final sip = scheme.activeSip;
    return ListView(
      key: AppKeys.schemeDetailsBody,
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        if (savedAt != null) ...[
          OfflineBanner(savedAt: savedAt),
          const SizedBox(height: AppSpacing.lg),
        ],
        _HeaderCard(scheme: scheme),
        const SizedBox(height: AppSpacing.lg),
        _HoldingCard(holding: scheme.holding),
        if (scheme.canChartNav) ...[
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: AppStrings.navHistorySection,
            child: NavHistoryChart(points: scheme.navHistory),
          ),
        ],
        // SCH-03: shown only when the folio has an active SIP.
        if (sip != null) ...[
          const SizedBox(height: AppSpacing.lg),
          _ActiveSipCard(sip: sip),
        ],
        const SizedBox(height: AppSpacing.lg),
        _FundInfoCard(info: scheme.fundInfo),
      ],
    );
  }
}

/// Name, category / sub-category, plan / option and the riskometer (SCH-02).
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.scheme});

  final SchemeDetails scheme;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(scheme.schemeName, style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              CategoryTag(
                category: scheme.category,
                subCategory: scheme.subCategory,
              ),
              Semantics(
                label: AppStrings.riskometer,
                child: TagPill(
                  text: AppStrings.riskLabel(scheme.riskLevel.label),
                  color: _riskColor(scheme.riskLevel),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.dotSeparated(scheme.plan.label, scheme.option.label),
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }

  /// Low risk reads green, moderate amber, high red.
  static Color _riskColor(RiskLevel level) => switch (level) {
    RiskLevel.low || RiskLevel.lowToModerate => AppColors.gain,
    RiskLevel.moderate => AppColors.pending,
    RiskLevel.moderatelyHigh ||
    RiskLevel.high ||
    RiskLevel.veryHigh => AppColors.loss,
    RiskLevel.unknown => AppColors.neutral,
  };
}

/// "My holding": units 3dp, NAVs 4dp, amounts as sent (SCH-02).
class _HoldingCard extends StatelessWidget {
  const _HoldingCard({required this.holding});

  final SchemeHolding holding;

  @override
  Widget build(BuildContext context) {
    final averageNav = holding.averageNav;
    final navDate = holding.navDate;
    final currentNav = Fmt.nav(holding.currentNav);
    return SectionCard(
      title: AppStrings.myHoldingSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow(AppStrings.folioNumber, holding.folioNumber),
          InfoRow(AppStrings.units, Fmt.units(holding.units)),
          if (averageNav != null)
            InfoRow(AppStrings.averageNav, Fmt.nav(averageNav)),
          InfoRow(
            AppStrings.currentNav,
            navDate == null
                ? currentNav
                : AppStrings.navAsOf(currentNav, Fmt.date(navDate)),
          ),
          InfoRow(AppStrings.investedAmount, Fmt.money(holding.investedAmount)),
          InfoRow(AppStrings.currentValue, Fmt.money(holding.currentValue)),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.returns,
                    style: AppTextStyles.bodySecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Flexible(
                  child: ChangeText(
                    amount: holding.returns,
                    percent: holding.absoluteReturnPercent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// SCH-03: the folio's active SIP in this scheme.
class _ActiveSipCard extends StatelessWidget {
  const _ActiveSipCard({required this.sip});

  final ActiveSip sip;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      key: AppKeys.schemeActiveSip,
      title: AppStrings.activeSipSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow(AppStrings.sipId, sip.sipId),
          InfoRow(AppStrings.sipAmount, Fmt.money(sip.amount)),
          InfoRow(AppStrings.sipFrequency, sip.frequency.label),
          InfoRow(
            AppStrings.sipNextInstalment,
            Fmt.date(sip.nextInstalmentDate),
          ),
        ],
      ),
    );
  }
}

/// Fund facts (SCH-02). A missing value hides its row.
class _FundInfoCard extends StatelessWidget {
  const _FundInfoCard({required this.info});

  final FundInfo info;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String?)>[
      (AppStrings.benchmark, info.benchmark),
      (AppStrings.fundManager, info.fundManager),
      (AppStrings.expenseRatio, info.expenseRatioPercent.map(Fmt.percent)),
      (AppStrings.exitLoad, info.exitLoad),
      (AppStrings.minSipAmount, info.minSipAmount.map(Fmt.rupees)),
      (AppStrings.minLumpsumAmount, info.minLumpsumAmount.map(Fmt.rupees)),
    ];
    return SectionCard(
      title: AppStrings.fundInfoSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in rows)
            if (value != null) InfoRow(label, value),
        ],
      ),
    );
  }
}

extension on double? {
  String? map(String Function(double) format) {
    final v = this;
    return v == null ? null : format(v);
  }
}
