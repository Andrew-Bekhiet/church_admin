import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/select_meeting_bottom_sheet.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_list_tile.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../contrast_ratio.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_meetings_dao.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

void main() {
  late MockMeetingsDAO meetingsDAO;

  setUp(() {
    meetingsDAO = MockMeetingsDAO();
    final database = MockDatabaseService();
    when(() => database.meetings).thenReturn(meetingsDAO);

    initGlobalProviderContainer([
      databaseServiceProvider.overrideWithValue(database),
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> openSelector(
    WidgetTester tester, {
    required List<Meeting> meetings,
    required Meeting currentMeeting,
    bool isDark = false,
  }) async {
    when(
      meetingsDAO.streamAllInListingOrder,
    ).thenAnswer(
      (_) => PaginatableStream.simple(
        factory: (_) => Stream.value(PaginatableStreamResponse(data: meetings)),
      ),
    );

    await tester.pumpWidget(
      MaterialUiTestApp(
        theme: ThemingService.getDefault(
          isDark: isDark,
          greatFeastTheme: false,
        ),
        child: SelectMeetingBottomSheet(currentMeeting: currentMeeting),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inCardOf(Meeting meeting, Finder matching) => find.descendant(
    of: find.byKey(SelectMeetingBottomSheetKeys.meetingFor(meeting.id)),
    matching: matching,
  );

  Color cardColorOf(WidgetTester tester, Meeting meeting) =>
      switch (tester.widget<Card>(inCardOf(meeting, find.byType(Card)))) {
        Card(:final color?) => color,
        _ => fail('The card of ${meeting.name} has no color'),
      };

  testWidgets('each meeting shows its own color', (tester) async {
    const blueMeeting = Meeting(
      id: 'blue-meeting',
      name: 'مدارس الأحد',
      audience: MeetingAudience.onlyPersons,
      isArchived: false,
      color: Color(0xFF1E88E5),
    );
    const redCurrentMeeting = Meeting(
      id: 'red-meeting',
      name: 'اجتماع الخدام',
      audience: MeetingAudience.onlyServants,
      isArchived: false,
      color: Color(0xFFD32F2F),
    );
    await openSelector(
      tester,
      meetings: [blueMeeting, redCurrentMeeting],
      currentMeeting: redCurrentMeeting,
    );

    for (final meeting in [blueMeeting, redCurrentMeeting]) {
      expect(
        inCardOf(
          meeting,
          find.byKey(MeetingColorStripeKeys.selfFor(meeting.id)),
        ),
        paints..path(color: meeting.color),
      );
    }
  });

  for (final isDark in [false, true]) {
    final themeName = isDark ? 'dark' : 'light';

    testWidgets(
      'in the $themeName theme, the subtitle and check of the current '
      'meeting are readable on its card',
      (tester) async {
        const meeting = Meeting(
          id: 'current-meeting',
          name: 'مدارس الأحد',
          audience: MeetingAudience.onlyPersons,
          isArchived: false,
          service: Service(id: 'primary', name: 'خدمة ابتدائي'),
        );
        await openSelector(
          tester,
          meetings: [meeting],
          currentMeeting: meeting,
          isDark: isDark,
        );

        Color drawnColorOf(Finder finder) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: finder,
              matching: find.byType(RichText),
              matchRoot: true,
            ),
          );

          return switch (paragraph.text.style) {
            TextStyle(:final color?) => color,
            _ => fail('${paragraph.text} is drawn without a color'),
          };
        }

        final cardColor = cardColorOf(tester, meeting);
        final subtitle = inCardOf(
          meeting,
          find.byKey(MeetingListTileKeys.subtitle),
        );
        final check = inCardOf(
          meeting,
          find.byKey(MeetingListTileKeys.selectedCheck),
        );

        expect(
          drawnColorOf(subtitle).contrastAgainst(cardColor),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
        );
        expect(
          drawnColorOf(check).contrastAgainst(cardColor),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
        );
      },
    );
  }

  testWidgets('only the current meeting has a check', (tester) async {
    const currentMeeting = Meeting(
      id: 'current-meeting',
      name: 'مدارس الأحد',
      audience: MeetingAudience.onlyPersons,
      isArchived: false,
    );
    const otherMeeting = Meeting(
      id: 'other-meeting',
      name: 'اجتماع الخدام',
      audience: MeetingAudience.onlyServants,
      isArchived: false,
    );
    await openSelector(
      tester,
      meetings: [otherMeeting, currentMeeting],
      currentMeeting: currentMeeting,
    );

    final check = find.byKey(MeetingListTileKeys.selectedCheck);

    expect(inCardOf(currentMeeting, check), findsOneWidget);
    expect(inCardOf(otherMeeting, check), findsNothing);
  });

  testWidgets('meetings are shown in the order they are streamed in', (
    tester,
  ) async {
    const firstMeeting = Meeting(
      id: 'first-meeting',
      name: 'مدارس الأحد',
      audience: MeetingAudience.onlyPersons,
      isArchived: false,
    );
    const secondCurrentMeeting = Meeting(
      id: 'second-meeting',
      name: 'اجتماع الخدام',
      audience: MeetingAudience.onlyServants,
      isArchived: false,
    );
    await openSelector(
      tester,
      meetings: [firstMeeting, secondCurrentMeeting],
      currentMeeting: secondCurrentMeeting,
    );

    double topOf(Meeting meeting) => tester
        .getTopLeft(
          find.byKey(SelectMeetingBottomSheetKeys.meetingFor(meeting.id)),
        )
        .dy;

    expect(topOf(firstMeeting), lessThan(topOf(secondCurrentMeeting)));
  });

  testWidgets('only the card of the current meeting is outlined', (
    tester,
  ) async {
    const currentMeeting = Meeting(
      id: 'current-meeting',
      name: 'مدارس الأحد',
      audience: MeetingAudience.onlyPersons,
      isArchived: false,
    );
    const otherMeeting = Meeting(
      id: 'other-meeting',
      name: 'اجتماع الخدام',
      audience: MeetingAudience.onlyServants,
      isArchived: false,
    );
    await openSelector(
      tester,
      meetings: [otherMeeting, currentMeeting],
      currentMeeting: currentMeeting,
    );

    BorderSide outlineOf(Meeting meeting) {
      final cardSurface = tester.widget<Material>(
        inCardOf(meeting, find.byType(Material)).first,
      );

      return switch (cardSurface.shape) {
        OutlinedBorder(:final side) => side,
        final shape => fail('${meeting.name} has no outline but $shape'),
      };
    }

    expect(outlineOf(currentMeeting).width, 2);
    expect(outlineOf(currentMeeting).style, BorderStyle.solid);
    expect(outlineOf(otherMeeting), BorderSide.none);
  });
}
