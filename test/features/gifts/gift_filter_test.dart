import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/gifts/domain/gift_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

Gift _gift(
  int id, {
  String person = 'مریم',
  GiftSource source = GiftSource.earlier,
  DateTime? date,
  String occasion = '',
}) => Gift(
  id: id,
  person: person,
  title: 'عطر',
  source: source,
  date: date,
  name: '',
  occasion: occasion,
  toInvestments: false,
);

DateTime _day(int year, int month, int day) =>
    Jalali(year, month, day).toDateTime();

List<int> _ids(List<Gift> gifts) => [for (final g in gifts) g.id];

void main() {
  test('the two directions', () {
    final gifts = [_gift(1), _gift(2, source: GiftSource.received)];

    expect(_ids(filterGifts(gifts)), [1, 2]);
    expect(_ids(filterGifts(gifts, received: false)), [1]);
    expect(_ids(filterGifts(gifts, received: true)), [2]);
  });

  test('the edges of years, seasons and months', () {
    final gifts = [
      _gift(1, date: _day(1403, 12, 30)),
      _gift(2, date: _day(1404, 1, 1)),
      _gift(3, date: _day(1404, 3, 31).add(const Duration(hours: 23))),
      _gift(4, date: _day(1404, 4, 1)),
    ];

    expect(_ids(filterGifts(gifts, year: 1403)), [1]);
    expect(_ids(filterGifts(gifts, year: 1403, season: 3)), [1]);
    expect(_ids(filterGifts(gifts, year: 1404, season: 0)), [2, 3]);
    expect(_ids(filterGifts(gifts, year: 1404, season: 1)), [4]);
    expect(_ids(filterGifts(gifts, year: 1404, month: 3)), [3]);
  });

  test('one without a date is seen only when no year is chosen', () {
    final gifts = [_gift(1)];

    expect(_ids(filterGifts(gifts)), [1]);
    expect(filterGifts(gifts, year: 1404), isEmpty);
  });

  test('a name is found whichever keyboard typed it', () {
    final gifts = [_gift(1, person: 'يكتا'), _gift(2, person: 'علی')];

    expect(_ids(filterGifts(gifts, person: 'یکتا')), [1]);
    expect(_ids(filterGifts(gifts, person: 'کت')), [1]);
  });

  test('a gift as one line', () {
    expect(
      giftLine(_gift(1, occasion: 'عروسی', date: _day(1405, 8, 12))),
      '↑ عطر · عروسی · 1405/08/12',
    );
    expect(giftLine(_gift(1, source: GiftSource.received)), '↓ عطر');
  });
}
