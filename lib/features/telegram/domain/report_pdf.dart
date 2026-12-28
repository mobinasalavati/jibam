import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../backup/domain/backup_codec.dart';
import '../../budget/domain/budget_status.dart';
import '../../claims/domain/claim_math.dart';
import '../../budget/domain/goal_math.dart';
import '../../debts/domain/debt_math.dart';
import '../../gifts/domain/gift_filter.dart';
import '../../investments/domain/holdings.dart';
import '../../investments/domain/investment_labels.dart';
import '../../reports/domain/period_report.dart';
import '../../reports/domain/report_period.dart';

/// Pages are drawn as pictures: Flutter shapes Persian text correctly, which
/// PDF libraries do not reliably do. An A4 page at about 120 dpi.
const _width = 1000.0;
const _height = 1414.0;
const _margin = 60.0;
const _ink = Color(0xFF1F2430);
const _muted = Color(0xFF6B7280);
const _line = Color(0xFFE5E7EB);
const _slices = [
  Color(0xFF4F46E5), Color(0xFFF59E0B), Color(0xFF10B981), //
  Color(0xFFEF4444), Color(0xFF06B6D4), Color(0xFF8B5CF6),
  Color(0xFFEC4899), Color(0xFF84CC16),
];

/// Every category past the colours there are shares the last one.
const _rest = Color(0xFF9CA3AF);

Color _colour(int index) => index < _slices.length ? _slices[index] : _rest;

/// Collects the drawing of one page after another, breaking where one fills.
class _Pages {
  final pictures = <ui.Picture>[];
  late ui.PictureRecorder _recorder;
  late Canvas canvas;
  double y = 0;

  /// Told of every piece of text, and whether any of it was cut.
  final void Function(String value, bool clipped)? onText;

  _Pages([this.onText]) {
    _start();
  }

  void _start() {
    _recorder = ui.PictureRecorder();
    canvas = Canvas(_recorder)
      ..drawRect(
        const Rect.fromLTWH(0, 0, _width, _height),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    y = _margin;
  }

  void finish() => pictures.add(_recorder.endRecording());

  /// Starts a new page unless [height] still fits on this one.
  bool ensure(double height) {
    if (y + height <= _height - _margin) return false;
    finish();
    _start();
    return true;
  }

  TextPainter _lay(
    String value, {
    required double maxWidth,
    required double size,
    bool bold = false,
    bool wrap = false,
    Color color = _ink,
  }) => TextPainter(
    text: TextSpan(
      text: value,
      style: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: size,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: color,
      ),
    ),
    textDirection: TextDirection.rtl,
    maxLines: wrap ? null : 1,
    ellipsis: wrap ? null : '…',
  )..layout(maxWidth: maxWidth);

  /// How tall [value] is when it wraps within [maxWidth].
  double heightOf(String value, {required double maxWidth, double size = 24}) {
    final painter = _lay(value, maxWidth: maxWidth, size: size, wrap: true);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  /// One line of text whose right edge is at [right], or centred on it; with
  /// [wrap] as many lines as it needs.
  void text(
    String value, {
    required double right,
    double? top,
    double maxWidth = _width - 2 * _margin,
    double size = 24,
    bool bold = false,
    bool centred = false,
    bool wrap = false,
    Color color = _ink,
  }) {
    final painter = _lay(
      value,
      maxWidth: maxWidth,
      size: size,
      bold: bold,
      wrap: wrap,
      color: color,
    );
    onText?.call(value, painter.didExceedMaxLines);
    painter.paint(
      canvas,
      Offset(right - painter.width / (centred ? 2 : 1), top ?? y),
    );
    painter.dispose();
  }

  void rule() => canvas.drawLine(
    Offset(_margin, y),
    Offset(_width - _margin, y),
    Paint()
      ..color = _line
      ..strokeWidth = 2,
  );
}

/// Everything the file says: the expenses of the period, its income, and how
/// limits and goals stand.
class ReportDocument {
  ReportDocument({
    required ReportPeriod period,
    required this.data,
    required DateTime now,
  }) : running = period.contains(now),
       report = buildPeriodReport(
         period: period,
         now: now,
         transactions: data.transactions,
         categories: data.categories,
       ),
       title =
           'گزارش ${period.kind == PeriodKind.day ? 'روز' : ''}'
                   '${period.kind == PeriodKind.week ? 'هفته‌ی' : ''} '
                   '${period.label}'
               .replaceAll('  ', ' '),
       subtitle = period.contains(now) ? 'تا ${formatJalaliDate(now)}' : '';

