import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/attendance_grouped_roster.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timeago/timeago.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_history_dao.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../support/record_attendance_fixture.dart';

abstract final class _ServantSectionsScreen {
  static MeetingRosterEntry makeRosterEntry(
    String name, {
    required bool asServant,
    List<StudyYear> serves = const [],
  }) => MeetingRosterEntry(
    asServant: asServant,
    person: Person(id: name, name: name),
    attendanceRecord: null,
    personAttendanceAnalysis: null,
    servedStudyYears: serves,
  );

  static Finder findRow(
    AttendanceRosterSectionKey section,
    MeetingRosterEntry entry,
  ) => find.descendant(
    of: find.byKey(AttendanceGroupedRosterKeys.sectionFor(section)),
    matching: find.byKey(
      AttendancePersonCardKeys.entry(
        entry.person.id,
        asServant: entry.asServant,
      ),
    ),
  );

  static Finder findServedStudyYears(Finder row) => find.descendant(
    of: row,
    matching: find.byKey(AttendancePersonCardKeys.severalServedStudyYears),
  );

  static Future<void> openRosterOf(
    WidgetTester tester,
    RecordAttendanceFixture fixture,
    MeetingAudience audience,
    List<MeetingRosterEntry> roster,
  ) async {
    fixture
      ..meeting = RecordAttendanceFixture.makeMeeting(audience: audience)
      ..rosterPersons = roster;
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        locale: const Locale('ar', 'EG'),
        supportedLocales: const [Locale('ar', 'EG')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemingService.getDefault(
          isDarkOverride: false,
          greatFeastThemeOverride: false,
        ),
        home: RecordAttendanceScreen(meeting: fixture.meeting),
      ),
    );
    fixture.attendanceController.add(const []);
    await tester.pumpAndSettle();
  }

  static Future<void> searchFor(WidgetTester tester, String query) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(AttendanceSearchBar),
        matching: find.byType(TextField),
      ),
      query,
    );
    await tester.pump(RecordAttendanceCubit.searchDebounce);
    await tester.pumpAndSettle();
  }
}

