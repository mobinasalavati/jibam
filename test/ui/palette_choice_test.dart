import 'dart:io';

import 'package:financial_management/core/theme/app_palette.dart';
import 'package:financial_management/core/theme/app_theme.dart';
import 'package:financial_management/core/widgets/gradient_button.dart';
import 'package:financial_management/core/widgets/icon_box.dart';
import 'package:financial_management/core/widgets/summary_cards.dart';
import 'package:financial_management/core/widgets/wallet_art.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:financial_management/features/reports/presentation/report_charts.dart';
import 'package:financial_management/features/shell/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

class _FailingStore extends PaletteStore {
  const _FailingStore() : super(const FlutterSecureStorage());

  @override
  Future<void> write(AppPaletteId id) async => throw StateError('no storage');
}

/// The menu under a theme that follows the choice, as in the app.
Future<ProviderContainer> _openColors(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: AppDrawer())),
    ),
  );
  await tester.scrollUntilVisible(find.text('رنگ برنامه'), 200);
  await tester.pumpAndSettle();
  await tester.tap(find.text('رنگ برنامه'));
  await tester.pumpAndSettle();
  return container;
}

class _Swatch extends StatelessWidget {
  const _Swatch();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        ColoredBox(
          color: context.palette.primary,
          child: const SizedBox(width: 10, height: 10),
        ),
        const TextField(),
      ],
    ),
  );
}

