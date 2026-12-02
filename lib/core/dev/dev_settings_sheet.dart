import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/mock/mock_server_config.dart';
import '../providers.dart';

/// Developer tools exist in debug/profile builds, or in a release build made
/// with `--dart-define=DEV_TOOLS=true` (for a demo APK). Never in a normal
/// production build.
const bool devToolsEnabled =
    !kReleaseMode || bool.fromEnvironment('DEV_TOOLS');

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
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Developer settings', style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Controls the mock server. Debug builds only.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 16),
            Text('Simulate failure', style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in SimulatedFailure.values)
                  ChoiceChip(
                    label: Text(f.label),
                    selected: config.failure == f,
                    onSelected: (_) => notifier.update(config.copyWith(failure: f)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<MockEndpointGroup>(
              initialValue: config.target,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Applies to'),
              items: [
                for (final g in MockEndpointGroup.values)
                  DropdownMenuItem(value: g, child: Text(g.label)),
              ],
              onChanged: (g) {
                if (g != null) notifier.update(config.copyWith(target: g));
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fail transaction pages after page 1'),
              value: config.failTransactionPagesAfterFirst,
              onChanged: (v) => notifier.update(
                config.copyWith(failTransactionPagesAfterFirst: v),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Latency: ${config.latency.inMilliseconds} ms',
              style: text.titleSmall,
            ),
            Slider(
              value: config.latency.inMilliseconds.toDouble(),
              min: 0,
              max: 4000,
              divisions: 16,
              label: '${config.latency.inMilliseconds} ms',
              onChanged: (v) => notifier.update(
                config.copyWith(latency: Duration(milliseconds: v.round())),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => notifier.update(const MockServerConfig()),
              child: const Text('Reset to defaults'),
            ),
          ],
        ),
      ),
    );
  }
}
