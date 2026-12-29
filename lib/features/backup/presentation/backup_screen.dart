import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import '../../recurring/domain/recurring_generation_service.dart';
import '../../recurring/presentation/providers/recurring_provider.dart';
import '../../telegram/data/telegram_client.dart';
import '../../telegram/presentation/providers/telegram_provider.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../data/backup_file_service.dart';
import '../domain/backup_codec.dart';
import 'providers/backup_provider.dart';
import '../../../core/widgets/help_button.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String failure) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on BackupFormatException {
      _say('این فایل پشتیبان معتبر نیست');
    } catch (_) {
      _say(failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _export() => _run(() async {
    final now = DateTime.now();
    final data = await ref.read(backupRepositoryProvider).read();
    String two(int value) => value.toString().padLeft(2, '0');
    final result = await ref
        .read(backupFileServiceProvider)
        .export(
          encodeBackup(data, createdAt: now),
          'Jibam-backup-${now.year}-${two(now.month)}-${two(now.day)}.json',
        );
    // After the share sheet, which a browser opens only right on the tap.
    // A copy that reached Telegram is a backup, whatever the sheet did.
    if (!await _sendToTelegram(now)) {
      if (result == ExportResult.dismissed) return;
      if (result == ExportResult.unconfirmed && !await _confirmSaved()) return;
    }
    await rememberBackup(now);
    if (mounted) ref.invalidate(lastBackupAtProvider);
  }, 'ذخیره‌ی پشتیبان انجام نشد');

  /// True when the file arrived there; says how it went when connected.
  Future<bool> _sendToTelegram(DateTime now) async {
    try {
      final sent = await ref.read(monthlySendServiceProvider).sendBackup(now);
      if (sent) _say('پشتیبان به تلگرام هم فرستاده شد');
      return sent;
    } on TelegramException catch (error) {
      _say(telegramErrorText(error.kind));
    } catch (_) {
      // Without the settings there is no telling that it was wanted.
    }
    return false;
  }

  Future<bool> _confirmSaved() async {
    if (!mounted) return false;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('فایل پشتیبان ذخیره شد؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('خیر'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('بله'),
          ),
        ],
      ),
    );
    return saved == true;
  }

  Future<void> _restore() => _run(() async {
    final source = await ref.read(backupFileServiceProvider).pick();
    if (source == null || !mounted) return;
    final data = decodeBackup(source);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const IconBox.expense(Icons.restore, size: 48),
        title: const Text('بازیابی پشتیبان'),
        content: Text(
          'همه‌ی داده‌های فعلی پاک می‌شود و داده‌های این فایل جای آن‌ها را '
          'می‌گیرد.'
          '${data.version == 1 ? '\nاین فایل قدیمی است؛ سقف‌ها و هدف‌های فعلی پاک می‌شوند.' : ''}'
          '${data.version < 3 ? '\nسرمایه‌ها و فروش‌های فعلی پاک می‌شوند.' : ''}'
          '${data.version < 4 ? '\nوام و قسط‌های فعلی پاک می‌شوند.' : ''}'
          '${data.version < 5 ? '\nطلب و بدهی‌های فعلی پاک می‌شوند.' : ''}'
          '${data.version < 6 ? '\nدورهمی‌های فعلی پاک می‌شوند.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('انصراف'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: context.palette.expense),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('بازیابی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(backupRepositoryProvider).replaceAll(data);
    // A filter may point at an account or category that no longer exists.
    ref.read(transactionFilterProvider.notifier).state =
        const TransactionFilter();
    await RecurringGenerationService(
      ref.read(databaseProvider),
      ref.read(recurringRepositoryProvider),
      ref.read(transactionRepositoryProvider),
    ).generateDueTransactions();
    _say('داده‌ها بازیابی شد');
  }, 'بازیابی انجام نشد');

  String _status(DateTime? last) {
    if (last == null) return 'هنوز پشتیبان نگرفته‌اید';
    final days = DateTime.now().difference(last).inDays;
    if (days == 0) return 'آخرین پشتیبان: امروز';
    if (days <= 30) return 'آخرین پشتیبان: $days روز پیش';
    return '$days روز از آخرین پشتیبان گذشته است؛ دوباره پشتیبان بگیرید';
  }

  @override
  Widget build(BuildContext context) {
    final last = ref.watch(lastBackupAtProvider);

    return AppScaffold(
      appBar: AppBar(
        title: const Text('پشتیبان‌گیری'),
        actions: const [HelpButton(HelpTopic.backup)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: AppCard(
          radius: 22,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: IconBox(Icons.save_alt, size: 64)),
              const SizedBox(height: 16),
              Text(
                last.hasValue ? _status(last.value) : ' ',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'فایل پشتیبان همه‌ی داده‌ها را دارد و رمزگذاری نشده است. '
                'اگر تلگرام وصل باشد، همان‌جا هم فرستاده می‌شود.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: context.palette.textMuted),
              ),
              const SizedBox(height: 16),
              GradientButton(label: 'گرفتن پشتیبان', onPressed: _export),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _restore,
                child: const Text('بازیابی از فایل'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
