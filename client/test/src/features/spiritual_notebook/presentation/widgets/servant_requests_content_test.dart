import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantRequestsContent', () {
    testWidgets('each section shows how many requests wait in it', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRequestsContent(
          listsAllClasses: true,
          invite: const SizedBox.shrink(),
          section: ServantRequestsSection.join,
          joinCount: 3,
          editCount: 1,
          onSectionChanged: (_) {},
          onRefresh: () async {},
          requests: const SizedBox.shrink(),
        ),
      );

      expect(
        tester
            .widget<Text>(
              find.byKey(
                ServantRequestsContentKeys.sectionFor(
                  ServantRequestsSection.join,
                ),
              ),
            )
            .data,
        contains(3.inArabicDigits),
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(
                ServantRequestsContentKeys.sectionFor(
                  ServantRequestsSection.edit,
                ),
              ),
            )
            .data,
        contains(1.inArabicDigits),
      );
    });

    testWidgets('tapping «تعديل بيانات» asks for that section', (
      tester,
    ) async {
      final picked = <ServantRequestsSection>[];
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRequestsContent(
          listsAllClasses: true,
          invite: const SizedBox.shrink(),
          section: ServantRequestsSection.join,
          joinCount: 0,
          editCount: 0,
          onSectionChanged: picked.add,
          onRefresh: () async {},
          requests: const SizedBox.shrink(),
        ),
      );

      await tester.tap(
        find.byKey(
          ServantRequestsContentKeys.sectionFor(ServantRequestsSection.edit),
        ),
      );

      expect(picked, [ServantRequestsSection.edit]);
    });
  });
}
