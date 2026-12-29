import 'package:flutter/material.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/theme/app_palette.dart';
import '../domain/report_period.dart';

/// Opens a window to jump to a period of [period]'s length. Returns a day
/// inside the chosen one, or null if the window was closed.
Future<DateTime?> pickPeriodDay(BuildContext context, ReportPeriod period) =>
    showDialog<DateTime>(
      context: context,
      builder: (_) => _PeriodPicker(period: period),
    );

class _PeriodPicker extends StatefulWidget {
  const _PeriodPicker({required this.period});
  final ReportPeriod period;

  @override
  State<_PeriodPicker> createState() => _PeriodPickerState();
}

class _PeriodPickerState extends State<_PeriodPicker> {
  /// The month the window shows.
  late JalaliMonth _month = JalaliMonth.of(widget.period.start);

  /// A day or week is chosen from the days of a month; this is the step before.
  bool _choosingMonth = false;

  PeriodKind get _kind => widget.period.kind;
  JalaliMonth get _current => JalaliMonth.of(widget.period.start);

  bool get _byDay => _kind == PeriodKind.day || _kind == PeriodKind.week;

  void _pick(DateTime day) => Navigator.of(context).pop(day);

  void _show(int year, int month) =>
      setState(() => _month = JalaliMonth(year, month));

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: switch (_kind) {
              PeriodKind.day ||
              PeriodKind.week => _choosingMonth ? _months() : _days(),
              PeriodKind.month => _months(),
              PeriodKind.season => _seasons(),
              PeriodKind.year => _years(),
            },
          ),
        ),
      ),
    );
  }

  /// A title between two arrows. In right-to-left layout the first child is on
  /// the right, and "back" points that way.
  Widget _header({
    required Widget title,
    required String back,
    required String forward,
    required VoidCallback onBack,
    required VoidCallback onForward,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        IconButton(
          tooltip: back,
          icon: const Icon(Icons.chevron_left),
          onPressed: onBack,
        ),
        Expanded(child: Center(child: title)),
        IconButton(
          tooltip: forward,
          icon: const Icon(Icons.chevron_right),
          onPressed: onForward,
        ),
      ],
    ),
  );

  Widget _yearHeader() => _header(
    title: _title('${_month.year}'),
    back: 'سال قبل',
    forward: 'سال بعد',
    onBack: () => _show(_month.year - 1, _month.month),
    onForward: () => _show(_month.year + 1, _month.month),
  );

  Widget _title(String text) => Text(
    text,
    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
  );

  Widget _cell(String text, {required bool selected, VoidCallback? onTap}) =>
      Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: selected ? context.palette.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Center(
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    text,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      color: selected ? Colors.white : context.palette.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  List<Widget> _grid(int columns, List<Widget> cells) => [
    for (var i = 0; i < cells.length; i += columns)
      Row(
        children: [
          for (var j = i; j < i + columns; j++)
            Expanded(child: j < cells.length ? cells[j] : const SizedBox()),
        ],
      ),
  ];

  List<Widget> _months() => [
    _yearHeader(),
    ..._grid(3, [
      for (var month = 1; month <= 12; month++)
        _cell(
          JalaliMonth(_month.year, month).name,
          selected: _current == JalaliMonth(_month.year, month),
          onTap: () {
            if (!_byDay) {
              _pick(JalaliMonth(_month.year, month).start);
              return;
            }
            setState(() {
              _month = JalaliMonth(_month.year, month);
              _choosingMonth = false;
            });
          },
        ),
    ]),
  ];

  List<Widget> _seasons() => [
    _yearHeader(),
    ..._grid(2, [
      for (final (index, name) in seasonNames.indexed)
        _cell(
          name,
          selected: _current == JalaliMonth(_month.year, index * 3 + 1),
          onTap: () => _pick(JalaliMonth(_month.year, index * 3 + 1).start),
        ),
    ]),
  ];

  List<Widget> _years() {
    // Twelve at a time, mostly the past.
    final first = _month.year - 8;
    return [
      _header(
        title: _title('انتخاب سال'),
        back: 'سال‌های قبل',
        forward: 'سال‌های بعد',
        onBack: () => _show(_month.year - 12, 1),
        onForward: () => _show(_month.year + 12, 1),
      ),
      ..._grid(3, [
        for (var year = first; year < first + 12; year++)
          _cell(
            '$year',
            selected: year == _current.year,
            onTap: () => _pick(JalaliMonth(year, 1).start),
          ),
      ]),
    ];
  }

  List<Widget> _days() {
    final start = _month.start;
    // Weeks begin on Saturday.
    final blanks = (start.weekday + 1) % 7;
    DateTime day(int number) =>
        DateTime(start.year, start.month, start.day + number - 1);

    return [
      _header(
        title: Tooltip(
          message: 'انتخاب ماه',
          child: TextButton.icon(
            onPressed: () => setState(() => _choosingMonth = true),
            icon: const Icon(Icons.expand_more, size: 18),
            label: _title('${_month.name} ${_month.year}'),
          ),
        ),
        back: 'ماه قبل',
        forward: 'ماه بعد',
        onBack: () => setState(() => _month = _month.previous),
        onForward: () => setState(() => _month = _month.next),
      ),
      ..._grid(7, [
        for (final name in weekDayNames)
          Center(
            child: Text(
              name,
              style: TextStyle(fontSize: 11, color: context.palette.textMuted),
            ),
          ),
      ]),
      ..._grid(7, [
        for (var i = 0; i < blanks; i++) const SizedBox(),
        for (var number = 1; number <= _month.length; number++)
          _cell(
            '$number',
            selected: widget.period.contains(day(number)),
            onTap: () => _pick(day(number)),
          ),
      ]),
    ];
  }
}
