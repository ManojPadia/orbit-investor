import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_keys.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/enums/api_enums.dart';
import '../../../core/format/formatters.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/cached_fetch.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/state_views.dart';
import '../application/transaction_details_providers.dart';
import '../domain/transaction.dart';
import '../domain/transaction_details.dart';
import 'widgets/status_timeline.dart';

/// SCR-04 Transaction Details, pushed on the Home tab's stack (TXD-01..06).
class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({
    super.key,
    required this.transactionId,
    this.preview,
  });

  final String transactionId;

  /// The tapped list row, shown while the details load (TXD-01).
  final TransactionSummary? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(transactionDetailsProvider(transactionId));
    final details = value.value?.data;
    final actions = ref.read(transactionDetailsActionsProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.transactionDetailsTitle),
        actions: [
          if (details != null)
            IconButton(
              key: AppKeys.transactionShare,
              tooltip: AppStrings.shareTransaction,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => actions.share(details),
            ),
        ],
      ),
      // TXD-05: an unknown id gets its own message and a way back, not the
      // generic error with Retry (retrying cannot help).
      body: value.error is NotFoundException
          ? const _NotFoundView()
          : AsyncValueView(
              value: value,
              onRetry: () => actions.reload(transactionId),
              loading: _LoadingView(preview: preview),
              data: (fetched) => _DetailsBody(fetched: fetched),
            ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({required this.fetched});

  final Fetched<TransactionDetails> fetched;

  @override
  Widget build(BuildContext context) {
    final details = fetched.data;
    final savedAt = fetched.cachedAt;
    return ListView(
      key: AppKeys.transactionDetailsBody,
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        if (savedAt != null) ...[
          OfflineBanner(savedAt: savedAt),
          const SizedBox(height: AppSpacing.lg),
        ],
        _HeaderCard(
          type: details.type,
          date: details.date,
          amount: details.amount,
          status: details.status,
          statusMessage: details.statusMessage,
        ),
        if (details.showsFailure) ...[
          const SizedBox(height: AppSpacing.lg),
          _FailureBox(reason: details.failureReason!),
        ],
        const SizedBox(height: AppSpacing.lg),
        _SchemeCard(details: details),
        const SizedBox(height: AppSpacing.lg),
        _TransactionCard(details: details),
        if (details.isAwaitingAllotment || details.hasAllotment) ...[
          const SizedBox(height: AppSpacing.lg),
          _AllotmentCard(details: details),
        ],
        if (details.charges != null || details.netAmount != null) ...[
          const SizedBox(height: AppSpacing.lg),
          _ChargesCard(details: details),
        ],
        if (details.paymentMode != null ||
            details.bankName != null ||
            details.maskedAccountNumber != null) ...[
          const SizedBox(height: AppSpacing.lg),
          _PaymentCard(details: details),
        ],
        if (details.statusHistory.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: AppStrings.detailsTimelineSection,
            child: StatusTimeline(
              events: details.statusHistory,
              status: details.status,
            ),
          ),
        ],
      ],
    );
  }
}

/// Amount, status badge and status message (TXD-02). Also used, from the
/// list row, as the loading header.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.type,
    required this.date,
    required this.amount,
    required this.status,
    this.statusMessage,
  });

  final TransactionType type;
  final DateTime date;
  final double amount;
  final TransactionStatus status;
  final String? statusMessage;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.dotSeparated(type.label, Fmt.date(date)),
            style: AppTextStyles.captionSecondary,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(Fmt.money(amount), style: AppTextStyles.amountHero),
              StatusBadge(status),
            ],
          ),
          if (statusMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(statusMessage!, style: AppTextStyles.bodySecondary),
          ],
        ],
      ),
    );
  }
}

/// TXD-03: a FAILED transaction's reason, prominent and error-styled.
class _FailureBox extends StatelessWidget {
  const _FailureBox({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: AppKeys.transactionFailureBox,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.loss.withValues(alpha: AppOpacity.tint),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.loss.withValues(alpha: AppOpacity.border),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.loss),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.failureReason,
                  style: AppTextStyles.errorTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(reason, style: AppTextStyles.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SchemeCard extends StatelessWidget {
  const _SchemeCard({required this.details});

  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: AppStrings.detailsSchemeSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(details.schemeName, style: AppTextStyles.bodyStrong),
          InfoRow(AppStrings.category, details.categoryLabel),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.details});

  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final instalment = details.instalmentNumber;
    final sipId = details.sipId;
    return SectionCard(
      title: AppStrings.detailsTransactionSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TransactionIdRow(transactionId: details.transactionId),
          InfoRow(AppStrings.transactionType, details.type.label),
          InfoRow(AppStrings.transactionDate, Fmt.date(details.date)),
          if (details.folioNumber.isNotEmpty)
            InfoRow(AppStrings.folioNumber, details.folioNumber),
          // TXD-03: hidden, not "–", when the API sends null (non-SIP).
          if (sipId != null) InfoRow(AppStrings.sipId, sipId),
          if (instalment != null)
            InfoRow(AppStrings.instalmentNumber, '$instalment'),
        ],
      ),
    );
  }
}

