import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_candidate.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_written.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_loaded_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_request_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_requests_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_join_requests_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_link_request_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_content.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/digit_dots.dart';
import '../../support/latin_digits.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

void main() {
  const firstClass = ServantRequestsFixtures.firstClass;
  const birthDate = '2012-03-15';
  const fatherPhone = '+201002223333';
  const writtenLink = LinkRequest(
    id: 'link-written',
    state: LinkRequestState.pending,
    tier: LinkRequestTier.medium,
    twin: false,
    source: LinkRequestSource.join,
    typedName: 'مريم جرجس',
    typedBirthDate: birthDate,
    held: [LinkRequestCandidate(personRef: '5513', name: 'مريم جرجس')],
  );
  const joined = ServantRequestsFixtures.joinedLink;
  final joinedAt = DateTime.utc(2026, 12, 7, 8);
  final joinedWithFather = LinkRequest(
    id: joined.id,
    state: joined.state,
    tier: joined.tier,
    twin: joined.twin,
    source: joined.source,
    typedName: joined.typedName,
    held: joined.held,
    written: LinkRequestWritten(
      gender: joined.written?.gender,
      studyYear: joined.written?.studyYear,
      phone: joined.written?.phone,
      fatherPhone: fatherPhone,
    ),
    createdAt: joinedAt,
  );
  const book = LibraryBook(
    id: 'book-1',
    title: 'سير القديسين',
    category: 'سير',
    pages: 120,
    driveUrl: 'https://drive.example.org/book-1',
    stages: [],
    openedCount: 12,
    finishedCount: 3,
  );

  /// The join requests, sixteen hours after he joined from the class link.
  Future<void> pumpJoinRequests(WidgetTester tester) => withClock(
    Clock.fixed(joinedAt.add(const Duration(hours: 16))),
    () => SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantJoinRequestsList(
          requests: [
            const CohortRequest(cohort: firstClass, request: writtenLink),
            CohortRequest(cohort: firstClass, request: joinedWithFather),
          ],
          isSubmitting: false,
          busyJoined: const {},
          onApproveAll: () {},
          onApprove: (_) {},
          onReject: (_) {},
          onDecideJoined: (_, _) {},
        ),
      ),
    ),
  );

  Future<void> pumpEditRequests(WidgetTester tester) =>
      SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: ServantEditRequestsList(
            requests: const [
              CohortRequest(
                cohort: firstClass,
                request: ServantRequestsFixtures.firstEdit,
              ),
              CohortRequest(
                cohort: firstClass,
                request: ServantRequestsFixtures.secondEdit,
              ),
            ],
            directory: const {},
            isSubmitting: false,
            onApprove: (_) {},
            onReject: (_) {},
          ),
        ),
      );

  Future<void> pumpLibrary(WidgetTester tester) =>
      SpiritualNotebookTestApp.pump(
        tester,
        ServantLibraryLoadedView(
          state: const ServantLibraryLoaded(
            books: [book],
            canManageBooks: true,
          ),
          onRefresh: () async {},
          onAddBook: () {},
          onDeleteBook: (_) {},
          onOpenBook: (_) {},
        ),
      );

  group(
    '«الطلبات» and «المكتبة» write every number in Arabic-Indic digits',
    () {
      testWidgets('in the join requests, how long ago each came too', (
        tester,
      ) async {
        await pumpJoinRequests(tester);

        expect(
          find.byKey(ServantJoinedByLinkCardKeys.whenFor(joined.id)),
          findsOneWidget,
        );
        expect(
          LatinDigits.textsUnder(tester, find.byType(ServantJoinRequestsList)),
          isEmpty,
        );
      });

      testWidgets('in the edit requests', (tester) async {
        await pumpEditRequests(tester);

        expect(
          LatinDigits.textsUnder(tester, find.byType(ServantEditRequestsList)),
          isEmpty,
        );
      });

      testWidgets('in the library', (tester) async {
        await pumpLibrary(tester);

        expect(
          LatinDigits.textsUnder(tester, find.byType(ServantLibraryLoadedView)),
          isEmpty,
        );
      });
    },
  );

  group('«الطلبات» and «المكتبة» keep «·» away from every number', () {
    testWidgets('in the sections and their counts', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRequestsContent(
          listsAllClasses: true,
          invite: null,
          section: ServantRequestsSection.join,
          joinCount: 2,
          editCount: 3,
          onSectionChanged: (_) {},
          onRefresh: () async {},
          requests: const SizedBox.shrink(),
        ),
      );

      expect(
        DigitDots.textsUnder(tester, find.byType(ServantRequestsContent)),
        isEmpty,
      );
    });

    testWidgets('in the join requests', (tester) async {
      await pumpJoinRequests(tester);

      expect(
        DigitDots.textsUnder(tester, find.byType(ServantJoinRequestsList)),
        isEmpty,
      );
    });

    testWidgets('in the library', (tester) async {
      await pumpLibrary(tester);

      expect(
        DigitDots.textsUnder(tester, find.byType(ServantLibraryLoadedView)),
        isEmpty,
      );
    });
  });

  group('«الطلبات» writes phones and dates left to right', () {
    testWidgets('the birth date a joiner wrote', (tester) async {
      await pumpJoinRequests(tester);

      expect(
        tester
            .widget<Text>(
              find.byKey(
                ServantLinkRequestCardKeys.birthDateFor(writtenLink.id),
              ),
            )
            .data,
        'تاريخ الميلاد المكتوب: ${birthDate.leftToRightDate}',
      );
    });

    testWidgets('the phones a joiner from the class link wrote', (
      tester,
    ) async {
      await pumpJoinRequests(tester);

      final detail = tester
          .widget<Text>(
            find.byKey(ServantJoinedByLinkCardKeys.detailFor(joined.id)),
          )
          .data;
      expect(
        detail,
        allOf(
          contains(
            'موبايله: ${joined.written?.phone?.leftToRightWithArabicDigits}',
          ),
          contains('الأب: ${fatherPhone.leftToRightWithArabicDigits}'),
        ),
      );
    });

    testWidgets('the phone and the birth date an edit asks for', (
      tester,
    ) async {
      const phoneEdit = ServantRequestsFixtures.firstEdit;
      const birthDateEdit = ServantRequestsFixtures.secondEdit;
      final askedPhone = '${phoneEdit.changes[EditRequestField.phone]}';
      final askedBirthDate =
          '${birthDateEdit.changes[EditRequestField.birthDate]}';
      await pumpEditRequests(tester);

      expect(
        [
          for (final (edit, field) in [
            (phoneEdit, EditRequestField.phone),
            (birthDateEdit, EditRequestField.birthDate),
          ])
            tester
                .widget<Text>(
                  find.byKey(
                    ServantEditRequestCardKeys.askedFor(edit.id, field),
                  ),
                )
                .data,
        ],
        [
          'عايز يبقى: ${askedPhone.leftToRightWithArabicDigits}',
          'عايز يبقى: ${askedBirthDate.leftToRightDate}',
        ],
      );
    });
  });
}
