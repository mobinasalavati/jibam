import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../data/import_file_service.dart';
import '../data/import_repository.dart';
import '../domain/entry_import.dart';
import '../domain/xlsx_reader.dart';
import '../../../core/widgets/help_button.dart';

final importFileServiceProvider = Provider<ImportFileService>(
  (ref) => const PlatformImportFileService(),
);

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  ParsedImport? _parsed;
  String? _message;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String failure) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (error) {
      debugPrint('import failed: $error');
      if (mounted) setState(() => _message = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick() => _run(() async {
    _parsed = null;
    final bytes = await ref.read(importFileServiceProvider).pick();
    if (bytes == null || !mounted) return;
    setState(() => _parsed = parseImport(readXlsx(bytes)));
  }, 'این فایل خوانده نشد. فایل الگوی اکسل را پر کنید و انتخاب کنید.');

  Future<void> _save() => _run(() async {
    final added = await ImportRepository(ref.read(databaseProvider))
        .import(_parsed!.rows);
    final skipped = _parsed!.rows.length - added;
    if (!mounted) return;
    setState(() {
      _parsed = null;
      _message =
          '$added ردیف ثبت شد.'
          '${skipped == 0 ? '' : ' $skipped ردیف از قبل ثبت شده بود.'}';
    });
  }, 'ثبت انجام نشد.');

  int _sum(bool Function(ImportRow) test) =>
      _parsed!.rows.where(test).fold(0, (sum, r) => sum + r.amount);

  @override
  Widget build(BuildContext context) {
    final parsed = _parsed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ورود از اکسل'),
        actions: const [HelpButton(HelpTopic.import)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'هزینه‌های قبلی را در فایل الگو بنویسید و همین‌جا انتخاب کنید. '
            'این‌ها در «مانده» حساب نمی‌شوند، ولی در فهرست و گزارش می‌آیند.',
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _run(
                    ref.read(importFileServiceProvider).exportTemplate,
                    'دریافت فایل الگو انجام نشد.',
                  ),
            icon: const Icon(Icons.download),
            label: const Text('دریافت فایل الگو'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _busy ? null : _pick,
            icon: const Icon(Icons.upload_file),
            label: const Text('انتخاب فایل پرشده'),
          ),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(_message!),
          ],
          if (parsed != null) ...[
            const SizedBox(height: 24),
            Text('ردیف‌های قابل ثبت: ${parsed.rows.length}'),
            Text(
              'جمع هزینه: ${formatToman(_sum((r) => r.type == TransactionType.expense && !isGoldRow(r)))}',
            ),
            Text(
              'جمع درآمد: ${formatToman(_sum((r) => r.type == TransactionType.income))}',
            ),
            if (parsed.rows.any(isGoldRow))
              Text('جمع سرمایه: ${formatToman(_sum(isGoldRow))}'),
            if (parsed.errors.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('این ردیف‌ها ثبت نمی‌شوند:'),
              for (final error in parsed.errors)
                Text('ردیف ${error.line}: ${error.message}'),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy || parsed.rows.isEmpty ? null : _save,
              child: const Text('ثبت'),
            ),
          ],
        ],
      ),
    );
  }
}