/// WCAG contrast ratio of two opaque colors.
double _ratio(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  final high = x > y ? x : y;
  final low = x > y ? y : x;
  return (high + 0.05) / (low + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('the choice is remembered and an unknown value falls back', () async {
    const store = PaletteStore(FlutterSecureStorage());
    expect(await store.read(), AppPaletteId.blue);
    await store.write(AppPaletteId.purple);
    expect(await store.read(), AppPaletteId.purple);

    FlutterSecureStorage.setMockInitialValues({'app_palette': 'gold'});
    expect(await store.read(), AppPaletteId.blue);
  });

  test('the labels', () {
    expect(AppPaletteId.values.map((p) => p.label), [
      'آبی',
      'سبز',
      'صورتی',
      'بنفش',
      'آبی روشن',
    ]);
  });

  test("blue is exactly today's colors", () {
    const p = AppPalette.blue;
    expect(p.primary, const Color(0xFF2369CE));
    expect(p.soft, const Color(0xFFDCECFF));
    expect(p.background, const Color(0xFFF5F9FF));
    expect(p.text, const Color(0xFF193552));
    expect(p.textMuted, const Color(0xFF607A95));
    expect(p.outline, const Color(0xFFDEEBF8));
    expect(p.schemeOutline, const Color(0xFFB8D0EA));
    expect(p.shadow, const Color(0x144278B2));
    expect(p.hero1, const Color(0xFF579CF2));
    expect(p.fab2, const Color(0xFF2364C6));
    expect(p.chart.first, const Color(0xFF286BD0));
    expect(p.chart.length, 8);
  });

  test('every palette reaches the theme', () {
    for (final id in AppPaletteId.values) {
      final p = AppPalette.of(id);
      final theme = buildAppTheme('Vazirmatn', p);
      expect(theme.extension<AppPalette>()!.id, id);
      expect(theme.colorScheme.primary, p.primary);
      expect(theme.scaffoldBackgroundColor, p.background);
    }
  });

  test('every new palette is readable', () {
    for (final id in AppPaletteId.values) {
      // Blue is the look the app already had and is left as it is.
      if (id == AppPaletteId.blue) continue;
      final p = AppPalette.of(id);
      void readable(Color text, Color on, double least, String what) => expect(
        _ratio(text, on),
        greaterThanOrEqualTo(least),
        reason: '${id.name}: $what',
      );
      readable(Colors.white, p.primary, 4.5, 'white on primary');
      readable(p.primary, p.soft, 4.2, 'primary on soft');
      readable(p.textMuted, Colors.white, 4.2, 'muted on white');
      readable(p.expense, p.expenseSoft, 4.2, 'expense on its soft');
      for (final stop in [p.hero1, p.hero2, p.hero3]) {
        readable(p.heroText, stop, 4, 'hero text');
        readable(p.heroSoft, stop, 4, 'hero small text');
      }
      for (final stop in [p.fab1, p.fab2]) {
        readable(p.fabText, stop, 4, 'button text');
      }
    }
  });

  test("pink's main color is not its expense color", () {
    const p = AppPalette.pink;
    final apart =
        (HSLColor.fromColor(p.primary).hue - HSLColor.fromColor(p.expense).hue)
            .abs();
    expect(apart > 180 ? 360 - apart : apart, greaterThanOrEqualTo(30));
  });

  testWidgets('without a palette the colors are blue', (tester) async {
    late AppPalette seen;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            seen = context.palette;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen.id, AppPaletteId.blue);
  });

  testWidgets('the menu lets the user pick a color', (tester) async {
    final container = await _openColors(tester);
    await tester.tap(find.text('بنفش'));
    await tester.pumpAndSettle();

    expect(container.read(paletteProvider), AppPaletteId.purple);
    expect(
      await const PaletteStore(FlutterSecureStorage()).read(),
      AppPaletteId.purple,
    );
  });

  test('a failing write still applies the color', () async {
    final container = ProviderContainer(
      overrides: [
        paletteStoreProvider.overrideWithValue(const _FailingStore()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(paletteProvider.notifier).choose(AppPaletteId.green);
    expect(container.read(paletteProvider), AppPaletteId.green);
  });

  testWidgets('open screens recolor and keep what was typed', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: buildAppTheme(
              'Vazirmatn',
              AppPalette.of(ref.watch(paletteProvider)),
            ),
            home: const _Swatch(),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'نان');

    await container.read(paletteProvider.notifier).choose(AppPaletteId.pink);
    await tester.pumpAndSettle();

    final box = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(Column),
        matching: find.byType(ColoredBox),
      ).first,
    );
    expect(box.color, AppPalette.pink.primary);
    expect(find.text('نان'), findsOneWidget);
  });

  testWidgets('the color list fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openColors(tester);

    await tester.ensureVisible(find.text('آبی روشن'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared widgets follow the palette', (tester) async {
    Future<CustomPainter> show(AppPalette p) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme('Vazirmatn', p),
          home: Scaffold(
            body: Column(
              children: [
                const IconBox(Icons.add),
                GradientButton(label: 'x', onPressed: () {}),
                const WalletArt(),
                const SummaryCards(
                  incomeLabel: 'a',
                  expenseLabel: 'b',
                  income: 1,
                  expense: 1,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester
          .widget<CustomPaint>(
            find.descendant(
              of: find.byType(WalletArt),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter!;
    }

    BoxDecoration first(Finder of, Type type) => tester
        .widgetList(find.descendant(of: of, matching: find.byType(type)))
        .map(
          (w) => w is Container ? w.decoration : (w as DecoratedBox).decoration,
        )
        .whereType<BoxDecoration>()
        .first;

    final blue = await show(AppPalette.blue);
    final green = await show(AppPalette.green);

    expect(
      first(find.byType(IconBox).first, Container).color,
      AppPalette.green.soft,
    );
    expect(
      first(find.byType(GradientButton), DecoratedBox).gradient,
      AppPalette.green.buttonGradient,
    );
    expect(green.shouldRepaint(blue), isTrue);
  });

  testWidgets('home and report follow the palette', (tester) async {
    await pumpScreen(tester, const HomeScreen(), palette: AppPalette.purple);

    final gradients = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.gradient);
    expect(gradients, contains(AppPalette.purple.heroGradient));
    expect(chartColor(0, AppPalette.purple), const Color(0xFF6D466B));
    expect(chartColor(8, AppPalette.purple), const Color(0xFF6D466B));
  });

  test('no screen keeps a fixed color', () {
    final allowed = [
      'core/theme/app_palette.dart',
      'features/telegram/domain/report_pdf.dart',
    ];
    final fixed = [
      for (final file
          in Directory('lib').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart'))
          if (file.path.replaceAll(r'\', '/') case final path
              when file.readAsStringSync().contains('AppColors') ||
                  file.readAsStringSync().contains('Color(0x') &&
                      !allowed.any(path.endsWith))
            path,
    ];
    expect(fixed, isEmpty);
  });

  test('the status bar color is the background', () {
    expect(AppPalette.green.cssBackground, '#FAFBF8');
  });
}
