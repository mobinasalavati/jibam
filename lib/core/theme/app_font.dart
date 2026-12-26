import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The fonts the user can pick from. [family] matches `pubspec.yaml`.
enum AppFont {
  vazirmatn('Vazirmatn', 'وزیرمتن'),
  estedad('Estedad', 'استعداد'),
  sahel('Sahel', 'ساحل');

  const AppFont(this.family, this.label);

  final String family;
  final String label;
}

/// Remembers the chosen font on this device. It is a preference, not data,
/// so a failure falls back to the default instead of surfacing.
class FontStore {
  const FontStore(this._storage);
  final FlutterSecureStorage _storage;

  static const _key = 'app_font';

  Future<AppFont> read() async {
    try {
      final name = await _storage.read(key: _key);
      return AppFont.values.asNameMap()[name] ?? AppFont.vazirmatn;
    } catch (_) {
      return AppFont.vazirmatn;
    }
  }

  Future<void> write(AppFont font) =>
      _storage.write(key: _key, value: font.name);
}

final fontStoreProvider = Provider<FontStore>(
  (ref) => const FontStore(FlutterSecureStorage()),
);

/// Overridden in `main` with the stored choice, so the first frame is right.
final initialFontProvider = Provider<AppFont>((ref) => AppFont.vazirmatn);

class FontNotifier extends Notifier<AppFont> {
  @override
  AppFont build() => ref.watch(initialFontProvider);

  Future<void> choose(AppFont font) async {
    state = font;
    try {
      await ref.read(fontStoreProvider).write(font);
    } catch (_) {
      // The choice still applies until the app is closed.
    }
  }
}

final fontProvider = NotifierProvider<FontNotifier, AppFont>(FontNotifier.new);