  final BackupData data;
  final PeriodReport report;
  final bool running;
  final String title;
  final String subtitle;

  late final Map<int, String> names = {
    for (final c in data.categories) c.id: c.name,
  };

  /// Every entry of the period that the report counts, oldest first.
  late final List<TransactionEntry> entries = [
    for (final t in data.transactions)
      if (report.period.contains(t.date) && t.type != TransactionType.transfer)
        t,
  ]..sort((a, b) => a.date.compareTo(b.date));

  /// The money that moved for investments in the period, oldest first.
  late final List<ReportEntry> investmentEntries = [
    for (final e in investmentEntriesOf(
      data.investments,
      data.sales,
      data.debts,
      data.investmentPayments,
      topUps: data.investmentTopUps,
    ))
      if (report.period.contains(e.date)) e,
  ]..sort((a, b) => a.date.compareTo(b.date));

  /// What was bought in the period, one row per item. [amount] counts the
  /// purchases without a quantity too, [quantity] cannot.
  late final List<
    ({
      ItemKey item,
      String label,
      double quantity,
      int amount,
      int unquantified,
    })
  >
  bought = () {
    final rows =
        <
          ItemKey,
          ({
            ItemKey item,
            String label,
            double quantity,
            int amount,
            int unquantified,
          })
        >{};
    // At full price, however much of it has been paid.
    final unweighed = <int>{};
    for (final p in withTopUps(data.investments, data.investmentTopUps)) {
      if (!report.period.contains(p.date)) continue;
      final key = itemKey(p.kind, p.coinType, p.coinSoot, p.name);
      final row = rows[key];
      rows[key] = (
        item: key,
        label: row?.label ?? itemLabel(p.kind, p.coinType, p.coinSoot, p.name),
        quantity: (row?.quantity ?? 0) + (p.quantity ?? 0),
        amount: (row?.amount ?? 0) + p.amount,
        // Added money keeps the id of its purchase, which counts once.
        unquantified:
            (row?.unquantified ?? 0) +
            (p.quantity == null && unweighed.add(p.id) ? 1 : 0),
      );
    }
    return rows.values.toList()
      ..sort((a, b) => a.item.kind.index - b.item.kind.index);
  }();

  late final int boughtTotal = bought.fold(0, (sum, b) => sum + b.amount);

  late final int paidForInvestments = investmentEntries
      .where((e) => e.type == TransactionType.expense)
      .fold(0, (sum, e) => sum + e.amount);

  late final int expenseWithInvestments = report.expense + paidForInvestments;

  /// The debts that were open, paid on or taken in the period.
  late final List<({String name, int paidInPeriod, int remainingAtEnd})>
  debtRows = () {
    final end = report.period.endExclusive;
    final states = debtStates(
      debts: data.debts,
      investments: data.investments,
      transactions: [
        for (final t in data.transactions)
          if (t.date.isBefore(end)) t,
      ],
      payments: [
        for (final p in data.investmentPayments)
          if (p.date.isBefore(end)) p,
      ],
      now: end,
    );
    final rows = <({String name, int paidInPeriod, int remainingAtEnd})>[];
    for (final state in states) {
      if (!state.date.isBefore(end)) continue;
      final taken = report.period.contains(state.date);
      var paid = state.payments
          .where((p) => report.period.contains(p.date))
          .fold(0, (sum, p) => sum + p.amount);
      // An investment's first money is counted when it is bought.
      if (taken && state.investment != null) paid += state.debt.paidBefore;
      if (!taken && paid == 0 && state.remaining <= 0) continue;
      rows.add((
        name: state.name,
        paidInPeriod: paid,
        remainingAtEnd: state.remaining,
      ));
    }
    return rows;
  }();

