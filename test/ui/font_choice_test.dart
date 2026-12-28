import 'package:financial_management/core/theme/app_font.dart';
import 'package:financial_management/core/theme/app_theme.dart';
import 'package:financial_management/features/shell/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

double _width(String family, FontWeight weight) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'مدیریت مالی خانواده ۱۲۳۴۵',
      style: TextStyle(fontFamily: family, fontSize: 40, fontWeight: weight),
    ),
    textDirection: TextDirection.rtl,
  )..layout();
  return painter.width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('the theme uses the chosen family everywhere it names one', () {
    final theme = buildAppTheme(AppFont.estedad.family);
    expect(theme.textTheme.bodyMedium!.fontFamily, 'Estedad');
    expect(theme.appBarTheme.titleTextStyle!.fontFamily, 'Estedad');
    expect(theme.tabBarTheme.unselectedLabelStyle!.fontFamily, 'Estedad');
  });

  // Vazirmatn and Sahel have no «←», which says who pays whom.
  test('every font falls back to one that has the arrow', () {
    for (final font in AppFont.values) {
      final theme = buildAppTheme(font.family);
      expect(theme.textTheme.bodyMedium!.fontFamilyFallback, ['Estedad']);
    }
  });

  test('the choice is remembered and an unknown value falls back', () async {
    const store = FontStore(FlutterSecureStorage());
    expect(await store.read(), AppFont.vazirmatn);
    await store.write(AppFont.estedad);
    expect(await store.read(), AppFont.estedad);

    FlutterSecureStorage.setMockInitialValues({'app_font': 'comic'});
    expect(await store.read(), AppFont.vazirmatn);
  });

  test('bold Estedad is drawn differently from regular', () async {
    final loader = FontLoader('Estedad')
      ..addFont(rootBundle.load('assets/fonts/Estedad-Variable.ttf'));
    await loader.load();
    expect(
      _width('Estedad', FontWeight.w700),
      isNot(_width('Estedad', FontWeight.w400)),
    );
  });

  test('Sahel is offered with its own regular and bold files', () async {
    expect(AppFont.values.map((f) => f.label), ['وزیرمتن', 'استعداد', 'ساحل']);
    final loader = FontLoader('Sahel')
      ..addFont(rootBundle.load('assets/fonts/Sahel.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Sahel-Bold.ttf'));
    await loader.load();
    expect(
      _width('Sahel', FontWeight.w700),
      isNot(_width('Sahel', FontWeight.w400)),
    );
  });

  testWidgets('the menu lets the user pick a font', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: AppDrawer())),
      ),
    );

    // The last entry of the menu, below the fold of a short screen.
    await tester.scrollUntilVisible(find.text('فونت برنامه'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('فونت برنامه'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('استعداد'));
    await tester.pumpAndSettle();

    expect(container.read(fontProvider), AppFont.estedad);
    expect(
      await const FontStore(FlutterSecureStorage()).read(),
      AppFont.estedad,
    );
  });
}
