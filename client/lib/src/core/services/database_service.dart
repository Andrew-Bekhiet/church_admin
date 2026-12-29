import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/db_vars_transformer.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/areas_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/data_checks_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_sync_status_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/history_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/home/home_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/invitations_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/screen_capture_attempts_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/stores_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/streets_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/user_permissions_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/user_preferences_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/database/gql_parser.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_query_parser.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/church.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/college.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/father.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/hobby.dart';
import 'package:church_admin/src/features/data_entry/domain/models/job.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_state.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:church_admin/src/features/data_entry/domain/models/qualification.dart';
import 'package:church_admin/src/features/data_entry/domain/models/school.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/shammas_level.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/tag.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';

class DatabaseService {
  static DatabaseService get I =>
      globalProviderContainer.read(databaseServiceProvider);

  final DBGraphQLClient graphQLClient;
  final GQLParser parser;
  final DBVarsTransformer varsTransformer;
  final AdvancedQueryParser advancedQueryParser;

  late final home = HomeDAO(db: this);

  late final areas = AreasDAO(db: this);
  late final streets = StreetsDAO(db: this);
  late final families = FamiliesDAO(db: this);
  late final stores = StoresDAO(db: this);

  late final persons = PersonsDAO(db: this);

  late final services = ServicesDAO(db: this);
  late final classes = ClassesDAO(db: this);
  late final groups = GroupsDAO(db: this);

  late final users = UsersDAO(db: this);
  late final userPermissions = UserPermissionsDAO(db: this);
  late final invitations = InvitationsDAO(db: this);
  late final userPreferences = UserPreferencesDAO(db: this);
  late final dataChecks = DataChecksDAO(db: this);
  late final fingerprintIds = FingerprintIdsDAO(db: this);
  late final fingerprintSyncStatus = FingerprintSyncStatusDAO(db: this);
  late final screenCaptureAttempts = ScreenCaptureAttemptsDAO(db: this);

  late final metadata = MetadataDAO(db: this);

  late final history = HistoryDAO(db: this);

  late final meetings = MeetingsDAO(db: this);

  late final Map<Type, DAOBase> daosByType = {
    Area: areas,
    Street: streets,
    Family: families,
    Store: stores,
    Service: services,
    Class: classes,
    Group: groups,
    User: users,
    Person: persons,
    Meeting: meetings,
    Church: metadata.churches,
    College: metadata.colleges,
    District: metadata.districts,
    Father: metadata.fathers,
    Hobby: metadata.hobbies,
    Job: metadata.jobs,
    PersonState: metadata.personStates,
    PersonType: metadata.personTypes,
    Qualification: metadata.qualifications,
    School: metadata.schools,
    ShammasLevel: metadata.shammasLevels,
    StudyYear: metadata.studyYears,
    Tag: metadata.tags,
  };

  DatabaseService(
    this.graphQLClient, {
    this.parser = const GQLParser(),
    this.varsTransformer = const DBVarsTransformer(),
    this.advancedQueryParser = const AdvancedQueryParser(),
  });
}
