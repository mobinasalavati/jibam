// Source of drift_worker.dart.js. Rebuild after upgrading drift:
// dart compile js -O4 -o web/drift_worker.dart.js web/drift_worker.dart
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
