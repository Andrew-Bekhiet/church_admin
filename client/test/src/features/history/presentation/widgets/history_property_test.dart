import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/data_entry/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart_ext/single.dart';
import 'package:timeago/timeago.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import 'history_property_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<PaginatableStreamBase>(),
  MockSpec<ViewableObjectService>(),
  MockSpec<ImageUrlCacheService>(),
])
void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    setLocaleMessages('ar', ArMessages());
  });

  setUp(_setUp);
  tearDown(resetGlobalProviderContainer);

  testWidgets(
    'HistoryProperty => getHistoryStream',
    (tester) async {
      await withClock(Clock.fixed(DateTime(2050)), () async {
        final lastRecordedByInfo = LastRecordedByInfo(
          time: clock.now(),
          recordedBy: 'id',
          user: const User(
            uid: 'id',
            name: 'user',
            email: 'email',
          ),
        );

        final historyProperty = HistoryProperty<LastRecordedByInfo>(
          name: 'name',
          value: clock.now(),
          getHistoryListController: () {
            final mock = MockPaginatableStreamBase<LastRecordedByInfo>();

            when(
              mock.listen(
                captureAny,
                onDone: captureAnyNamed('onDone'),
                onError: captureAnyNamed('onError'),
                cancelOnError: captureAnyNamed('cancelOnError'),
              ),
            ).thenAnswer(
              (i) => BehaviorSubject.seeded([lastRecordedByInfo]).listen(
                i.positionalArguments.first,
                onDone: i.namedArguments[#onDone],
                onError: i.namedArguments[#onError],
                cancelOnError: i.namedArguments[#cancelOnError],
              ),
            );

            when(mock.hasMore).thenReturn(false);
            when(mock.pageSize).thenReturn(1);
            when(
              mock.onLoadingChanged,
            ).thenAnswer((_) => BehaviorSubject.seeded(false));

            return ViewableObjectListController(objectsPaginatableStream: mock);
          },
          onRecordNow: () {},
        );

        await tester.pumpWidget(
          MaterialUiTestApp(
            child: Scaffold(
              body: historyProperty,
            ),
          ),
        );

        await tester.tap(
          find.byType(HistoryProperty<LastRecordedByInfo>),
        );

        await tester.pumpAndSettle();

        expect(find.byType(Dialog, skipOffstage: false), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.bySubtype<ViewableObjectList<LastRecordedByInfo>>(),
          ),
          findsOneWidget,
        );
        expect(
          tester.textIn(
            find.byKey(
              ViewableObjectWidgetKeys.titleFor(lastRecordedByInfo.user!.id),
            ),
          ),
          lastRecordedByInfo.user!.name,
        );
        expect(
          tester.textIn(
            find.byKey(
              HistoryPropertyKeys.recordedAtFor(lastRecordedByInfo.id),
            ),
          ),
          historyProperty.dateFormat.format(lastRecordedByInfo.time),
        );

        tester.firstState<NavigatorState>(find.byType(Navigator)).pop();
      });
    },
  );
}

void _setUp() {
  final overrides = [
    _setUpViewableObjectService(),
    _setUpMockImageUrlService(),
  ];

  initGlobalProviderContainer(overrides);
}

Override _setUpViewableObjectService() {
  provideDummy<IconData>(Symbols.person);

  final viewableObjectService = MockViewableObjectService();

  when(
    viewableObjectService.getDefaultIconFor<Person>(any),
  ).thenReturn(Symbols.person);

  return viewableObjectServiceProvider.overrideWithValue(viewableObjectService);
}

Override _setUpMockImageUrlService() {
  return imageUrlCacheServiceProvider.overrideWithValue(
    MockImageUrlCacheService(),
  );
}