void main() {
  final third = StudyYear(order: 3, name: 'ثالثة ابتدائي');
  final fourth = StudyYear(order: 4, name: 'رابعة ابتدائي');
  const wholeServiceKey = (ofServants: true, studyYear: null);
  final thirdKey = (ofServants: true, studyYear: third.order);
  final fourthKey = (ofServants: true, studyYear: fourth.order);

  late RecordAttendanceFixture f;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    setLocaleMessages('ar', ArMessages());
    registerFallbackValue(RecordAttendanceFixture.makeMeeting());
    registerFallbackValue(Person(id: 'person', name: 'person'));
    registerFallbackValue(
      MeetingAnalysisSubject(RecordAttendanceFixture.makeMeeting()),
    );
    registerFallbackValue(
      DateTimeRange(start: DateTime(2026), end: DateTime(2026)),
    );
  });

  setUp(() {
    f = RecordAttendanceFixture()
      ..user = RecordAttendanceFixture.userWithBothRecordRights();
    addTearDown(f.dispose);

    final history = MockHistoryDAO();
    when(
      () => history.streamDayKodas(day: any(named: 'day')),
    ).thenAnswer((_) => Stream.value(const []));
    final database = MockDatabaseService();
    when(() => database.meetings).thenReturn(f.dao);
    when(() => database.history).thenReturn(history);
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);

    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(f.authBloc),
      databaseServiceProvider.overrideWithValue(database),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
  });

  tearDown(defaultTearDown);

  testWidgets('a servant of two study years is listed under both, and each '
      'row says that they serve another', (tester) async {
    final marina = _ServantSectionsScreen.makeRosterEntry(
      'مارينا',
      asServant: true,
      serves: [third, fourth],
    );
    final petra = _ServantSectionsScreen.makeRosterEntry(
      'بيترا',
      asServant: true,
      serves: [third],
    );

    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyServants,
      [
        marina,
        petra,
      ],
    );

    expect(
      tester.textIn(
        _ServantSectionsScreen.findServedStudyYears(
          _ServantSectionsScreen.findRow(thirdKey, marina),
        ),
      ),
      'أيضًا في ${fourth.name}',
    );
    expect(
      tester.textIn(
        _ServantSectionsScreen.findServedStudyYears(
          _ServantSectionsScreen.findRow(fourthKey, marina),
        ),
      ),
      'أيضًا في ${third.name}',
    );
    expect(
      _ServantSectionsScreen.findServedStudyYears(
        _ServantSectionsScreen.findRow(thirdKey, petra),
      ),
      findsNothing,
    );
  });

  testWidgets('with larger text the other study year is read out instead of '
      'drawn, and the row keeps its height', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final marina = _ServantSectionsScreen.makeRosterEntry(
      'مارينا',
      asServant: true,
      serves: [third, fourth],
    );

    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyServants,
      [marina],
    );

    expect(
      find.byKey(AttendancePersonCardKeys.severalServedStudyYears),
      findsNothing,
    );
    expect(
      find.semantics.byLabel(
        RegExp('${marina.severalServedStudyYearsLabel(listedUnder: third)}'),
      ),
      findsOne,
    );
    expect(
      tester.getSize(_ServantSectionsScreen.findRow(thirdKey, marina)).height,
      AttendancePersonCard.kCardExtent,
    );
    semantics.dispose();
  });

  testWidgets('the servants of the whole service can be '
      'collapsed', (tester) async {
    final abanoub = _ServantSectionsScreen.makeRosterEntry(
      'أبانوب',
      asServant: true,
    );
    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyServants,
      [abanoub],
    );
    expect(_ServantSectionsScreen.findRow(wholeServiceKey, abanoub), findsOne);

    await tester.tap(
      find.byKey(AttendanceGroupedRosterKeys.headerFor(wholeServiceKey)),
    );
    await tester.pumpAndSettle();

    expect(
      _ServantSectionsScreen.findRow(wholeServiceKey, abanoub),
      findsNothing,
    );
  });

  testWidgets('the persons without a study year can be '
      'collapsed', (tester) async {
    const noStudyYearKey = (ofServants: false, studyYear: null);
    final mina = _ServantSectionsScreen.makeRosterEntry(
      'مينا',
      asServant: false,
    );
    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyPersons,
      [mina],
    );
    expect(_ServantSectionsScreen.findRow(noStudyYearKey, mina), findsOne);

    await tester.tap(
      find.byKey(AttendanceGroupedRosterKeys.headerFor(noStudyYearKey)),
    );
    await tester.pumpAndSettle();

    expect(_ServantSectionsScreen.findRow(noStudyYearKey, mina), findsNothing);
  });

  testWidgets('marking a servant under one study year checks their row under '
      'the other', (tester) async {
    final marina = _ServantSectionsScreen.makeRosterEntry(
      'مارينا',
      asServant: true,
      serves: [third, fourth],
    );
    f.markAttendanceRecord = AttendanceRecord(
      id: 'record',
      meetingId: RecordAttendanceFixture.meetingId,
      personId: marina.person.id,
      datetime: DateTime(2026, 7, 2, 10),
      asServant: true,
    );
    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyServants,
      [marina],
    );

    await tester.tap(_ServantSectionsScreen.findRow(thirdKey, marina));
    await tester.pumpAndSettle();

    for (final section in [thirdKey, fourthKey]) {
      expect(
        tester
            .widget<AttendanceLabelledToggle>(
              find.descendant(
                of: _ServantSectionsScreen.findRow(section, marina),
                matching: find.byKey(AttendancePersonCardKeys.attendanceToggle),
              ),
            )
            .selected,
        isTrue,
      );
    }
  });

  testWidgets('another page opens over a servant listed under two study '
      'years', (tester) async {
    final marina = _ServantSectionsScreen.makeRosterEntry(
      'مارينا',
      asServant: true,
      serves: [third, fourth],
    );
    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyServants,
      [marina],
    );
    expect(_ServantSectionsScreen.findRow(thirdKey, marina), findsOne);
    expect(_ServantSectionsScreen.findRow(fourthKey, marina), findsOne);

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a search shows a servant whose first study year was '
      'collapsed', (tester) async {
    final marina = _ServantSectionsScreen.makeRosterEntry(
      'مارينا',
      asServant: true,
      serves: [third, fourth],
    );
    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyServants,
      [marina],
    );
    await tester.tap(
      find.byKey(AttendanceGroupedRosterKeys.headerFor(thirdKey)),
    );
    await tester.pumpAndSettle();
    expect(_ServantSectionsScreen.findRow(thirdKey, marina), findsNothing);

    await _ServantSectionsScreen.searchFor(tester, 'مار');

    expect(_ServantSectionsScreen.findRow(thirdKey, marina), findsOne);
  });

  testWidgets('the photo of a servant of two study years flies to the next '
      'page from the one row a search shows', (tester) async {
    const nextPagePhotoSize = Size.square(300);
    final marina = _ServantSectionsScreen.makeRosterEntry(
      'مارينا',
      asServant: true,
      serves: [third, fourth],
    );
    await _ServantSectionsScreen.openRosterOf(
      tester,
      f,
      MeetingAudience.onlyServants,
      [marina],
    );
    await _ServantSectionsScreen.searchFor(tester, 'مار');
    final photo = tester.widget<Hero>(
      find.descendant(
        of: _ServantSectionsScreen.findRow(thirdKey, marina),
        matching: find.byType(Hero),
      ),
    );

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => Align(
              child: Hero(
                tag: photo.tag,
                child: SizedBox.fromSize(
                  key: _NextPageKeys.photo,
                  size: nextPagePhotoSize,
                ),
              ),
            ),
          ),
        );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      tester.getSize(find.byKey(_NextPageKeys.photo)),
      isNot(nextPagePhotoSize),
    );
  });
}

abstract final class _NextPageKeys extends WidgetKeys {
  static const Key photo = ValueKey((_NextPageKeys, #photo));
}
