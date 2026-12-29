import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_my_class_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/home_widget_pump.dart';

void main() {
  const className = 'ثالثة ثانوي بنين';
  int opened = 0;

  setUp(() => opened = 0);

  Future<void> pumpOpen(WidgetTester tester) => HomeWidgetPump.pump(
    tester,
    HomeMyClassCard.open(
      className: className,
      members: 12,
      completeToday: 7,
      thirsty: 3,
      onOpen: () => opened++,
    ),
  );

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
    expect(find.byKey(HomeMyClassCardKeys.members), findsNothing);
  });

  testWidgets('coming soon is dimmed and ignores taps', (tester) async {
    await pumpComingSoon(tester);

    final dimmed = tester.widget<Opacity>(
      find.byKey(HomeMyClassCardKeys.dimmed),
    );
    expect(dimmed.opacity, 0.6);

    final tapTarget = tester.widget<InkWell>(
      find.byKey(HomeMyClassCardKeys.tapTarget),
    );
    expect(tapTarget.onTap, isNull);
  });

  testWidgets('open shows the three figures and labels with Arabic digits', (
    tester,
  ) async {
    await pumpOpen(tester);

    expect(textOf(tester, HomeMyClassCardKeys.membersValue), 12.inArabicDigits);
    expect(textOf(tester, HomeMyClassCardKeys.membersLabel), 'مخدومين');
    expect(
      textOf(tester, HomeMyClassCardKeys.completeTodayValue),
      7.inArabicDigits,
    );
    expect(
      textOf(tester, HomeMyClassCardKeys.completeTodayLabel),
      'كمّلوا النهارده',
    );
    expect(textOf(tester, HomeMyClassCardKeys.thirstyValue), 3.inArabicDigits);
    expect(textOf(tester, HomeMyClassCardKeys.thirstyLabel), 'عطشانين');
    expect(find.byKey(HomeMyClassCardKeys.comingSoonLine), findsNothing);
  });

  testWidgets('tapping the open card opens the class', (tester) async {
    await pumpOpen(tester);
    await tester.tap(find.byKey(HomeMyClassCardKeys.className));

    expect(opened, 1);
  });

  testWidgets('open without figures shows the class and no figures', (
    tester,
  ) async {
    await HomeWidgetPump.pump(
      tester,
      HomeMyClassCard.openWithoutFigures(
        className: className,
        onOpen: () => opened++,
      ),
    );

    expect(textOf(tester, HomeMyClassCardKeys.className), className);
    expect(find.byKey(HomeMyClassCardKeys.members), findsNothing);
    expect(find.byKey(HomeMyClassCardKeys.comingSoonLine), findsNothing);
  });

  testWidgets('tapping the card without figures opens the class', (
    tester,
  ) async {
    await HomeWidgetPump.pump(
      tester,
      HomeMyClassCard.openWithoutFigures(
        className: className,
        onOpen: () => opened++,
      ),
    );
    await tester.tap(find.byKey(HomeMyClassCardKeys.className));

    expect(opened, 1);
  });

  testWidgets('a long class name ellipsizes at 360 px width', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await HomeWidgetPump.pump(
      tester,
      HomeMyClassCard.open(
        className: List.filled(20, className).join(' '),
        members: 120,
        completeToday: 70,
        thirsty: 30,
        onOpen: () {},
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
