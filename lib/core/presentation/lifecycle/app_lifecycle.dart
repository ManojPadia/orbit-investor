import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's lifecycle state (foreground, inactive, background...).
///
/// A plain notifier fed by [AppLifecycleObserver], so it needs no Flutter
/// binding of its own and unit tests can drive it with [set].
class AppLifecycleController extends Notifier<AppLifecycleState> {
  @override
  AppLifecycleState build() => AppLifecycleState.resumed;

  void set(AppLifecycleState lifecycle) => state = lifecycle;
}

final appLifecycleProvider =
    NotifierProvider<AppLifecycleController, AppLifecycleState>(
  AppLifecycleController.new,
);

/// Forwards the platform's lifecycle changes into [appLifecycleProvider].
///
/// Stateful only to own (and dispose) the [AppLifecycleListener].
class AppLifecycleObserver extends ConsumerStatefulWidget {
  const AppLifecycleObserver({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLifecycleObserver> createState() =>
      _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends ConsumerState<AppLifecycleObserver> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onStateChange: (lifecycle) =>
          ref.read(appLifecycleProvider.notifier).set(lifecycle),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
