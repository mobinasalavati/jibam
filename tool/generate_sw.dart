// Run after `flutter build web --no-web-resources-cdn`:
//   dart run tool/generate_sw.dart
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'service_worker.dart';

/// Debug symbols and unused renderers are never requested: `flutter_bootstrap.js`
/// picks the full CanvasKit, and the others belong to other builds.
bool _isNeeded(String path) =>
    path != 'sw.js' &&
    path != 'flutter_service_worker.js' &&
    path != 'drift_worker.dart' &&
    path != '.last_build_id' &&
    !path.endsWith('.symbols') &&
    !path.endsWith('.map') &&
    !path.startsWith('canvaskit/chromium/') &&
    !path.startsWith('canvaskit/webparagraph/') &&
    !path.startsWith('canvaskit/skwasm') &&
    !path.startsWith('canvaskit/wimp');

void main() {
  final root = Directory('build/web');
  if (!root.existsSync()) {
    stderr.writeln('build/web not found: build the web app first.');
    exit(1);
  }
  if (!File('build/web/sqlite3.wasm').existsSync()) {
    stderr.writeln('build/web/sqlite3.wasm is missing: the app cannot start.');
    exit(1);
  }

  final files = <String>[
    for (final entity in root.listSync(recursive: true))
      if (entity is File)
        entity.path.substring(root.path.length + 1).replaceAll('\\', '/'),
  ].where(_isNeeded).toList()..sort();

  final contents = [
    for (final file in files) ...[
      ...file.codeUnits,
      ...sha256.convert(File('build/web/$file').readAsBytesSync()).bytes,
    ],
  ];
  final version = sha256.convert(contents).toString().substring(0, 16);

  File('build/web/sw.js').writeAsStringSync(
    buildServiceWorker(files, version),
  );
  stdout.writeln('sw.js: ${files.length} files, version $version');
}