  /// What was still owed at the end of the period, one row per person and
  /// direction. The two directions are never netted.
  late final List<({String person, ClaimDirection direction, int remaining})>
  claimRows = () {
    final end = report.period.endExclusive;
    final open = claimStates(
      claims: [
        for (final c in data.claims)
          if (c.date.isBefore(end)) c,
      ],
      payments: [
        for (final p in data.claimPayments)
          if (p.date.isBefore(end)) p,
      ],
    ).where((s) => s.remaining > 0).toList();
    return [
      for (final group in byPerson(open))
        for (final direction in ClaimDirection.values)
          if (group.states.any((s) => s.claim.direction == direction))
            (
              person: group.person,
              direction: direction,
              remaining: group.states
                  .where((s) => s.claim.direction == direction)
                  .fold<int>(0, (sum, s) => sum + s.remaining),
            ),
    ];
  }();

  late final ({List<Gift> given, List<Gift> received}) gifts = giftsIn(
    data.gifts,
    report.period,
  );

  late final int investedAtEnd = portfolioAsOf(
    data.investments,
    data.sales,
    topUps: data.investmentTopUps,
    gifts: data.gifts,
    before: report.period.endExclusive,
  ).totalCost;

  /// The goals, with the investments at the period's end added to the one
  /// that counts them.
  late final List<Goal> goals = () {
    final end = report.period.endExclusive;
    final states = debtStates(
      debts: data.debts,
      investments: data.investments,
      transactions: const [],
      payments: [
        for (final p in data.investmentPayments)
          if (p.date.isBefore(end)) p,
      ],
      now: end,
    );
    return withInvestments(
      data.goals,
      investedMoney(
        [
          for (final p in data.investments)
            if (p.date.isBefore(end)) p,
        ],
        [
          for (final s in data.sales)
            if (s.date.isBefore(end)) s,
        ],
        [
          for (final s in states)
            if (s.date.isBefore(end)) s,
        ],
        topUps: [
          for (final t in data.investmentTopUps)
            if (t.date.isBefore(end)) t,
        ],
        gifts: [
          for (final g in data.gifts)
            if (g.date?.isBefore(end) ?? false) g,
        ],
      ),
    );
  }();

