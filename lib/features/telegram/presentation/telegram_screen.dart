import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../../core/widgets/state_views.dart';
import '../../reports/domain/report_period.dart';
import '../data/telegram_client.dart';
import '../data/telegram_settings_store.dart';
import 'providers/telegram_provider.dart';
import '../../../core/widgets/help_button.dart';

class TelegramScreen extends ConsumerStatefulWidget {
  const TelegramScreen({super.key});

  @override
  ConsumerState<TelegramScreen> createState() => _TelegramScreenState();
}

class _TelegramScreenState extends ConsumerState<TelegramScreen> {
  final _tokenController = TextEditingController();
  List<TelegramChat> _choices = const [];

  /// The token [_choices] were found with; the field may be edited afterwards.
  String _foundToken = '';
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    String? message;
    try {
      message = await action();
    } on TelegramException catch (error) {
      message = telegramErrorText(error.kind);
    } catch (_) {
      message = 'انجام نشد؛ دوباره امتحان کنید';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  Future<void> _find() => _run(() async {
    final token = normalizeToken(_tokenController.text);
    if (token.isEmpty) return 'توکن ربات را وارد کنید';
    final chats = await ref.read(telegramClientProvider).findChats(token);
    if (chats.isEmpty) {
      return 'پیامی پیدا نشد. در گفتگوی ربات دوباره Start بزنید و دوباره '
          'امتحان کنید';
    }
    // Even a single chat is shown first: it may be a stranger who wrote to the
    // bot, and the backup goes to whoever is chosen.
    setState(() {
      _choices = chats;
      _foundToken = token;
    });
    return null;
  });

  Future<void> _connect(TelegramChat chat) async {
    await ref
        .read(telegramStoreProvider)
        .connect(_foundToken, chat, DateTime.now());
    if (!mounted) return;
    _tokenController.clear();
    setState(() => _choices = const []);
    ref.read(telegramErrorProvider.notifier).state = null;
    ref.invalidate(telegramSettingsProvider);
  }

  Future<void> _sendNow() => _run(() async {
    await ref.read(monthlySendServiceProvider).sendNow(DateTime.now());
    ref.read(telegramErrorProvider.notifier).state = null;
    ref.invalidate(telegramSettingsProvider);
    return 'ارسال شد';
  });

  Future<void> _disconnect() => _run(() async {
    await ref.read(telegramStoreProvider).disconnect();
    ref.read(telegramErrorProvider.notifier).state = null;
    ref.invalidate(telegramSettingsProvider);
    return null;
  });

  List<Widget> _connected(TelegramSettings settings) => [
    Text('متصل به گفتگوی ${settings.chatName}', textAlign: TextAlign.center),
    const SizedBox(height: 8),
    Text(
      settings.lastSuccessAt == null
          ? 'هنوز چیزی ارسال نشده است'
          : 'آخرین ارسال: ${formatDate(settings.lastSuccessAt!)}',
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 8),
    const Text('گزارش خودکار'),
    const SizedBox(height: 6),
    SegmentedButton<PeriodKind>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: PeriodKind.week, label: Text('هفتگی')),
        ButtonSegment(value: PeriodKind.month, label: Text('ماهانه')),
        ButtonSegment(value: PeriodKind.season, label: Text('فصلی')),
        ButtonSegment(value: PeriodKind.year, label: Text('سالانه')),
      ],
      selected: {settings.frequency},
      onSelectionChanged: (value) => _run(() async {
        await ref
            .read(telegramStoreProvider)
            .setFrequency(value.single, DateTime.now());
        ref.invalidate(telegramSettingsProvider);
        return null;
      }),
    ),
    const SizedBox(height: 8),
    Text(
      'گزارش PDF هر دوره، اولین باری که بعد از پایانش برنامه را باز کنید '
      'فرستاده می‌شود. فایل کامل پشتیبان (رمزگذاری‌نشده) ماهی یک بار.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12, color: context.palette.textMuted),
    ),
    const SizedBox(height: 16),
    GradientButton(label: 'ارسال الان', onPressed: _sendNow),
    const SizedBox(height: 8),
    OutlinedButton(onPressed: _disconnect, child: const Text('قطع اتصال')),
  ];

  List<Widget> _setup() => [
    const Text(
      '1. در تلگرام به @BotFather پیام /newbot بدهید و یک ربات بسازید.\n'
      '2. گفتگوی ربات تازه را باز کنید و Start بزنید.\n'
      '3. توکنی را که BotFather داده اینجا بچسبانید.',
    ),
    const SizedBox(height: 16),
    TextField(
      inputFormatters: latinDigits,
      controller: _tokenController,
      obscureText: true,
      autocorrect: false,
      textDirection: TextDirection.ltr,
      decoration: const InputDecoration(labelText: 'توکن ربات'),
    ),
    const SizedBox(height: 16),
    GradientButton(label: 'پیدا کردن گفتگو', onPressed: _find),
    if (_choices.isNotEmpty) ...[
      const SizedBox(height: 12),
      const Text(
        'گزارش و پشتیبان به این گفتگو فرستاده می‌شود؛ برای تأیید روی نام '
        'خودتان بزنید.',
        textAlign: TextAlign.center,
      ),
    ],
    for (final chat in _choices)
      ListTile(
        leading: const Icon(Icons.person_outline),
        title: Text(chat.name),
        onTap: () => _run(() async {
          await _connect(chat);
          return null;
        }),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(telegramSettingsProvider);

    return AppScaffold(
      appBar: AppBar(
        title: const Text('ارسال به تلگرام'),
        actions: const [HelpButton(HelpTopic.telegram)],
      ),
      body: settings.when(
        data: (connected) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: AppCard(
            radius: 22,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: IconBox(Icons.send_outlined, size: 64)),
                const SizedBox(height: 16),
                ...connected == null ? _setup() : _connected(connected),
                if (_busy) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                if (_message != null) ...[
                  const SizedBox(height: 12),
                  Text(_message!, textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
        ),
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error),
      ),
    );
  }
}
