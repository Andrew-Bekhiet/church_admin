import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

void main() {
  const codec = AppRouteUrlCodec();
  final person = Person(id: 'person-id', name: 'مينا');
  const area = Area(id: 'area-id', name: 'منطقة');
  const meeting = Meeting(
    id: 'meeting-id',
    name: 'اجتماع',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );
  final home = AppRoute.home;

  List<AppRoute> reopen(AppRoute route) => codec.decode(codec.encode([route]));

  group('the address of a screen', () {
    test('is its path when the screen carries no data', () {
      expect(
        codec.encode([const SettingsRoute()]),
        Uri(path: SettingsRoute.routePath),
      );
    });

    test("carries only a record's id on the record's page", () {
      expect(
        codec.encode([ViewPersonRoute(id: person.id, person: person)]),
        Uri(
          path: ViewPersonRoute.routePath,
          queryParameters: {'id': person.id},
        ),
      );
    });

    test('carries only the id of the record being edited', () {
      expect(
        codec.encode([EditPersonRoute(intent: UpdatePerson(person: person))]),
        Uri(
          path: EditPersonRoute.routePath,
          queryParameters: {'id': person.id},
        ),
      );
    });

    test('carries no data for a blank create form', () {
      expect(
        codec.encode([const EditPersonRoute()]),
        Uri(path: EditPersonRoute.routePath),
      );
    });

    test('of the not-found page is the address that was not found', () {
      final address = Uri.parse('${ViewPersonRoute.routePath}?id=%FF');

      expect(codec.encode(codec.decode(address)), address);
    });

    test('is the top screen of the stack', () {
      expect(
        codec.encode([home, const SettingsRoute()]),
        Uri(path: SettingsRoute.routePath),
      );
    });
  });

  group('reopening the address of', () {
    test('a screen that carries no data restores it above home', () {
      expect(reopen(const SettingsRoute()), [home, const SettingsRoute()]);
    });

    test('«الطلبات» restores it above home', () {
      expect(reopen(const ServantRequestsRoute()), [
        home,
        const ServantRequestsRoute(),
      ]);
    });

    test('«المكتبة» restores it above home', () {
      expect(reopen(const ServantLibraryRoute()), [
        home,
        const ServantLibraryRoute(),
      ]);
    });

    test("a record's page restores that page above home", () {
      expect(reopen(ViewPersonRoute(id: person.id, person: person)), [
        home,
        ViewPersonRoute(id: person.id),
      ]);
    });

    test("a meeting's page restores that page above home", () {
      expect(reopen(ViewMeetingRoute(id: meeting.id, meeting: meeting)), [
        home,
        ViewMeetingRoute(id: meeting.id),
      ]);
    });

    test('an edited meeting opens the page of that meeting', () {
      expect(
        reopen(const EditMeetingRoute(intent: UpdateMeeting(meeting: meeting))),
        [home, ViewMeetingRoute(id: meeting.id)],
      );
    });

    test('a new meeting returns home, as the address does not name whose it '
        'is', () {
      const service = Service(id: 'service-id', name: 'خدمة');

      expect(
        reopen(
          const EditMeetingRoute(
            intent: CreateMeetingInService(service: service),
          ),
        ),
        [home],
      );
    });

    test('an edit screen opens the page of the record being edited', () {
      expect(reopen(const EditAreaRoute(intent: UpdateArea(area: area))), [
        home,
        ViewAreaRoute(id: area.id),
      ]);
    });

    test('a blank create form reopens a blank form', () {
      expect(reopen(const EditAreaRoute()), [home, const EditAreaRoute()]);
    });

    test("a person's analysis opens that person's page", () {
      expect(reopen(PersonAnalysisRoute(person: person)), [
        home,
        ViewPersonRoute(id: person.id),
      ]);
    });

    test('a screen whose data has no page of its own returns home', () {
      expect(reopen(const RecordAttendanceRoute(meeting: meeting)), [home]);
    });

    test("the servant's notebook restores it above home", () {
      expect(reopen(const ServantNotebookRoute()), [
        home,
        const ServantNotebookRoute(),
      ]);
    });

    test("the servant's notebook account restores it above home", () {
      expect(reopen(const ServantAccountRoute()), [
        home,
        const ServantAccountRoute(),
      ]);
    });

    for (final ownPage in const <AppRoute>[
      ServantOwnMedalsRoute(profileId: 'profile-1'),
      ServantOwnRuleRoute(profileId: 'profile-1', displayName: 'مينا'),
    ]) {
      test("the servant's ${ownPage.path} opens his notebook", () {
        expect(reopen(ownPage), [home, const ServantNotebookRoute()]);
      });
    }

    test("a notebook member's page returns home", () {
      final member = ResolvedPersonInfo.fromPerson(person);

      expect(reopen(ServantMemberLookupRoute(person: member)), [home]);
    });

    test("a class's rules return home, as the address does not name the "
        'class', () {
      const classCohort = CoreCohort(
        id: 'cohort-1',
        ref: 'cls:class-1',
        name: 'فصل رابعة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      );

      expect(reopen(const CohortRulesRoute(cohort: classCohort)), [home]);
    });

    test("a class's rule editor returns home, as the address does not name "
        'the class', () {
      const classCohort = CoreCohort(
        id: 'cohort-1',
        ref: 'cls:class-1',
        name: 'فصل رابعة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      );

      expect(
        reopen(const GroupRuleEditorRoute(cohort: classCohort, offered: [])),
        [home],
      );
    });

    group('«فصلي»', () {
      void installFollowUp({required bool isOn}) =>
          initGlobalProviderContainer([
            featureFlagsRepoProvider.overrideWithValue(
              FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: isOn),
            ),
          ]);

      tearDown(resetGlobalProviderContainer);

      test('restores it above home while follow-up is on', () {
        installFollowUp(isOn: true);

        expect(reopen(const ServantClassRoute()), [
          home,
          const ServantClassRoute(),
        ]);
      });

      test('returns home while follow-up is off', () {
        installFollowUp(isOn: false);

        expect(reopen(const ServantClassRoute()), [home]);
      });
    });

    test('local authentication keeps the screen it unlocks', () {
      const unlocking = BiometricsAuthRoute(next: ManageUsersRoute());

      expect(reopen(unlocking), [unlocking]);
    });

    test("local authentication keeps the unlocked screen's record", () {
      final unlocking = BiometricsAuthRoute(
        next: ViewPersonRoute(id: person.id),
      );

      expect(reopen(unlocking), [unlocking]);
    });
  });

  group('opening an address', () {
    test('that is unknown shows the not-found page above home', () {
      final address = Uri(path: '/no_such_page');

      expect(codec.decode(address), [home, NotFoundRoute(address)]);
    });

    test("of a record's page without its id shows the not-found page", () {
      final address = Uri(path: ViewPersonRoute.routePath);

      expect(codec.decode(address), [home, NotFoundRoute(address)]);
    });

    test('of local authentication for an unknown screen unlocks nothing', () {
      final address = Uri(
        path: BiometricsAuthRoute.routePath,
        queryParameters: {'next': '/no_such_page'},
      );

      expect(codec.decode(address), [const BiometricsAuthRoute()]);
    });

    test(
      'of local authentication that unlocks another lock screen unlocks nothing',
      () {
        final address = Uri(
          path: BiometricsAuthRoute.routePath,
          queryParameters: {
            'next': codec.encode([
              const BiometricsAuthRoute(next: ManageUsersRoute()),
            ]).toString(),
          },
        );

        expect(codec.decode(address), [const BiometricsAuthRoute()]);
      },
    );

    test('whose query is not valid UTF-8 shows the not-found page', () {
      final address = Uri.parse('${ViewPersonRoute.routePath}?id=%FF');

      expect(codec.decode(address), [home, NotFoundRoute(address)]);
    });
  });
}
