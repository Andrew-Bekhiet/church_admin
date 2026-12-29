import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_invite_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_invite.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/servant_requests_fixtures.dart';

void main() {
  group('ServantRequestsInvite', () {
    const firstClass = ServantRequestsFixtures.firstClass;

    testWidgets("the link says until which of Cairo's days it lets people "
        'in, in Arabic', (tester) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantRequestsInvite(
                  classes: const [firstClass],
                  selected: firstClass,
                  invite: CohortInvite(
                    token: 'invite-token-1',
                    expiresAt: DateTime.utc(2027, 1, 6, 22, 30),
                  ),
                  onSelectClass: (_) {},
                  onCreate: () {},
                  onCopy: (_) {},
                  onShare: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.byKey(ServantInviteLinkCardKeys.expiresText))
            .data,
        endsWith('صالح لحد ٧ يناير'),
      );
    });
  });
}
