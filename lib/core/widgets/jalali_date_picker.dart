import 'package:flutter/material.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

/// Shows a Jalali calendar and returns the chosen day at midnight.
Future<DateTime?> pickJalaliDate(BuildContext context, DateTime initial) async {
  final first = Jalali.fromDateTime(DateTime(2020));
  final last = Jalali.fromDateTime(DateTime(2100));
  var start = Jalali.fromDateTime(initial);
  if (start < first) start = first;
  if (start > last) start = last;

  final picked = await showPersianDatePicker(
    context: context,
    initialDate: start,
    firstDate: first,
    lastDate: last,
    // Only the calendar uses the package's Persian month and weekday names;
    // the rest of the app keeps Flutter's own strings.
    builder: (context, child) => Localizations.override(
      context: context,
      locale: const Locale('fa', 'IR'),
      delegates: const [
        PersianMaterialLocalizations.delegate,
        PersianCupertinoLocalizations.delegate,
      ],
      child: child,
    ),
  );
  return picked?.toDateTime();
}
