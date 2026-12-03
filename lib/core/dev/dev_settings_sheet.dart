import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../constants/app_dimens.dart';
import '../constants/app_strings.dart';
import '../network/mock/mock_server_config.dart';
import '../providers.dart';
import '../theme/app_text_styles.dart';

/// Developer tools exist in debug/profile builds, or in a release build made
/// with `--dart-define=DEV_TOOLS=true` (for a demo APK). Never in a normal
/// production build.
const bool devToolsEnabled =
    !kReleaseMode || bool.fromEnvironment(AppConstants.devToolsDefine);

/// Opens the "Developer settings" sheet that drives the mock server, so every
/// loading, error, retry and offline path can be shown live in a demo.
Future<void> showDevSettings(BuildContext context) {
  if (!devToolsEnabled) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _DevSettingsSheet(),
  );
}

class _DevSettingsSheet extends ConsumerWidget {
  const _DevSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(mockServerConfigProvider);
    final notifier = ref.read(mockServerConfigProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          0,
          AppSpacing.xxl,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.devTitle, style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.devSubtitle,
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              AppStrings.devSimulateFailure,
              style: AppTextStyles.titleSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final f in SimulatedFailure.values)
                  ChoiceChip(
                    // Per-chip label style: the theme's chip label colour
                    // does not resolve for selected M3 chips (navy on navy).
                    label: Text(
                      f.label,
                      style: config.failure == f
                          ? AppTextStyles.chipSelected
                          : AppTextStyles.chip,
                    ),
                    selected: config.failure == f,
                    onSelected: (_) => notifier.update(config.copyWith(failure: f)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            DropdownButtonFormField<MockEndpointGroup>(
              initialValue: config.target,
              isExpanded: true,
              decoration: const InputDecoration(labelText: AppStrings.devAppliesTo),
              items: [
                for (final g in MockEndpointGroup.values)
                  DropdownMenuItem(value: g, child: Text(g.label)),
              ],
              onChanged: (g) {
                if (g != null) notifier.update(config.copyWith(target: g));
              },
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(AppStrings.devFailPagesAfterFirst),
              value: config.failTransactionPagesAfterFirst,
              onChanged: (v) => notifier.update(
                config.copyWith(failTransactionPagesAfterFirst: v),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.devLatency(config.latency.inMilliseconds),
              style: AppTextStyles.titleSmall,
            ),
            Slider(
              value: config.latency.inMilliseconds.toDouble(),
              min: 0,
              max: AppConstants.maxMockLatencyMs.toDouble(),
              divisions: AppConstants.mockLatencySliderSteps,
              label: AppStrings.devLatencyMs(config.latency.inMilliseconds),
              onChanged: (v) => notifier.update(
                config.copyWith(latency: Duration(milliseconds: v.round())),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () => notifier.update(const MockServerConfig()),
              child: const Text(AppStrings.devReset),
            ),
          ],
        ),
      ),
    );
  }
}