/// The transaction ID with a copy button (TXD-06).
class _TransactionIdRow extends ConsumerWidget {
  const _TransactionIdRow({required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(child: InfoRow(AppStrings.transactionId, transactionId)),
        IconButton(
          key: AppKeys.transactionCopyId,
          tooltip: AppStrings.copyTransactionId,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.copy, size: AppSizes.iconSm),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await ref
                .read(transactionDetailsActionsProvider.notifier)
                .copyId(transactionId);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text(AppStrings.transactionIdCopied)),
              );
          },
        ),
      ],
    );
  }
}

class _AllotmentCard extends StatelessWidget {
  const _AllotmentCard({required this.details});

  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final nav = details.nav;
    final navDate = details.navDate;
    final units = details.units;
    return SectionCard(
      title: AppStrings.detailsAllotmentSection,
      child: details.isAwaitingAllotment
          // TXD-03: PENDING has no NAV, NAV date or units yet.
          ? Row(
              children: [
                const Icon(
                  Icons.hourglass_top,
                  size: AppSizes.iconSm,
                  color: AppColors.pending,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    AppStrings.awaitingAllotment,
                    style: AppTextStyles.bodyStrong,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (nav != null) InfoRow(AppStrings.nav, Fmt.nav(nav)),
                if (navDate != null)
                  InfoRow(AppStrings.navDate, Fmt.date(navDate)),
                if (units != null) InfoRow(AppStrings.units, Fmt.units(units)),
              ],
            ),
    );
  }
}

/// TXD-04: every number exactly as the API sent it; nothing is summed here.
class _ChargesCard extends StatelessWidget {
  const _ChargesCard({required this.details});

  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final charges = details.charges;
    final netAmount = details.netAmount;
    final rows = <(String, double?)>[
      (AppStrings.stampDuty, charges?.stampDuty),
      (AppStrings.stt, charges?.stt),
      (AppStrings.exitLoad, charges?.exitLoad),
      (AppStrings.totalCharges, charges?.totalCharges),
    ];
    return SectionCard(
      title: AppStrings.detailsChargesSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, amount) in rows)
            if (amount != null) InfoRow(label, Fmt.money(amount)),
          if (netAmount != null) ...[
            const Divider(),
            InfoRow(
              AppStrings.netAmount,
              Fmt.money(netAmount),
              valueStyle: AppTextStyles.title,
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.details});

  final TransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final mode = details.paymentMode;
    final bank = details.bankName;
    final account = details.maskedAccountNumber;
    return SectionCard(
      title: AppStrings.detailsPaymentSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mode != null) InfoRow(AppStrings.paymentMode, mode.label),
          if (bank != null) InfoRow(AppStrings.bankName, bank),
          // Already masked by the API; shown as received.
          if (account != null) InfoRow(AppStrings.accountNumber, account),
        ],
      ),
    );
  }
}

/// TXD-01: while loading, the list row (when there is one) fills the header
/// and skeletons stand in for the rest.
class _LoadingView extends StatelessWidget {
  const _LoadingView({this.preview});

  final TransactionSummary? preview;

  /// Skeleton cards standing in for the detail sections.
  static const _skeletonCards = 3;

  @override
  Widget build(BuildContext context) {
    final row = preview;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        if (row != null) ...[
          _HeaderCard(
            type: row.type,
            date: row.date,
            amount: row.amount,
            status: row.status,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        const SkeletonBlock(lines: _skeletonCards),
      ],
    );
  }
}

/// TXD-05: the transaction does not exist.
class _NotFoundView extends StatelessWidget {
  const _NotFoundView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.huge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off,
              size: AppSizes.iconXl,
              color: AppColors.neutral,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              AppStrings.transactionNotFound,
              textAlign: TextAlign.center,
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.transactionNotFoundMessage,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              key: AppKeys.transactionNotFoundBack,
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(Routes.transactions),
              icon: const Icon(Icons.arrow_back),
              label: const Text(AppStrings.goBack),
            ),
          ],
        ),
      ),
    );
  }
}
