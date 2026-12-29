import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_prayer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_buttons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantPrayerButtons', () {
    const samplePrayers = [
      ServantPrayer(id: 'terce', label: 'الساعة التالتة', done: true),
      ServantPrayer(id: 'sext', label: 'الساعة السادسة', done: false),
      ServantPrayer(id: 'vespers', label: 'الغروب', done: false),
    ];

    testWidgets(
      'renders heading, filled button with check for done prayers, and outlined button for undone prayers',
      (tester) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: ServantPrayerButtons(
              prayers: samplePrayers,
              onToggle: (_) {},
              title: 'باقي الصلوات',
            ),
          ),
        );

        expect(
          tester.widget<Text>(find.byKey(ServantPrayerButtonsKeys.title)).data,
          'باقي الصلوات',
        );
        expect(
          tester.widget(
            find.byKey(ServantPrayerButtonsKeys.buttonFor('terce')),
          ),
          isA<FilledButton>(),
        );
        expect(
          find.byKey(ServantPrayerButtonsKeys.checkFor('terce')),
          findsOneWidget,
        );
        expect(
          tester.widget(find.byKey(ServantPrayerButtonsKeys.buttonFor('sext'))),
          isA<OutlinedButton>(),
        );
        expect(
          find.byKey(ServantPrayerButtonsKeys.checkFor('sext')),
          findsNothing,
        );
      },
    );

    testWidgets('tapping a prayer button calls onToggle with its id', (
      tester,
    ) async {
      final toggledIds = <String>[];

      await SpiritualNotebookTestApp.pump(
        tester,
        Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: ServantPrayerButtons(
            prayers: samplePrayers,
            onToggle: toggledIds.add,
            title: 'باقي الصلوات',
          ),
        ),
      );

      await tester.tap(find.byKey(ServantPrayerButtonsKeys.buttonFor('sext')));
      await tester.tap(find.byKey(ServantPrayerButtonsKeys.buttonFor('terce')));
      await tester.pump();

      expect(toggledIds, ['sext', 'terce']);
    });

    testWidgets('without onToggle every prayer button is disabled', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const Padding(
          padding: EdgeInsetsDirectional.all(16),
          child: ServantPrayerButtons(
            prayers: samplePrayers,
            onToggle: null,
            title: 'باقي الصلوات',
          ),
        ),
      );

      for (final prayer in samplePrayers) {
        expect(
          tester
              .widget<ButtonStyleButton>(
                find.byKey(ServantPrayerButtonsKeys.buttonFor(prayer.id)),
              )
              .onPressed,
          isNull,
        );
      }
    });

    testWidgets(
      'meets 48dp minimum touch height and exposes toggle semantics',
      (
        tester,
      ) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: ServantPrayerButtons(
              prayers: samplePrayers,
              onToggle: (_) {},
              title: 'باقي الصلوات',
            ),
          ),
        );

        final doneFinder = find.byKey(
          ServantPrayerButtonsKeys.buttonFor('terce'),
        );
        final undoneFinder = find.byKey(
          ServantPrayerButtonsKeys.buttonFor('sext'),
        );

        expect(tester.getSize(doneFinder).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(undoneFinder).height, greaterThanOrEqualTo(48));
        expect(
          tester.getSemantics(doneFinder),
          isSemantics(
            isButton: true,
            hasToggledState: true,
            isToggled: true,
            label: 'الساعة التالتة',
          ),
        );
        expect(
          tester.getSemantics(undoneFinder),
          isSemantics(
            isButton: true,
            hasToggledState: true,
            isToggled: false,
            label: 'الساعة السادسة',
          ),
        );

        handle.dispose();
      },
    );

    testWidgets('renders nothing when prayers list is empty', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantPrayerButtons(
          prayers: const [],
          onToggle: (_) {},
          title: 'باقي الصلوات',
        ),
      );

      expect(find.byKey(ServantPrayerButtonsKeys.title), findsNothing);
    });
  });
}
