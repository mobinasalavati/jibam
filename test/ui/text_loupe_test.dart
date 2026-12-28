import 'package:financial_management/core/widgets/text_loupe.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TextMagnifierConfiguration original;
  setUp(() {
    original = TextMagnifier.adaptiveMagnifierConfiguration;
    installTextLoupe();
  });
  tearDown(() => TextMagnifier.adaptiveMagnifierConfiguration = original);

  Future<TestGesture> longPress(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TextField(
              controller: TextEditingController(text: 'سکه پارسیان دیباگلد'),
              textDirection: TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(EditableText)),
    );
    await tester.pump(const Duration(seconds: 1));
    await gesture.moveBy(const Offset(2, 0));
    await tester.pumpAndSettle();
    return gesture;
  }

  testWidgets('the iPhone loupe enlarges and stays clear of the typed line', (
    tester,
  ) async {
    final gesture = await longPress(tester);

    final lens = find.byType(RawMagnifier);
    final line = tester.getRect(find.byType(EditableText));
    final widget = tester.widget<RawMagnifier>(lens);
    expect(widget.magnificationScale, greaterThan(1.2));
    expect(tester.getRect(lens).bottom, lessThan(line.top - 8));
    // It shows the line under the finger, not whatever it floats over.
    final focal = tester.getCenter(lens) + widget.focalPointOffset;
    expect(focal.dy, moreOrLessEquals(line.center.dy, epsilon: 2));

    await gesture.moveTo(Offset(1, line.center.dy));
    await tester.pumpAndSettle();
    expect(tester.getRect(lens).left, greaterThanOrEqualTo(0));

    await gesture.moveTo(Offset(400, line.center.dy + 120));
    await tester.pumpAndSettle();
    expect(lens, findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
