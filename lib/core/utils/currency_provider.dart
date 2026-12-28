import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'currency_format.dart';

/// Remembers the chosen unit on this device. It is a preference, not data, so
/// a failure falls back to the default instead of surfacing.
class CurrencyStore {
  const CurrencyStore();

  static const _key = 'currency_unit';

  Future<CurrencyUnit> read() async {
    try {
      final name = await SharedPreferencesAsync().getString(_key);
      return CurrencyUnit.values.asNameMap()[name] ?? CurrencyUnit.toman;
    } catch (_) {
      return CurrencyUnit.toman;
    }
  }

  Future<void> write(CurrencyUnit unit) =>
      SharedPreferencesAsync().setString(_key, unit.name);
}

/// `main` loads the stored unit into [currencyUnit] before the first frame.
class CurrencyNotifier extends Notifier<CurrencyUnit> {
  @override
  CurrencyUnit build() => currencyUnit;

  Future<void> choose(CurrencyUnit unit) async {
    currencyUnit = unit;
    state = unit;
    try {
      await const CurrencyStore().write(unit);
    } catch (_) {
      // The choice still applies until the app is closed.
    }
  }
}

final currencyProvider = NotifierProvider<CurrencyNotifier, CurrencyUnit>(
  CurrencyNotifier.new,
);
