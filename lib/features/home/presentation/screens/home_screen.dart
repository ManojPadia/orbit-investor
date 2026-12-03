import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_keys.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/presentation/dev/dev_tools.dart';
import '../../../../core/presentation/widgets/common_widgets.dart';
import '../../../../core/presentation/widgets/confirm_dialog.dart';
import '../../../auth/domain/entities/session.dart';
import '../../../auth/presentation/providers/session_controller.dart';
import '../providers/home_providers.dart';
import '../widgets/allocation_section.dart';
import '../widgets/quick_actions_section.dart';
import '../widgets/recent_transactions_section.dart';
import '../widgets/sips_section.dart';
import '../widgets/summary_section.dart';

/// SCR-02 Home dashboard (Home tab root).
///
/// Each section is its own widget watching its own provider, so a section
/// rebuilds alone and shows its own loading / error / empty state (HOM-15).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // HOM-15: start all three requests together on first build. The list
    // below builds sections lazily, so without this a section below the fold
    // would only start loading when scrolled into view. `listen` keeps them
    // alive without rebuilding this whole screen on every change.
    ref
      ..listen(portfolioSummaryProvider, (_, _) {})
      ..listen(activeSipsProvider, (_, _) {})
      ..listen(recentTransactionsProvider, (_, _) {});

    final name = ref.watch(
      sessionControllerProvider.select(
        (auth) => auth is Authenticated ? auth.session.investor.name : '',
      ),
    );
    return Scaffold(
      appBar: AppBar(
        // Demo builds: long-press the greeting for developer settings, so
        // failures and the offline fallback can be shown while signed in
        // (logging out to reach the Login screen's copy would wipe the cache).
        title: GestureDetector(
          key: AppKeys.homeGreeting,
          onLongPress: devToolsEnabled
              ? () => ref.read(devToolsLauncherProvider)(context)
              : null,
          child: Text(
            AppStrings.greeting(name),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            key: AppKeys.logout,
            tooltip: AppStrings.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context, ref),
          ),
        ],
      ),
      // HOM-16: pull-to-refresh reloads all three sections.
      body: RefreshIndicator(
        onRefresh: () => ref.read(homeControllerProvider.notifier).refreshAll(),
        child: ListView(
          key: AppKeys.homeList,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: const [
            _OfflineNotice(),
            SummarySection(),
            SizedBox(height: AppSpacing.xl),
            QuickActionsSection(),
            SizedBox(height: AppSpacing.xl),
            AllocationSection(),
            SizedBox(height: AppSpacing.xl),
            SipsSection(),
            SizedBox(height: AppSpacing.xl),
            RecentTransactionsSection(),
          ],
        ),
      ),
    );
  }
}

/// "Offline · showing saved data from …" when any section came from the
/// encrypted cache.
/// Logging out wipes the offline cache, so one stray tap should not do it.
Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
  final confirmed = await ConfirmDialog.show(
    context,
    const ConfirmDialog(
      title: AppStrings.logoutTitle,
      message: AppStrings.logoutMessage,
      confirmLabel: AppStrings.logout,
      cancelKey: AppKeys.logoutCancel,
      confirmKey: AppKeys.logoutConfirm,
    ),
  );
  if (confirmed && context.mounted) {
    await ref.read(sessionControllerProvider.notifier).logout();
  }
}

class _OfflineNotice extends ConsumerWidget {
  const _OfflineNotice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final since = ref.watch(homeOfflineSinceProvider);
    if (since == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: OfflineBanner(savedAt: since),
    );
  }
}
