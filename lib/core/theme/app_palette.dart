import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The colors the user can pick from.
enum AppPaletteId {
  blue('آبی'),
  green('سبز'),
  pink('صورتی'),
  purple('بنفش'),
  ice('آبی روشن');

  const AppPaletteId(this.label);

  final String label;
}

/// Every color of the app. The values are the table of
/// `docs/superpowers/specs/2026-12-29-color-themes-design.md`.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.id,
    required this.swatch,
    required this.background,
    required this.glow1,
    required this.glow2,
    required this.sparkle,
    required this.primary,
    required this.soft,
    required this.text,
    required this.textMuted,
    required this.outline,
    required this.schemeOutline,
    required this.divider,
    required this.shadow,
    required this.headerEnd,
    required this.headerBorder,
    required this.headerShadow,
    required this.markerTop,
    required this.markerBottom,
    required this.hero1,
    required this.hero2,
    required this.hero3,
    required this.heroText,
    required this.heroSoft,
    required this.heroDivider,
    required this.heroBorder,
    required this.ringStroke,
    required this.heroShadow,
    required this.fab1,
    required this.fab2,
    required this.fabText,
    required this.fabShadow,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
    required this.walletHalo,
    required this.walletFlap,
    required this.walletFlapEdge,
    required this.walletBody1,
    required this.walletBody2,
    required this.walletBodyEdge,
    required this.walletClasp,
    required this.walletClaspEdge,
    required this.walletDot,
    required this.walletStar,
    required this.incomeCardTint,
    required this.expenseCardTint,
    required this.cardStar,
    required this.bar,
    required this.barSelected,
    required this.chart,
  });

  final AppPaletteId id;

  /// The circle beside the name in the list of colors.
  final Color swatch;

  final Color background;
  final Color glow1;
  final Color glow2;
  final Color sparkle;
  final Color primary;
  final Color soft;
  final Color text;
  final Color textMuted;
  final Color outline;
  final Color schemeOutline;
  final Color divider;
  final Color shadow;
  final Color headerEnd;
  final Color headerBorder;
  final Color headerShadow;
  final Color markerTop;
  final Color markerBottom;
  final Color hero1;
  final Color hero2;
  final Color hero3;
  final Color heroText;
  final Color heroSoft;
  final Color heroDivider;
  final Color heroBorder;
  final Color ringStroke;
  final Color heroShadow;
  final Color fab1;
  final Color fab2;
  final Color fabText;
  final Color fabShadow;
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;
  final Color walletHalo;
  final Color walletFlap;
  final Color walletFlapEdge;
  final Color walletBody1;
  final Color walletBody2;
  final Color walletBodyEdge;
  final Color walletClasp;
  final Color walletClaspEdge;
  final Color walletDot;
  final Color walletStar;
  final Color incomeCardTint;
  final Color expenseCardTint;
  final Color cardStar;
  final Color bar;
  final Color barSelected;

  /// Slices of the report donut, largest first.
  final List<Color> chart;

  LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [hero1, hero2, hero3],
    stops: const [0, 0.43, 1],
  );

  LinearGradient get buttonGradient => LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [fab1, fab2],
  );

  static const blue = AppPalette(
    id: AppPaletteId.blue,
    swatch: Color(0xFF2369CE),
    background: Color(0xFFF5F9FF),
    glow1: Color(0xFFDCEAFF),
    glow2: Color(0x99E2E9FF),
    sparkle: Color(0x6670AAF2),
    primary: Color(0xFF2369CE),
    soft: Color(0xFFDCECFF),
    text: Color(0xFF193552),
    textMuted: Color(0xFF607A95),
    outline: Color(0xFFDEEBF8),
    schemeOutline: Color(0xFFB8D0EA),
    divider: Color(0xFFEDF3FB),
    shadow: Color(0x144278B2),
    headerEnd: Color(0xFFD3E7FF),
    headerBorder: Color(0xFFC6DDFA),
    headerShadow: Color(0x1B5386C4),
    markerTop: Color(0xFF73B3FF),
    markerBottom: Color(0xFF2669CF),
    hero1: Color(0xFF579CF2),
    hero2: Color(0xFF327BE1),
    hero3: Color(0xFF205AB9),
    heroText: Color(0xFFFFFFFF),
    heroSoft: Color(0xFFE0EDFF),
    heroDivider: Color(0x40FFFFFF),
    heroBorder: Color(0x68FFFFFF),
    ringStroke: Color(0x33FFFFFF),
    heroShadow: Color(0x40286BD1),
    fab1: Color(0xFF4389E9),
    fab2: Color(0xFF2364C6),
    fabText: Color(0xFFFFFFFF),
    fabShadow: Color(0x40296ACB),
    income: Color(0xFF087C70),
    incomeSoft: Color(0xFFDCF5ED),
    expense: Color(0xFFB34D58),
    expenseSoft: Color(0xFFFFEBED),
    walletHalo: Color(0x1FFFFFFF),
    walletFlap: Color(0xFFB9DCFF),
    walletFlapEdge: Color(0xFFEFF8FF),
    walletBody1: Color(0xFFE3F4FF),
    walletBody2: Color(0xFF96C6FF),
    walletBodyEdge: Color(0xFFE4F4FF),
    walletClasp: Color(0xFF70ADF3),
    walletClaspEdge: Color(0xFFE2F2FF),
    walletDot: Color(0xFFEAF6FF),
    walletStar: Color(0xFFE0F2FF),
    incomeCardTint: Color(0xFFEAF4FF),
    expenseCardTint: Color(0xFFEDF0FF),
    cardStar: Color(0xFFA6C9F3),
    bar: Color(0xFF579CF2),
    barSelected: Color(0xFF1C4F99),
    chart: [
      Color(0xFF286BD0),
      Color(0xFF70A9F2),
      Color(0xFFA9D1FF),
      Color(0xFFB8E8E5),
      Color(0xFF4DBDB6),
      Color(0xFF1C4F99),
      Color(0xFF8FD6E8),
      Color(0xFFB9C6F5),
    ],
  );

  static const green = AppPalette(
    id: AppPaletteId.green,
    swatch: Color(0xFFCCD5AE),
    background: Color(0xFFFAFBF8),
    glow1: Color(0xFFEEF0E5),
    glow2: Color(0x99F3F0DC),
    sparkle: Color(0x668EA447),
    primary: Color(0xFF5F702B),
    soft: Color(0xFFEFF1E7),
    text: Color(0xFF383C2A),
    textMuted: Color(0xFF666B55),
    outline: Color(0xFFE6E9DD),
    schemeOutline: Color(0xFFCDD3BC),
    divider: Color(0xFFF3F4F0),
    shadow: Color(0x148EA447),
    headerEnd: Color(0xFFEAEDE1),
    headerBorder: Color(0xFFDDE1D0),
    headerShadow: Color(0x1E8EA447),
    markerTop: Color(0xFFCCD5AE),
    markerBottom: Color(0xFF5F702B),
    hero1: Color(0xFFDEE5C7),
    hero2: Color(0xFFCCD5AE),
    hero3: Color(0xFFB4C284),
    heroText: Color(0xFF393E28),
    heroSoft: Color(0xFF4A5038),
    heroDivider: Color(0x1F000000),
    heroBorder: Color(0xBFFFFFFF),
    ringStroke: Color(0x1A000000),
    heroShadow: Color(0x32B4C284),
    fab1: Color(0xFFDEE5C7),
    fab2: Color(0xFFA8BA6D),
    fabText: Color(0xFF383C2A),
    fabShadow: Color(0x408EA447),
    income: Color(0xFF087C70),
    incomeSoft: Color(0xFFDCF5ED),
    expense: Color(0xFFB34D58),
    expenseSoft: Color(0xFFFFEBED),
    walletHalo: Color(0x1FFFFFFF),
    walletFlap: Color(0xFFEEF1E4),
    walletFlapEdge: Color(0xEBFFFFFF),
    walletBody1: Color(0xFFFFFFFF),
    walletBody2: Color(0xFFE1E7D0),
    walletBodyEdge: Color(0xEBFFFFFF),
    walletClasp: Color(0xFFB1C17A),
    walletClaspEdge: Color(0xEBFFFFFF),
    walletDot: Color(0xFFFFFFFF),
    walletStar: Color(0xFFFFFFFF),
    incomeCardTint: Color(0xFFF3F5EA),
    expenseCardTint: Color(0xFFF6F5EC),
    cardStar: Color(0xFFC3CF98),
    bar: Color(0xFFA8BA6D),
    barSelected: Color(0xFF4A5821),
    chart: [
      Color(0xFF5F702B),
      Color(0xFFA8BA6D),
      Color(0xFFDEE5C7),
      Color(0xFFC9A86A),
      Color(0xFF7FA58A),
      Color(0xFF3E4A1C),
      Color(0xFFE8D9A0),
      Color(0xFFB7C7B0),
    ],
  );

  static const pink = AppPalette(
    id: AppPaletteId.pink,
    swatch: Color(0xFFFFCAD4),
    background: Color(0xFFFCF6F7),
    glow1: Color(0xFFF9DCE1),
    glow2: Color(0x99FBE4EF),
    sparkle: Color(0x66E88598),
    primary: Color(0xFF923A78),
    soft: Color(0xFFF5E3F0),
    text: Color(0xFF462027),
    textMuted: Color(0xFF85565F),
    outline: Color(0xFFF2D4D9),
    schemeOutline: Color(0xFFEBB7C1),
    divider: Color(0xFFF8EDEF),
    shadow: Color(0x14C22946),
    headerEnd: Color(0xFFF4D9DE),
    headerBorder: Color(0xFFEFC3CB),
    headerShadow: Color(0x1EC22946),
    markerTop: Color(0xFFFFCAD4),
    markerBottom: Color(0xFF923A78),
    hero1: Color(0xFFFCE3E8),
    hero2: Color(0xFFFFCAD4),
    hero3: Color(0xFFF299AA),
    heroText: Color(0xFF4A1C25),
    heroSoft: Color(0xFF632D37),
    heroDivider: Color(0x1F000000),
    heroBorder: Color(0xBFFFFFFF),
    ringStroke: Color(0x1A000000),
    heroShadow: Color(0x32F299AA),
    fab1: Color(0xFFFCE3E8),
    fab2: Color(0xFFE88598),
    fabText: Color(0xFF462027),
    fabShadow: Color(0x40C22946),
    income: Color(0xFF087C70),
    incomeSoft: Color(0xFFDCF5ED),
    expense: Color(0xFFB3403F),
    expenseSoft: Color(0xFFFFECE9),
    walletHalo: Color(0x1FFFFFFF),
    walletFlap: Color(0xFFFBDAE0),
    walletFlapEdge: Color(0xEBFFFFFF),
    walletBody1: Color(0xFFFFFFFF),
    walletBody2: Color(0xFFF4C3CC),
    walletBodyEdge: Color(0xEBFFFFFF),
    walletClasp: Color(0xFFE59DAA),
    walletClaspEdge: Color(0xEBFFFFFF),
    walletDot: Color(0xFFFFFFFF),
    walletStar: Color(0xFFFFFFFF),
    incomeCardTint: Color(0xFFFDF0F3),
    expenseCardTint: Color(0xFFFAF0F7),
    cardStar: Color(0xFFF2AEBB),
    bar: Color(0xFFE88598),
    barSelected: Color(0xFF7A2F64),
    chart: [
      Color(0xFF923A78),
      Color(0xFFE88598),
      Color(0xFFFFCAD4),
      Color(0xFFF2B880),
      Color(0xFFC77DAE),
      Color(0xFF5C2149),
      Color(0xFFF7DCA8),
      Color(0xFFB9A6D9),
    ],
  );

  static const purple = AppPalette(
    id: AppPaletteId.purple,
    swatch: Color(0xFFAA98A9),
    background: Color(0xFFFAF8FA),
    glow1: Color(0xFFF0E6EF),
    glow2: Color(0x99E9E6F2),
    sparkle: Color(0x668B6B89),
    primary: Color(0xFF6D466B),
    soft: Color(0xFFF0E8EF),
    text: Color(0xFF3B2B3A),
    textMuted: Color(0xFF736072),
    outline: Color(0xFFE7DEE7),
    schemeOutline: Color(0xFFD2C0D1),
    divider: Color(0xFFF4F0F4),
    shadow: Color(0x146D466B),
    headerEnd: Color(0xFFEBE2EB),
    headerBorder: Color(0xFFE0D1E0),
    headerShadow: Color(0x1E6D466B),
    markerTop: Color(0xFFAA98A9),
    markerBottom: Color(0xFF6D466B),
    hero1: Color(0xFF7F627D),
    hero2: Color(0xFF765874),
    hero3: Color(0xFF65425F),
    heroText: Color(0xFFFFFFFF),
    heroSoft: Color(0xFFF4E6F3),
    heroDivider: Color(0x47FFFFFF),
    heroBorder: Color(0x47FFFFFF),
    ringStroke: Color(0x42FFFFFF),
    heroShadow: Color(0x3265425F),
    fab1: Color(0xFF7F627D),
    fab2: Color(0xFF6D466B),
    fabText: Color(0xFFFFFFFF),
    fabShadow: Color(0x406D466B),
    income: Color(0xFF087C70),
    incomeSoft: Color(0xFFDCF5ED),
    expense: Color(0xFFB34D58),
    expenseSoft: Color(0xFFFFEBED),
    walletHalo: Color(0x1FFFFFFF),
    walletFlap: Color(0xFFEDE9EC),
    walletFlapEdge: Color(0xFFFFFFFF),
    walletBody1: Color(0xFFFFFFFF),
    walletBody2: Color(0xFFDFD8DE),
    walletBodyEdge: Color(0xFFFFFFFF),
    walletClasp: Color(0xFFA484A2),
    walletClaspEdge: Color(0xFFFFFFFF),
    walletDot: Color(0xFFFFFFFF),
    walletStar: Color(0xFFFFFFFF),
    incomeCardTint: Color(0xFFF5EFF4),
    expenseCardTint: Color(0xFFF2F0F7),
    cardStar: Color(0xFFC4AEC2),
    bar: Color(0xFFAA98A9),
    barSelected: Color(0xFF553553),
    chart: [
      Color(0xFF6D466B),
      Color(0xFFAA98A9),
      Color(0xFFDCCFDB),
      Color(0xFFC98F9E),
      Color(0xFF8C83A8),
      Color(0xFF442A43),
      Color(0xFFE3C3C8),
      Color(0xFFB9B7D3),
    ],
  );

  static const ice = AppPalette(
    id: AppPaletteId.ice,
    swatch: Color(0xFFF0F8FF),
    background: Color(0xFFF5FAFE),
    glow1: Color(0xFFF0F8FF),
    glow2: Color(0x99E2F4FF),
    sparkle: Color(0x667BB1E0),
    primary: Color(0xFF1F669F),
    soft: Color(0xFFD7E9F9),
    text: Color(0xFF203446),
    textMuted: Color(0xFF546B80),
    outline: Color(0xFFD4E4F2),
    schemeOutline: Color(0xFFB5D0E8),
    divider: Color(0xFFEDF3F8),
    shadow: Color(0x14297AC2),
    headerEnd: Color(0xFFCAE2F6),
    headerBorder: Color(0xFFC3DAEF),
    headerShadow: Color(0x1E297AC2),
    markerTop: Color(0xFF9BC6EC),
    markerBottom: Color(0xFF1F669F),
    hero1: Color(0xFFFFFFFF),
    hero2: Color(0xFFF0F8FF),
    hero3: Color(0xFFC6E0F6),
    heroText: Color(0xFF1C354A),
    heroSoft: Color(0xFF33516C),
    heroDivider: Color(0x1F000000),
    heroBorder: Color(0xFFC3DAEF),
    ringStroke: Color(0x1A000000),
    heroShadow: Color(0x32297AC2),
    fab1: Color(0xFFBAD8F2),
    fab2: Color(0xFF8BBBE4),
    fabText: Color(0xFF203446),
    fabShadow: Color(0x40297AC2),
    income: Color(0xFF087C70),
    incomeSoft: Color(0xFFDCF5ED),
    expense: Color(0xFFB34D58),
    expenseSoft: Color(0xFFFFEBED),
    walletHalo: Color(0x1FFFFFFF),
    walletFlap: Color(0xFFBAD8F3),
    walletFlapEdge: Color(0xEBFFFFFF),
    walletBody1: Color(0xFFFFFFFF),
    walletBody2: Color(0xFFA1C9ED),
    walletBodyEdge: Color(0xEBFFFFFF),
    walletClasp: Color(0xFF7BB1E0),
    walletClaspEdge: Color(0xEBFFFFFF),
    walletDot: Color(0xFFFFFFFF),
    walletStar: Color(0xFFFFFFFF),
    incomeCardTint: Color(0xFFEEF7FE),
    expenseCardTint: Color(0xFFF1F3FD),
    cardStar: Color(0xFFA6C9F3),
    bar: Color(0xFF7BB1E0),
    barSelected: Color(0xFF18517F),
    chart: [
      Color(0xFF1F669F),
      Color(0xFF7BB1E0),
      Color(0xFFC3DAEF),
      Color(0xFF9FD8D6),
      Color(0xFF4D9FB8),
      Color(0xFF14446B),
      Color(0xFFB5E1F5),
      Color(0xFFBCC5EE),
    ],
  );

  static AppPalette of(AppPaletteId id) => switch (id) {
    AppPaletteId.blue => blue,
    AppPaletteId.green => green,
    AppPaletteId.pink => pink,
    AppPaletteId.purple => purple,
    AppPaletteId.ice => ice,
  };

  /// [background] as the web page's theme color writes it.
  String get cssBackground =>
      '#${(background.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}'
          .toUpperCase();

  // The palettes are fixed: nothing builds a changed copy or a blend.
  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension AppPaletteContext on BuildContext {
  /// Blue under a theme that names no palette.
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.blue;
}

