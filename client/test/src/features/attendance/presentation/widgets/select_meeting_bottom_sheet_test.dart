import 'package:church_admin/church_admin.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../contrast_ratio.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_meetings_dao.dart';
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
      meetingsDAO.streamAllByServiceStudyYearAndGender,
    ).thenAnswer((_) => Stream.value(meetings));

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemingService.getDefault(
          isDarkOverride: isDark,
          greatFeastThemeOverride: false,
        ),
        home: Scaffold(
          body: SelectMeetingBottomSheet(currentMeeting: currentMeeting),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inCardOf(Meeting meeting, Finder matching) => find.descendant(
    of: find.byKey(SelectMeetingBottomSheetKeys.meeting(meeting.id)),
    matching: matching,
  );

  Color? cardColorOf(WidgetTester tester, Meeting meeting) =>
      tester.widget<Card>(inCardOf(meeting, find.byType(Card))).color;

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
        inCardOf(meeting, find.byType(MeetingColorStripe)),
        paints..path(color: meeting.color),
      );
    }
  });

  for (final isDark in [false, true]) {
    final themeName = isDark ? 'dark' : 'light';

    testWidgets(
      'in the $themeName theme, the second line and check of the current '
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

        Color drawnColorOf(Finder finder) => tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: finder,
                matching: find.byType(RichText),
                matchRoot: true,
              ),
            )
            .text
            .style!
            .color!;

        final cardColor = cardColorOf(tester, meeting)!;
        final secondLine = inCardOf(
          meeting,
          find.byKey(MeetingListTileKeys.secondLine),
        );
        final check = inCardOf(
          meeting,
          find.byKey(MeetingListTileKeys.selectedCheck),
        );

        expect(
          drawnColorOf(secondLine).contrastAgainst(cardColor),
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
          find.byKey(SelectMeetingBottomSheetKeys.meeting(meeting.id)),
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

      return (cardSurface.shape! as OutlinedBorder).side;
    }

    expect(outlineOf(currentMeeting).width, 2);
    expect(outlineOf(currentMeeting).style, BorderStyle.solid);
    expect(outlineOf(otherMeeting), BorderSide.none);
  });
}
