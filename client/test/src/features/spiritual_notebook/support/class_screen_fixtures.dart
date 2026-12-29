import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:dio/dio.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_image_url_cache_service.dart';
import '../../../fakes/mock_viewable_object_service.dart';
import 'fake_core_server.dart';

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

class MockPersonsDAO extends Mock implements PersonsDAO {}

class MockCoreSessionCubit extends MockCubit<CoreSessionState>
    implements CoreSessionCubit {}

/// What «فصلي» reads, over a [FakeCoreServer] or a given API.
abstract final class ClassScreenFixtures {
  static void overrideProviders({
    required SpiritualNotebookBootstrapCubit bootstrap,
    FakeCoreServer? server,
    CoreSupervisionApi? supervisionApi,
    required bool followUpOn,
    bool groupRulesOn = false,
    bool isQuestionsFlagOn = false,
    CoreQuestionsApi? questionsApi,
  }) {
    final resolver = MockPersonDirectoryResolver();
    when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
    final persons = MockPersonsDAO();
    when(
      () => persons.streamAll(
        where: any(named: 'where'),
        orderBy: any(named: 'orderBy'),
      ),
    ).thenAnswer(
      (_) => PaginatableStream<Person, Object?>.simple(
        factory: (_) => Stream.value(
          const PaginatableStreamResponse<Person>(data: []),
        ),
      ),
    );
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(persons);
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);
    final session = MockCoreSessionCubit();
    when(session.ensureSession).thenAnswer((_) async {});
    whenListen(
      session,
      const Stream<CoreSessionState>.empty(),
      initialState: CoreSessionReady(
        tokens: CoreSessionTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
          expiresAt: DateTime.utc(2026, 12, 7, 12),
          accountId: 'account-1',
          firebaseUid: 'uid-servant-a',
        ),
      ),
    );
    final coreServer = CoreHttpClient(
      dio: Dio()..httpClientAdapter = server ?? FakeCoreServer(),
      config: CoreApiConfig(baseUri: Uri.parse('https://core.example.test')),
    );
    initGlobalProviderContainer([
      coreSupervisionApiProvider.overrideWithValue(
        supervisionApi ?? CoreSupervisionApi(http: coreServer),
      ),
      personDirectoryResolverProvider.overrideWithValue(resolver),
      coreSessionCubitProvider.overrideWithValue(session),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: followUpOn,
          enableSpiritualNotebookGroupRules: groupRulesOn,
          enableSpiritualNotebookRuleQuestions: isQuestionsFlagOn,
        ),
      ),
      coreQuestionsApiProvider.overrideWithValue(
        questionsApi ?? CoreQuestionsApi(http: coreServer),
      ),
      authBlocProvider.overrideWithValue(MockAuthBloc()),
      databaseServiceProvider.overrideWithValue(database),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]);
  }
}
