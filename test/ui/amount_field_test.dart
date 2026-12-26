import 'package:financial_management/core/widgets/amount_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<TextEditingController> pump(WidgetTester tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmountField(controller: controller, label: 'مبلغ'),
        ),
      ),
    );
    return controller;
  }

  testWidgets('an empty field shows a faint zero and the unit', (tester) async {
    final controller = await pump(tester);

    expect(controller.text, isEmpty);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('تومان'), findsOneWidget);
  });

  testWidgets('groups the digits while typing, Persian ones too', (
    tester,
  ) async {
    final controller = await pump(tester);

    await tester.enterText(find.byType(TextFormField), '۶۰۰۰۰۰۰');

    expect(controller.text, '6,000,000');
    expect(parseAmount(controller.text), 6000000);
  });

  test('the cursor stays where the digit was typed', () {
    const formatter = ThousandsFormatter();

    // A 9 typed after the first digit of 1,000.
    final value = formatter.formatEditUpdate(
      const TextEditingValue(text: '1,000'),
      const TextEditingValue(
        text: '19,000',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );

    expect((value.text, value.selection.end), ('19,000', 2));
  });
}
