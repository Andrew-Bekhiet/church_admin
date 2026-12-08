import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/home_widget_pump.dart';

void main() {
  const className = 'ثالثة ثانوي بنين';

  Future<void> pumpComingSoon(WidgetTester tester) => HomeWidgetPump.pump(
    tester,
    const HomeMyClassCard.comingSoon(
      className: className,
      tag: Text('قريبا'),
    ),
  );

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data ?? '';

  testWidgets('coming soon shows the class name, tag and the soon line', (
    tester,
  ) async {
    await pumpComingSoon(tester);

    expect(textOf(tester, HomeMyClassCardKeys.className), className);
    expect(find.byKey(HomeMyClassCardKeys.tag), findsOneWidget);
    expect(
      textOf(tester, HomeMyClassCardKeys.comingSoonLine),
      'متابعة المخدومين ونوتتهم من هنا، قريب.',
    );
  });

  testWidgets('coming soon is dimmed and ignores taps', (tester) async {
    await pumpComingSoon(tester);

    final dimmed = tester.widget<Opacity>(
      find.byKey(HomeMyClassCardKeys.dimmed),
    );
    expect(dimmed.opacity, 0.6);
    expect(
      find.descendant(
        of: find.byKey(HomeMyClassCardKeys.self),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
  });

  testWidgets('a long class name ellipsizes at 360 px width', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await HomeWidgetPump.pump(
      tester,
      HomeMyClassCard.comingSoon(
        className: List.filled(20, className).join(' '),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
