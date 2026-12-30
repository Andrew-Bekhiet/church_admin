import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const childSize = Size(300, 120);
  final stripeKey = MeetingColorStripeKeys.selfFor('meeting');

  Future<void> pumpStripe(
    WidgetTester tester, {
    required Color? color,
    TextDirection textDirection = TextDirection.rtl,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: textDirection,
      child: Center(
        child: MeetingColorStripe(
          key: stripeKey,
          color: color,
          child: SizedBox.fromSize(size: childSize),
        ),
      ),
    ),
  );

  for (final (textDirection, startX, endX) in [
    (TextDirection.rtl, childSize.width - 1, 1.0),
    (TextDirection.ltr, 1.0, childSize.width - 1),
  ]) {
    testWidgets(
      'the color runs down the whole start edge of the child, and only there, '
      'in ${textDirection.name}',
      (tester) async {
        const color = Color(0xFF1E88E5);

        await pumpStripe(tester, color: color, textDirection: textDirection);

        expect(
          find.byKey(stripeKey),
          paints..path(
            color: color,
            includes: [Offset(startX, 1), Offset(startX, childSize.height - 1)],
            excludes: [
              Offset(endX, childSize.height / 2),
              Offset(childSize.width / 2, 1),
            ],
          ),
        );
      },
    );
  }

  testWidgets('without a color there is no stripe', (tester) async {
    await pumpStripe(tester, color: null);

    expect(find.byKey(stripeKey), paintsNothing);
  });
}
