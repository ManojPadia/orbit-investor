import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      // Keep showing data while a pull-to-refresh is in flight.
      skipLoadingOnRefresh: true,
      data: (d) => (isEmpty?.call(d) ?? false)
          ? (empty ?? const EmptyView(message: 'Nothing to show yet'))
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
          padding: EdgeInsets.all(32),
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
    this.onAction,
    this.compact = false,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: compact ? 36 : 64, color: AppColors.neutral),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: AppColors.textSecondary),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ],
    );
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 32),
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
    final text = Theme.of(context).textTheme;
    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.loss),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: text.bodyMedium)),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 64, color: AppColors.neutral),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: text.bodyLarge),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// A pulsing placeholder used as a skeleton while a section loads.
class SkeletonBlock extends StatefulWidget {
  const SkeletonBlock({super.key, this.height = 96, this.lines = 1});

  final double height;
  final int lines;

  @override
  State<SkeletonBlock> createState() => _SkeletonBlockState();
}

class _SkeletonBlockState extends State<SkeletonBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: FadeTransition(
        opacity: Tween(begin: 0.45, end: 1.0).animate(_controller),
        child: Column(
          children: [
            for (var i = 0; i < widget.lines; i++)
              Container(
                height: widget.height,
                margin: EdgeInsets.only(bottom: i == widget.lines - 1 ? 0 : 8),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
