import 'package:financial_management/core/database/storage_status.dart';
import 'package:financial_management/features/install/presentation/install_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpGate(
  WidgetTester tester, {
  bool blocked = false,
  StorageStatus status = StorageStatus.persistent,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: InstallGate(
        blocked: blocked,
        status: status,
        child: const Scaffold(body: Text('app')),
      ),
    ),
  );
}

void main() {
  testWidgets('an iOS browser tab only shows how to install', (tester) async {
    await pumpGate(tester, blocked: true);

    expect(find.textContaining('Add to Home Screen'), findsOneWidget);
    expect(find.text('app'), findsNothing);
  });

  testWidgets('memory-only storage blocks the app', (tester) async {
    await pumpGate(tester, status: StorageStatus.memoryOnly);

    expect(find.textContaining('ذخیره نمی‌شود'), findsOneWidget);
    expect(find.text('app'), findsNothing);
  });

  testWidgets('storage that may be cleared shows a warning above the app', (
    tester,
  ) async {
    await pumpGate(tester, status: StorageStatus.notGuaranteed);

    expect(find.text('app'), findsOneWidget);
    expect(find.textContaining('پشتیبان'), findsOneWidget);
  });

  testWidgets('safe storage shows the app alone', (tester) async {
    await pumpGate(tester);

    expect(find.text('app'), findsOneWidget);
    expect(find.textContaining('پشتیبان'), findsNothing);
  });
}
