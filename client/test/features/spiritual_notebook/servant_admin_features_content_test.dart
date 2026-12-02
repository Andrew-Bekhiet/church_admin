import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  const libraryFeature = AdminFeatureKey(key: 'library', name: 'المكتبة');
  const churchRow = AdminFeatureRow(
    scope: 'church',
    ref: 'church-1',
    name: 'كنيسة مارمرقس',
    features: {'library': AdminFeatureCell(enabled: true, source: 'church')},
  );
  const stageRow = AdminFeatureRow(
    scope: 'stage',
    ref: 'stage-prep',
    name: 'مرحلة إعدادي',
    features: {'library': AdminFeatureCell(enabled: false, source: 'stage')},
  );
  const table = AdminFeatureTable(
    features: [libraryFeature],
    rows: [churchRow, stageRow],
  );

  group('ServantAdminFeaturesContent', () {
    testWidgets(
      'renders scope chips and invokes onScopeSelected when tapped',
      (tester) async {
        String? selectedScope;

        await pumpSpiritualNotebookApp(
          tester,
          ServantAdminFeaturesContent(
            state: const ServantAdminFeaturesState(
              table: table,
              minIndependentStudyYear: 7,
            ),
            onRefresh: () async {},
            onScopeSelected: (scope) => selectedScope = scope,
            onToggleFeature: (_, _, _) {},
            onUpdateMinStudyYear: (_) {},
          ),
        );

        expect(
          find.byKey(ServantAdminFeaturesScreenKeys.scopeChipFor('all')),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantAdminFeaturesScreenKeys.scopeChipFor('church')),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantAdminFeaturesScreenKeys.scopeChipFor('stage')),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantAdminFeaturesScreenKeys.scopeChipFor('service')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(ServantAdminFeaturesScreenKeys.scopeChipFor('stage')),
        );
        await tester.pump();

        expect(selectedScope, 'stage');
      },
    );

    testWidgets(
      'renders feature toggles and invokes onToggleFeature when switched',
      (tester) async {
        (AdminFeatureRow, String, bool)? toggled;

        await pumpSpiritualNotebookApp(
          tester,
          ServantAdminFeaturesContent(
            state: const ServantAdminFeaturesState(
              table: table,
              minIndependentStudyYear: 7,
            ),
            onRefresh: () async {},
            onScopeSelected: (_) {},
            onToggleFeature: (row, key, enabled) =>
                toggled = (row, key, enabled),
            onUpdateMinStudyYear: (_) {},
          ),
        );

        final toggleFinder = find.byKey(
          ServantAdminFeaturesScreenKeys.featureToggleFor(
            churchRow.scope,
            churchRow.ref,
            libraryFeature.key,
          ),
        );
        await tester.scrollUntilVisible(
          toggleFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(toggleFinder, findsOneWidget);

        await tester.tap(toggleFinder);
        await tester.pump();

        expect(toggled, (churchRow, libraryFeature.key, false));
      },
    );

    testWidgets(
      'displays live-region toast banner when toastMessage is present',
      (tester) async {
        final handle = tester.ensureSemantics();
        const toast = 'تم تفعيل الميزة لـ كنيسة مارمرقس';

        await pumpSpiritualNotebookApp(
          tester,
          ServantAdminFeaturesContent(
            state: const ServantAdminFeaturesState(
              table: table,
              minIndependentStudyYear: 7,
              toastMessage: toast,
            ),
            onRefresh: () async {},
            onScopeSelected: (_) {},
            onToggleFeature: (_, _, _) {},
            onUpdateMinStudyYear: (_) {},
          ),
        );

        final toastFinder = find.byKey(
          ServantAdminFeaturesScreenKeys.toastBanner,
        );
        expect(toastFinder, findsOneWidget);
        expect(find.text(toast), findsOneWidget);
        expect(
          tester.getSemantics(toastFinder),
          isSemantics(isLiveRegion: true),
        );

        handle.dispose();
      },
    );
  });
}