  /// Limits are monthly, so they are told for a month only.
  late final List<BudgetStatus> limits = report.period.kind != PeriodKind.month
      ? const []
      : budgetStatuses(
          budgets: data.budgets,
          transactions: data.transactions,
          month: JalaliMonth.of(report.period.start),
        );
}

/// The pages of the report, drawn but not yet turned into pixels.
List<ui.Picture> drawReport(
  ReportDocument document, {
  void Function(String value, bool clipped)? onText,
}) {
  final pages = _Pages(onText);
  const right = _width - _margin;
  final report = document.report;

  void heading(String text, {double room = 140}) {
    pages.y += 24;
    pages.ensure(room);
    pages.text(text, right: right, size: 30, bold: true);
    pages.y += 62;
  }

  void line(String label, String value, {Color color = _ink}) {
    pages.ensure(44);
    pages.text(label, right: right, color: _muted, maxWidth: 420);
    pages.text(value, right: right - 440, bold: true, color: color);
    pages.y += 44;
  }

  pages.text(document.title, right: right, size: 40, bold: true);
  pages.y += 60;
  if (document.subtitle.isNotEmpty) {
    pages.text(document.subtitle, right: right, color: _muted, size: 20);
  }
  pages.y += 40;

  line('درآمد', formatToman(report.income));
  line('هزینه', formatToman(report.expense));
  if (document.paidForInvestments > 0) {
    line('هزینه با سرمایه', formatToman(document.expenseWithInvestments));
  }
  line('میانگین هزینه‌ی روزانه', formatToman(report.dailyAverage));
  final change = changePercent(report.expense, report.previousTotal);
  line(
    'هزینه‌ی دوره‌ی قبل',
    change == null
        ? 'ثبت نشده'
        : '${formatToman(report.previousTotal)} '
              '(${change.abs()}٪ ${change < 0 ? 'کمتر' : 'بیشتر'} شده)',
  );
  pages.rule();

  if (report.categories.isEmpty) {
    pages.y += 30;
    pages.text('در این دوره هزینه‌ای ثبت نشده است.', right: right);
    pages.y += 44;
  } else {
    heading('سهم هر دسته', room: 500);
    _donut(pages, report);
    for (var i = 0; i < report.categories.length; i++) {
      final category = report.categories[i];
      pages.ensure(46);
      pages.canvas.drawRRect(
        RRect.fromLTRBR(
          right - 22,
          pages.y + 9,
          right,
          pages.y + 31,
          const Radius.circular(5),
        ),
        Paint()..color = _colour(i),
      );
      pages.text(category.name, right: right - 36, maxWidth: 320);
      pages.text(formatToman(category.amount), right: 500);
      final moved = changePercent(category.amount, category.previous);
      pages.text('${category.percent}٪', right: 220, color: _muted);
      pages.text(
        report.previousTotal == 0
            ? ''
            : moved == null
            ? 'تازه'
            : '${moved < 0 ? '↓' : '↑'} ${moved.abs()}٪',
        right: _margin + 80,
        color: _muted,
        size: 20,
      );
      pages.y += 46;
    }

    heading('مقایسه‌ی دسته‌ها', room: 420);
    _bars(
      pages,
      [for (final c in report.categories) c.name],
      [for (final c in report.categories) c.amount],
    );

    if (report.buckets.isNotEmpty) {
      heading('روند هزینه', room: 420);
      _trend(
        pages,
        [for (final b in report.buckets) b.bucket.label],
        [for (final b in report.buckets) b.amount],
      );
    }

    heading('بزرگ‌ترین خرج‌ها');
    // The file's report is built without investments.
    for (final row in report.largest.whereType<TransactionReportEntry>()) {
      final t = row.entry;
      line(
        '${formatJalaliDate(t.date)}  ${document.names[t.categoryId] ?? ''}'
        '${t.note.isEmpty ? '' : ' · ${t.note}'}',
        formatToman(t.amount),
      );
    }
  }

  if (document.limits.isNotEmpty) {
    heading('سقف دسته‌ها');
    for (final status in document.limits) {
      final left = status.limit - status.spent;
      line(
        '${document.names[status.categoryId] ?? ''}'
        ' (سقف ${formatNumber(status.limit)})',
        left < 0
            ? '${formatToman(-left)} بیشتر از سقف'
            : '${formatToman(left)} مانده',
        color: left < 0 ? const Color(0xFFB34D58) : _ink,
      );
    }
  }

  if (document.goals.isNotEmpty) {
    heading('هدف‌ها');
    for (final goal in document.goals) {
      line(
        goal.name,
        '${formatNumber(goal.savedAmount)} از '
        '${formatToman(goal.targetAmount)}',
      );
    }
  }

  _investments(pages, document, heading, line);

  if (document.debtRows.isNotEmpty) {
    heading('وام و قسط‌ها');
    for (final row in document.debtRows) {
      line(
        row.name,
        'این دوره ${formatNumber(row.paidInPeriod)} · '
        'مانده ${formatNumber(row.remainingAtEnd)}',
      );
    }
  }

  if (document.claimRows.isNotEmpty) {
    heading('طلب و بدهی');
    for (final row in document.claimRows) {
      final mine = row.direction == ClaimDirection.theyOwe;
      line(
        row.person,
        '${mine ? 'طلب' : 'بدهی'} ${formatNumber(row.remaining)}',
      );
    }
  }

  _gifts(pages, document, heading);

  if (document.entries.isNotEmpty) {
    void columns() {
      pages.text('تاریخ', right: right, color: _muted, size: 20);
      pages.text('دسته', right: right - 170, color: _muted, size: 20);
      pages.text('یادداشت', right: right - 390, color: _muted, size: 20);
      pages.text('مبلغ', right: 280, color: _muted, size: 20);
      pages.y += 38;
      pages.rule();
      pages.y += 8;
    }

    heading('همه‌ی تراکنش‌ها', room: 220);
    columns();
    for (final t in document.entries) {
      if (pages.ensure(40)) columns();
      final income = t.type == TransactionType.income;
      pages.text(formatJalaliDate(t.date), right: right, size: 20);
      pages.text(
        '${document.names[t.categoryId] ?? ''}${income ? ' (درآمد)' : ''}',
        right: right - 170,
        size: 20,
        maxWidth: 210,
      );
      pages.text(t.note, right: right - 390, size: 20, maxWidth: 270);
      pages.text(formatToman(t.amount), right: 280, size: 20);
      pages.y += 40;
    }
  }
  pages.finish();
  return pages.pictures;
}

/// What was bought and sold in the period and what it all came to.
void _investments(
  _Pages pages,
  ReportDocument document,
  void Function(String, {double room}) heading,
  void Function(String, String, {Color color}) line,
) {
  final rows = document.investmentEntries;
  if (rows.isEmpty && document.investedAtEnd == 0) return;
  const right = _width - _margin;
  heading('سرمایه', room: 220);

  if (document.bought.isNotEmpty) {
    line('خرید این دوره', '');
    for (final row in document.bought) {
      line(
        [
          row.label,
          if (row.quantity > 0) quantityText(row.item.kind, row.quantity),
          if (row.unquantified > 0) '${row.unquantified} خرید بی‌مقدار',
        ].join(' · '),
        formatToman(row.amount),
      );
    }
    line('جمع قیمت خرید', formatToman(document.boughtTotal));
    pages.rule();
    pages.y += 12;
  }

  for (final entry in rows) {
    final (
      String word,
      InvestmentKind kind,
      String label,
      double? quantity,
      String note,
    ) = switch (entry) {
      PurchaseReportEntry(purchase: final p, counted: final counted) => (
        counted == null ? 'خرید' : 'پیش‌پرداخت',
        p.kind,
        itemLabel(p.kind, p.coinType, p.coinSoot, p.name),
        p.quantity,
        p.note,
      ),
      SaleReportEntry(sale: final s) => (
        'فروش',
        s.kind,
        itemLabel(s.kind, s.coinType, s.coinSoot, s.name),
        s.quantity,
        s.note,
      ),
      InstallmentReportEntry(purchase: final p, payment: final paid) => (
        'قسط',
        p.kind,
        itemLabel(p.kind, p.coinType, p.coinSoot, p.name),
        null,
        paid.note,
      ),
      TopUpReportEntry(purchase: final p, topUp: final added) => (
        'پول اضافه‌ی',
        p.kind,
        itemLabel(p.kind, p.coinType, p.coinSoot, p.name),
        added.quantity,
        p.note,
      ),
      TransactionReportEntry() => throw StateError('not an investment'),
    };
    pages.ensure(note.isEmpty ? 40 : 70);
    pages.text(formatJalaliDate(entry.date), right: right, size: 20);
    pages.text(
      [
        '$word $label',
        if (quantity != null) quantityText(kind, quantity),
      ].join(' · '),
      right: right - 170,
      size: 20,
      maxWidth: 480,
    );
    pages.text(formatToman(entry.amount), right: 280, size: 20);
    pages.y += 34;
    if (note.isNotEmpty) {
      pages.text(
        note,
        right: right - 170,
        size: 18,
        color: _muted,
        maxWidth: 690,
      );
      pages.y += 30;
    }
    pages.y += 6;
  }

  pages.y += 10;
  line('جمع سرمایه تا پایان دوره', formatToman(document.investedAtEnd));
}

/// The gifts of the period. Each has its own lines, so that no name, thing or
/// occasion is cut.
void _gifts(
  _Pages pages,
  ReportDocument document,
  void Function(String, {double room}) heading,
) {
  final (:given, :received) = document.gifts;
  if (given.isEmpty && received.isEmpty) return;
  const right = _width - _margin;
  const size = 20.0;
  const nameWidth = 440.0;
  const restWidth = _width - 2 * _margin;
  heading('هدیه‌ها', room: 220);
  for (final (label, list) in [('دادم', given), ('گرفتم', received)]) {
    if (list.isEmpty) continue;
    pages.ensure(140);
    pages.text(label, right: right, bold: true, size: 22);
    pages.y += 40;
    for (final gift in list) {
      final lines = [
        gift.title,
        if (gift.occasion.isNotEmpty) gift.occasion,
      ];
      double height(String value, double width) =>
          pages.heightOf(value, maxWidth: width, size: size);
      final first = height(gift.person, nameWidth);
      pages.ensure(
        lines.fold(first + 12, (sum, l) => sum + height(l, restWidth)),
      );
      pages.text(
        gift.person,
        right: right,
        maxWidth: nameWidth,
        size: size,
        wrap: true,
      );
      pages.text(formatJalaliDate(gift.date!), right: right - 480, size: size);
      if (gift.amount case final amount?) {
        pages.text(formatToman(amount), right: 280, size: size);
      }
      pages.y += first;
      for (final line in lines) {
        pages.text(
          line,
          right: right,
          maxWidth: restWidth,
          size: size,
          color: _muted,
          wrap: true,
        );
        pages.y += height(line, restWidth);
      }
      pages.y += 12;
    }
  }
}

/// Horizontal bars, one per name, the longest filling the room there is.
void _bars(_Pages pages, List<String> names, List<int> amounts) {
  const barRight = _width - _margin - 260;
  const longest = barRight - _margin - 200;
  final top = amounts.fold<int>(1, math.max);
  for (var i = 0; i < names.length; i++) {
    pages.ensure(44);
    pages.text(names[i], right: _width - _margin, size: 20, maxWidth: 250);
    final length = math.max(4.0, longest * amounts[i] / top);
    pages.canvas.drawRRect(
      RRect.fromLTRBR(
        barRight - length,
        pages.y + 6,
        barRight,
        pages.y + 30,
        const Radius.circular(5),
      ),
      Paint()..color = _colour(i),
    );
    pages.text(
      formatNumber(amounts[i]),
      right: barRight - length - 12,
      size: 18,
      color: _muted,
      maxWidth: 190,
    );
    pages.y += 44;
  }
}

/// A line over time, the first value on the right.
void _trend(_Pages pages, List<String> labels, List<int> amounts) {
  const height = 300.0;
  const left = _margin;
  const right = _width - _margin - 140;
  final top = amounts.fold<int>(1, math.max);
  final base = pages.y + height;
  final step = amounts.length < 2 ? 0.0 : (right - left) / (amounts.length - 1);
  Offset at(int i) =>
      Offset(right - step * i, base - height * amounts[i] / top);

  final grid = Paint()
    ..color = _line
    ..strokeWidth = 2;
  for (final share in const [0, 0.5, 1]) {
    final y = base - height * share;
    pages.canvas.drawLine(Offset(left, y), Offset(right, y), grid);
    pages.text(
      formatNumber(roundMoney((top * share).round())),
      right: _width - _margin,
      top: y - 16,
      size: 18,
      color: _muted,
      maxWidth: 130,
    );
  }
  final path = Path()..moveTo(at(0).dx, at(0).dy);
  for (var i = 1; i < amounts.length; i++) {
    path.lineTo(at(i).dx, at(i).dy);
  }
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..color = _slices.first;
  pages.canvas.drawPath(path, stroke);
  final every = (amounts.length / 12).ceil().clamp(1, 7);
  for (var i = 0; i < amounts.length; i++) {
    pages.canvas.drawCircle(at(i), 5, Paint()..color = _slices.first);
    if (i % every == 0) {
      pages.text(
        labels[i],
        right: at(i).dx,
        top: base + 8,
        size: 18,
        color: _muted,
        centred: true,
      );
    }
  }
  pages.y += height + 56;
}

void _donut(_Pages pages, PeriodReport report) {
  const radius = 170.0;
  final centre = Offset(_width / 2, pages.y + radius);
  final ring = Rect.fromCircle(center: centre, radius: radius - 35);
  var angle = -math.pi / 2;
  for (var i = 0; i < report.categories.length; i++) {
    // By amount, not by the rounded percentage, so a small one still shows.
    final sweep = report.categories[i].amount / report.expense * 2 * math.pi;
    pages.canvas.drawArc(
      ring,
      angle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 70
        ..color = _colour(i),
    );
    angle += sweep;
  }
  pages.text(
    'جمع هزینه',
    right: centre.dx,
    top: centre.dy - 40,
    centred: true,
    color: _muted,
    size: 20,
  );
  pages.text(
    formatNumber(report.expense),
    right: centre.dx,
    top: centre.dy - 8,
    centred: true,
    bold: true,
    maxWidth: 190,
  );
  pages.y += 2 * radius + 36;
}

/// The report of [period] as a PDF file.
Future<Uint8List> buildReportPdf({
  required ReportPeriod period,
  required BackupData data,
  required DateTime now,
}) async {
  final document = pw.Document();
  final report = ReportDocument(period: period, data: data, now: now);
  for (final picture in drawReport(report)) {
    final image = await picture.toImage(_width.toInt(), _height.toInt());
    final pixels = await image.toByteData();
    final page = pw.RawImage(
      bytes: pixels!.buffer.asUint8List(),
      width: image.width,
      height: image.height,
    );
    image.dispose();
    picture.dispose();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(page, fit: pw.BoxFit.fill),
      ),
    );
  }
  return document.save();
}
