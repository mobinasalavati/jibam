import 'package:shamsi_date/shamsi_date.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/fold_name.dart';
import '../../reports/domain/report_period.dart';

/// The gifts that match what is chosen. [year], [season] (0 to 3) and [month]
/// are Jalali; a gift without a date matches only when no year is chosen.
List<Gift> filterGifts(
  List<Gift> gifts, {
  bool? received,
  int? year,
  int? season,
  int? month,
  String person = '',
}) {
  final name = foldName(person);
  bool inTime(DateTime? date) {
    if (year == null) return true;
    if (date == null) return false;
    final jalali = Jalali.fromDateTime(date);
    return jalali.year == year &&
        (season == null || (jalali.month - 1) ~/ 3 == season) &&
        (month == null || jalali.month == month);
  }

  return [
    for (final gift in gifts)
      if ((received == null ||
              (gift.source == GiftSource.received) == received) &&
          inTime(gift.date) &&
          foldName(gift.person).contains(name))
        gift,
  ];
}

/// The dated gifts of [period], each way apart, newest first.
({List<Gift> given, List<Gift> received}) giftsIn(
  List<Gift> gifts,
  ReportPeriod period,
) {
  final inside = [
    for (final gift in gifts)
      if (gift.date case final date? when period.contains(date)) gift,
  ]..sort((a, b) => b.date!.compareTo(a.date!));
  return (
    given: [
      for (final gift in inside)
        if (gift.source != GiftSource.received) gift,
    ],
    received: [
      for (final gift in inside)
        if (gift.source == GiftSource.received) gift,
    ],
  );
}

/// Direction, thing, occasion and date; the amount is shown apart.
String giftLine(Gift gift) {
  final date = gift.date;
  return [
    '${gift.source == GiftSource.received ? '↓' : '↑'} ${gift.title}',
    if (gift.occasion.isNotEmpty) gift.occasion,
    if (date != null) formatJalaliDate(date),
  ].join(' · ');
}
