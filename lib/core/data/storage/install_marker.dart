import 'package:hive_ce/hive.dart';

/// Remembers that this installation has run before.
///
/// It lives in the app's own files, which the OS deletes on uninstall - unlike
/// the iOS Keychain, which survives it. So "no marker" means a fresh install
/// whose keychain may still hold the previous installation's session.
abstract interface class InstallMarker {
  Future<bool> isFreshInstall();
  Future<void> markInstalled();
}

/// [InstallMarker] in a tiny unencrypted Hive box. It stores one boolean,
/// nothing sensitive.
class HiveInstallMarker implements InstallMarker {
  static const _boxName = 'install_marker';
  static const _key = 'installed';

  Future<Box<bool>> _box() => Hive.openBox<bool>(_boxName);

  @override
  Future<bool> isFreshInstall() async =>
      !((await _box()).get(_key) ?? false);

  @override
  Future<void> markInstalled() async => (await _box()).put(_key, true);
}

/// In-memory implementation for tests.
class InMemoryInstallMarker implements InstallMarker {
  InMemoryInstallMarker({this.installed = false});

  bool installed;

  @override
  Future<bool> isFreshInstall() async => !installed;

  @override
  Future<void> markInstalled() async => installed = true;
}
