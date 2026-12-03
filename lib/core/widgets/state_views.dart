import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../constants/app_dimens.dart';
import '../constants/app_strings.dart';
import '../network/api_exception.dart';
import '../theme/app_theme.dart';

/// User-safe text for any error that reaches the UI.
String userMessageFor(Object error) => error is ApiException
    ? error.userMessage
    : const UnknownApiException().userMessage;

/// Renders the four states every API-driven view must have (brief COM-01):
/// loading, success, empty and error (with Retry).
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.isEmpty,
    this.empty,
    this.loading,
    this.compact = false,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;

  /// Decides whether a successful result counts as empty.
  final bool Function(T data)? isEmpty;
  final Widget? empty;
  final Widget? loading;

  /// Inline (section-sized) error/loading instead of full-screen ones.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return value.when(
      // Keep showing data while a pull-to-refresh is in flight, but show the
      // loading state when retrying after an error: otherwise the old error
      // stays on screen and Retry looks like it did nothing.
      skipLoadingOnRefresh: value.hasValue,
      data: (d) => (isEmpty?.call(d) ?? false)
          ? (empty ?? const EmptyView(message: AppStrings.nothingToShow))
          : data(d),
      loading: () =>
          loading ?? (compact ? const SkeletonBlock() : const LoadingView()),
      error: (e, _) => ErrorView(
        message: userMessageFor(e),
        onRetry: onRetry,
        compact: compact,
      ),
    );
  }
}

/// Full-screen loading indicator.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.huge),
          child: CircularProgressIndicator(),
        ),
      );
}

/// Empty state: an icon, a helpful message and an optional action.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.actionKey,
    this.onAction,
    this.compact = false,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final Key? actionKey;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: compact ? AppSizes.iconLg : AppSizes.iconXl, color: AppColors.neutral),
        const SizedBox(height: AppSpacing.lg),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLargeSecondary,
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            key: actionKey,
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
        ],
      ],
    );
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.xl : AppSpacing.huge),
        child: content,
      ),
    );
  }
}

/// Error state: a friendly message and a Retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.compact = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.loss),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: Text(message, style: AppTextStyles.body)),
            TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
          ],
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.huge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: AppSizes.iconXl, color: AppColors.neutral),
            const SizedBox(height: AppSpacing.xl),
            Text(message, textAlign: TextAlign.center, style: AppTextStyles.bodyLarge),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(
                  AppSizes.retryButtonWidth,
                  AppSizes.retryButtonHeight,
                )),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}

/// A record that does not exist (TXD-05, SCH-04): retrying cannot help, so
/// this offers a way back instead of Retry.
class NotFoundView extends StatelessWidget {
  const NotFoundView({
    super.key,
    required this.title,
    required this.message,
    required this.onBack,
    this.backKey,
    this.backLabel = AppStrings.goBack,
  });

  final String title;
  final String message;
  final VoidCallback onBack;
  final Key? backKey;
  final String backLabel;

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
            Text(title, textAlign: TextAlign.center, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              key: backKey,
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: Text(backLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// A pulsing placeholder used as a skeleton while a section loads.
class SkeletonBlock extends StatefulWidget {
  const SkeletonBlock({super.key, this.height = AppSizes.skeletonHeight, this.lines = 1});

  final double height;
  final int lines;

  @override
  State<SkeletonBlock> createState() => _SkeletonBlockState();
}

class _SkeletonBlockState extends State<SkeletonBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppConstants.skeletonPulseDuration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.loading,
      child: FadeTransition(
        opacity: Tween(begin: AppOpacity.skeletonMin, end: 1.0).animate(_controller),
        child: Column(
          children: [
            for (var i = 0; i < widget.lines; i++)
              Container(
                height: widget.height,
                margin: EdgeInsets.only(bottom: i == widget.lines - 1 ? 0 : AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
