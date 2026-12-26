import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'hide_home_amounts';

/// Whether the home screen masks its amounts; remembered between launches.
class HideAmounts extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    try {
      final stored = await SharedPreferencesAsync().getBool(_key);
      if (stored != null && ref.mounted) state = stored;
    } catch (_) {
      // Without storage the amounts are simply shown.
    }
  }

  Future<void> toggle() async {
    state = !state;
    try {
      await SharedPreferencesAsync().setBool(_key, state);
    } catch (_) {}
  }
}

final hideAmountsProvider = NotifierProvider<HideAmounts, bool>(
  HideAmounts.new,
);
