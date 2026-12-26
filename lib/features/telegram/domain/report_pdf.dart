import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/calendar/jalali_month.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../backup/domain/backup_codec.dart';
import 'report_data.dart';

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

  _Pages() {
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

  /// One line of text whose right edge is at [right], or centred on it.
  void text(
    String value, {
    required double right,
    double? top,
    double maxWidth = _width - 2 * _margin,
    double size = 24,
    bool bold = false,
    bool centred = false,
    Color color = _ink,
  }) {
    final painter = TextPainter(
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
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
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

/// The pages of the report, drawn but not yet turned into pixels.
List<ui.Picture> drawReport(ReportData report) {
  final pages = _Pages();
  const right = _width - _margin;

  pages.text(report.title, right: right, size: 40, bold: true);
  pages.y += 90;
  for (final (label, amount) in [
    ('درآمد', report.income),
    ('هزینه', report.expense),
    (report.balanceLabel, report.balance),
  ]) {
    pages.text(label, right: right, color: _muted);
    pages.text(formatToman(amount), right: right - 320, bold: true);
    pages.y += 46;
  }
  pages.y += 16;
  pages.rule();
  pages.y += 30;

  if (report.categories.isEmpty) {
    pages.text('در این ماه هزینه‌ای ثبت نشده است.', right: right);
    pages.finish();
    return pages.pictures;
  }

  pages.text('هزینه به تفکیک دسته', right: right, size: 30, bold: true);
  pages.y += 64;
  _donut(pages, report);

  const percentRight = _margin + 110;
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
    pages.text(category.name, right: right - 36, maxWidth: 400);
    pages.text(formatToman(category.amount), right: 430);
    pages.text('${category.percent}٪', right: percentRight, color: _muted);
    pages.y += 46;
  }

  void header() {
    pages.text('تاریخ', right: right, color: _muted, size: 20);
    pages.text('دسته', right: right - 170, color: _muted, size: 20);
    pages.text('یادداشت', right: right - 370, color: _muted, size: 20);
    pages.text('مبلغ', right: 280, color: _muted, size: 20);
    pages.y += 38;
    pages.rule();
    pages.y += 8;
  }

  pages.y += 30;
  pages.ensure(160);
  pages.text('فهرست هزینه‌ها', right: right, size: 30, bold: true);
  pages.y += 60;
  header();
  for (final expense in report.expenses) {
    if (pages.ensure(40)) header();
    pages.text(formatJalaliDate(expense.date), right: right, size: 20);
    pages.text(expense.category, right: right - 170, size: 20, maxWidth: 180);
    pages.text(expense.note, right: right - 370, size: 20, maxWidth: 290);
    pages.text(formatToman(expense.amount), right: 280, size: 20);
    pages.y += 40;
  }
  pages.finish();
  return pages.pictures;
}

void _donut(_Pages pages, ReportData report) {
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

/// The report of [month] as a PDF file.
Future<Uint8List> buildReportPdf({
  required JalaliMonth month,
  required BackupData data,
  DateTime? until,
}) async {
  final document = pw.Document();
  final report = buildReportData(month: month, data: data, until: until);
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
