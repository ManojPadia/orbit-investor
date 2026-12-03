import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Clean Architecture dependency rules, checked on every import in `lib/`.
///
///     presentation ──► domain ◄── data
///           └──── di.dart (composition root) ────┘
///
/// A failure here names the file and the import that breaks a rule.
void main() {
  final files = _dartFiles();

  test('finds the source tree', () {
    expect(files, isNotEmpty);
  });

  _rule(
    files,
    'domain is plain Dart: no Flutter, packages, data or presentation',
    applies: (f) =>
        f.isFeatureLayer('domain') || f.path.startsWith('core/domain/'),
    allowed: (f, i) =>
        i.isDart ||
        i.isCore('domain') ||
        i.path == 'core/constants/app_constants.dart' ||
        (i.feature == f.feature && i.layer == 'domain'),
  );

  _rule(
    files,
    'data depends only on domain and core infrastructure',
    applies: (f) => f.isFeatureLayer('data') || f.path.startsWith('core/data/'),
    allowed: (f, i) =>
        i.isDart ||
        (i.isPackage && !i.isFlutterUi) ||
        i.isCore('domain') ||
        i.isCore('data') ||
        i.isCore('constants') ||
        i.isCore('logging') ||
        (i.feature == f.feature && (i.layer == 'domain' || i.layer == 'data')),
  );

  _rule(
    files,
    'presentation never reaches into data',
    applies: (f) =>
        f.isFeatureLayer('presentation') ||
        f.path.startsWith('core/presentation/'),
    allowed: (f, i) =>
        !i.isCore('data') &&
        i.layer != 'data' &&
        i.path != 'package:dio/dio.dart' &&
        !i.path.startsWith('package:json_annotation/'),
  );

  _rule(
    files,
    'only composition roots (di.dart, lib/app, main.dart) import a data layer '
    'from outside it',
    applies: (f) => true,
    allowed: (f, i) =>
        i.layer != 'data' ||
        i.feature == f.feature && f.layer == 'data' ||
        f.isCompositionRoot,
  );

  _rule(
    files,
    'core never imports features',
    applies: (f) => f.path.startsWith('core/'),
    allowed: (f, i) => i.feature == null,
  );

  _rule(
    files,
    'json_annotation stays in the data layer (models and the error mapper)',
    applies: (f) =>
        !f.path.contains('/data/models/') &&
        f.path != 'core/data/error_mapper.dart',
    allowed: (f, i) => !i.path.startsWith('package:json_annotation/'),
  );

  _rule(
    files,
    'a use case depends only on its repository contract and entities',
    applies: (f) => f.path.contains('/domain/usecases/'),
    allowed: (f, i) =>
        i.isDart ||
        i.isCore('domain') ||
        i.path == 'core/constants/app_constants.dart' ||
        (i.feature == f.feature &&
            i.layer == 'domain' &&
            !i.path.contains('/usecases/')),
  );
}

void _rule(
  List<_Source> files,
  String description, {
  required bool Function(_Source file) applies,
  required bool Function(_Source file, _Import import) allowed,
}) {
  test(description, () {
    final violations = [
      for (final file in files.where(applies))
        for (final import in file.imports)
          if (!allowed(file, import)) '${file.path} → ${import.path}',
    ];
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}

const _lib = 'lib';
const _package = 'package:orbit_investor/';

/// Resolves relative imports exactly as Dart does, from the root of `lib/`.
final _root = Uri.parse('file:///');
final _directive = RegExp(
  r"^\s*(?:import|export)\s+'([^']+)'",
  multiLine: true,
);

List<_Source> _dartFiles() => [
  for (final entity in Directory(_lib).listSync(recursive: true))
    if (entity is File &&
        entity.path.endsWith('.dart') &&
        !entity.path.endsWith('.g.dart'))
      _Source(
        entity.uri.path.substring(
          entity.uri.path.indexOf('$_lib/') + _lib.length + 1,
        ),
        entity.readAsStringSync(),
      ),
];

class _Source {
  _Source(this.path, String content)
    : imports = [
        for (final m in _directive.allMatches(content))
          _Import.resolve(m.group(1)!, from: path),
      ];

  /// Relative to `lib/`, with forward slashes.
  final String path;
  final List<_Import> imports;

  String? get feature => _featureOf(path);
  String? get layer => _layerOf(path);

  bool isFeatureLayer(String name) => feature != null && layer == name;

  bool get isCompositionRoot =>
      path == 'main.dart' ||
      path.startsWith('app/') ||
      (feature != null && path == 'features/$feature/di.dart');
}

class _Import {
  _Import(this.path);

  /// Resolves [uri] against [from]; app files become paths relative to
  /// `lib/`, everything else stays a URI (`dart:…`, `package:…`).
  factory _Import.resolve(String uri, {required String from}) {
    if (uri.startsWith(_package)) {
      return _Import(uri.substring(_package.length));
    }
    if (uri.startsWith('dart:') || uri.startsWith('package:')) {
      return _Import(uri);
    }
    return _Import(_root.resolve(from).resolve(uri).path.substring(1));
  }

  final String path;

  bool get isDart => path.startsWith('dart:');
  bool get isPackage => path.startsWith('package:');

  /// Widgets and Riverpod belong to presentation and composition only.
  bool get isFlutterUi =>
      path.startsWith('package:flutter/') ||
      path.startsWith('package:flutter_riverpod/');

  bool isCore(String part) =>
      path.startsWith('core/$part/') || path == 'core/$part.dart';

  String? get feature => isPackage || isDart ? null : _featureOf(path);
  String? get layer => isPackage || isDart ? null : _layerOf(path);
}

String? _featureOf(String path) {
  final parts = path.split('/');
  return parts.length > 2 && parts.first == 'features' ? parts[1] : null;
}

String? _layerOf(String path) {
  final parts = path.split('/');
  return parts.length > 3 && parts.first == 'features' ? parts[2] : null;
}
