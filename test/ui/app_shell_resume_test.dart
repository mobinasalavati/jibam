import 'package:financial_management/core/widgets/state_views.dart';
import 'package:financial_management/features/shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('coming back to the app does not reload the home screen', (
    tester,
  ) async {
    await pumpScreen(tester, const AppShell(), size: const Size(360, 500));
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    ScrollPosition position() =>
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    final offset = position().pixels;
    expect(offset, greaterThan(0));

    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    // The very next frame: a spinner here throws the list away.
    await tester.pump();
    expect(find.byType(LoadingView), findsNothing);
    await tester.pumpAndSettle();

    expect(position().pixels, offset);
  });
}
