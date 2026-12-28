import 'dart:async';

import 'package:financial_management/core/utils/currency_format.dart';

/// Most tests write amounts as they are stored and shown, one to one. The app
/// stores hundredths; that is covered by `test/money/`, which sets it back.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  moneyScale = 1;
  await testMain();
}
