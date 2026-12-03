import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_constants.dart';

/// Developer tools exist in debug/profile builds, or in a release build made
/// with `--dart-define=DEV_TOOLS=true` (for a demo APK). Never in a normal
/// production build.
const bool devToolsEnabled =
    !kReleaseMode || bool.fromEnvironment(AppConstants.devToolsDefine);

/// Opens the developer tools. Screens only know this signature: the sheet
/// itself drives the mock server (data layer), so it lives in `lib/app/` and
/// the app wires it in here.
typedef DevToolsLauncher = Future<void> Function(BuildContext context);

final devToolsLauncherProvider = Provider<DevToolsLauncher>(
  (ref) => (_) async {},
);
