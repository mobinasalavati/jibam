import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/app.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/database/storage_status.dart';
import 'package:financial_management/core/refresh/refresh_coordinator.dart';
import 'package:financial_management/features/security/presentation/providers/security_provider.dart';
import 'package:financial_management/features/telegram/presentation/providers/telegram_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (status, runs) in [
    (StorageStatus.memoryOnly, 0),
    (StorageStatus.persistent, 1),
  ]) {
    testWidgets('refresh runs $runs time(s) with ${status.name} storage', (
      tester,
    ) async {
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);
      var count = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProviderOverride(db),
            storageStatusProvider.overrideWithValue(status),
            securityEnabledProvider.overrideWith((ref) async => false),
            refreshCoordinatorProvider.overrideWithValue(
              RefreshCoordinator(generate: () async => count++),
            ),
          ],
          child: const FinanceApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(count, runs);
    });
  }
}
