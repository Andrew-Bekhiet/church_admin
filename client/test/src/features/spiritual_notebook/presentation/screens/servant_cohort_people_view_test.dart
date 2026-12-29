import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/data_entry/domain/models/i_image.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_cohort_people_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockPersonsDAO extends Mock implements PersonsDAO {}

/// «المخدومين»: Church Admin's own people of the cohort's class, service or
/// group.
void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const servantsCohort = CoreCohort(
    id: 'servants-1',
    ref: 'svc:service-1:servants',
    name: 'خدام ابتدائي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );
  const classWithoutList = CoreCohort(
    id: 'cohort-x',
    ref: 'class-4a',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  final inClass = [
    Person(id: 'person-1', name: 'مينا عادل'),
    Person(id: 'person-2', name: 'ماركو مينا'),
  ];

  setUpAll(() {
    registerFallbackValue(Person(id: '', name: ''));
  });

  setUp(() {
    final persons = MockPersonsDAO();
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(persons);
    when(
      () => persons.streamAll(
        where: any(named: 'where'),
        orderBy: any(named: 'orderBy'),
      ),
    ).thenAnswer((invocation) {
      final where = invocation.namedArguments[#where] as Stream<List<Filter>>;

      return PaginatableStream<Person, Object?>.simple(
        factory: (_) => Rx.concat([
          where
              .take(1)
              .map(
                (filters) => PaginatableStreamResponse<Person>(
                  data: filters.any((filter) => filter.value == 'class-1')
                      ? inClass
                      : const [],
                ),
              ),
          NeverStream<PaginatableStreamResponse<Person>>(),
        ]),
      );
    });
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);
    initGlobalProviderContainer([
      databaseServiceProvider.overrideWithValue(database),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  (String, String) noPeopleTextOf(WidgetTester tester) {
    final noPeople = tester.widget<CoreStatusView>(
      find.byKey(ServantCohortPeopleViewKeys.noPeople),
    );

    return (noPeople.title, noPeople.subtitle);
  }

  testWidgets("a class lists Church Admin's people of that class", (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantCohortPeopleView(cohort: classCohort),
    );
    await tester.pumpAndSettle();

    expect(
      find.byType(ViewableObjectListItem<Person>),
      findsNWidgets(inClass.length),
    );
  });

  testWidgets('a servants cohort has no people list', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantCohortPeopleView(cohort: servantsCohort),
    );

    expect(find.byKey(ServantCohortPeopleViewKeys.noPeople), findsOneWidget);
  });

  testWidgets('a servants cohort sends him to «المتابعة» for its servants', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantCohortPeopleView(cohort: servantsCohort),
    );

    expect(noPeopleTextOf(tester), (
      'مفيش قايمة مخدومين هنا',
      'الخدام اللي بتتابعهم في «المتابعة».',
    ));
  });

  testWidgets('a class whose people Church Admin does not list says it has '
      'no members yet, not where the servants are', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantCohortPeopleView(cohort: classWithoutList),
    );

    expect(noPeopleTextOf(tester), (
      'مفيش مخدومين في الفصل ده لسه',
      'أول ما يتضافوا هيظهروا هنا.',
    ));
  });
}