/// Remembers the chosen color on this device. It is a preference, not data,
/// so a failure falls back to the default instead of surfacing.
class PaletteStore {
  const PaletteStore(this._storage);
  final FlutterSecureStorage _storage;

  static const _key = 'app_palette';

  Future<AppPaletteId> read() async {
    try {
      final name = await _storage.read(key: _key);
      return AppPaletteId.values.asNameMap()[name] ?? AppPaletteId.blue;
    } catch (_) {
      return AppPaletteId.blue;
    }
  }

  Future<void> write(AppPaletteId id) =>
      _storage.write(key: _key, value: id.name);
}

final paletteStoreProvider = Provider<PaletteStore>(
  (ref) => const PaletteStore(FlutterSecureStorage()),
);

/// Overridden in `main` with the stored choice, so the first frame is right.
final initialPaletteProvider = Provider<AppPaletteId>(
  (ref) => AppPaletteId.blue,
);

class PaletteNotifier extends Notifier<AppPaletteId> {
  @override
  AppPaletteId build() => ref.watch(initialPaletteProvider);

  Future<void> choose(AppPaletteId id) async {
    state = id;
    try {
      await ref.read(paletteStoreProvider).write(id);
    } catch (_) {
      // The choice still applies until the app is closed.
    }
  }
}

final paletteProvider = NotifierProvider<PaletteNotifier, AppPaletteId>(
  PaletteNotifier.new,
);
