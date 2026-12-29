import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_candidate.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_written.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

/// The classes and requests the «الطلبات» tests share.
abstract final class ServantRequestsFixtures {
  static const firstClass = CoreCohort(
    id: 'class-a',
    ref: 'cls:class-a',
    name: 'أولى إعدادي بنين',
    kind: CoreCohortKind.classCohort,
    parentRef: 'svc:service-1',
    deleted: false,
  );
  static const secondClass = CoreCohort(
    id: 'class-b',
    ref: 'cls:class-b',
    name: 'تانية إعدادي بنات',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  static const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'خدمة إعدادي',
    kind: CoreCohortKind.service,
    deleted: false,
  );

  /// Linked already; approve-all confirms it.
  static const provisionalLink = LinkRequest(
    id: 'link-1',
    state: LinkRequestState.provisional,
    tier: LinkRequestTier.high,
    twin: false,
    source: LinkRequestSource.join,
    typedName: 'ماركو مينا',
    held: [],
  );

  /// Waits for the servant to link him to the person suggested.
  static const pendingLink = LinkRequest(
    id: 'link-2',
    state: LinkRequestState.pending,
    tier: LinkRequestTier.medium,
    twin: false,
    source: LinkRequestSource.join,
    typedName: 'مريم جرجس',
    held: [LinkRequestCandidate(personRef: '5513', name: 'مريم جرجس')],
  );

  /// In the class already, from its invite link, as a new profile the Core
  /// made for him.
  static const joinedLink = LinkRequest(
    id: 'link-joined',
    state: LinkRequestState.approved,
    tier: LinkRequestTier.weak,
    twin: false,
    source: LinkRequestSource.written,
    typedName: 'بيتر مينا عادل',
    held: [
      LinkRequestCandidate(
        personRef: '${ResolvedPersonInfo.corePersonPrefix}peter',
        name: 'بيتر مينا عادل',
      ),
    ],
    written: LinkRequestWritten(
      gender: 'male',
      studyYear: 12,
      phone: '+201015555666',
    ),
  );

  /// In the class already, from its invite link, as the person Church Admin
  /// holds there.
  static const joinedMatchedLink = LinkRequest(
    id: 'link-joined-matched',
    state: LinkRequestState.approved,
    tier: LinkRequestTier.high,
    twin: false,
    source: LinkRequestSource.written,
    typedName: 'كيرلس ماجد حنا',
    held: [LinkRequestCandidate(personRef: '5512', name: 'كيرلس ماجد حنا')],
    written: LinkRequestWritten(gender: 'male', studyYear: 11),
  );
  static const firstEdit = EditRequest(
    id: 'edit-1',
    personRef: 'person-1',
    displayName: 'كيرلس بولس',
    state: 'pending',
    changes: {EditRequestField.phone: '+201200000000'},
    current: {EditRequestField.phone: null},
  );
  static const secondEdit = EditRequest(
    id: 'edit-2',
    personRef: 'person-2',
    displayName: 'دميانة عادل',
    state: 'pending',
    changes: {EditRequestField.birthDate: '2012-05-01'},
    current: {EditRequestField.birthDate: '2012-05-02'},
  );

  /// Answers [cohort]'s waiting requests with [linkRequests] and
  /// [editRequests].
  static void stubRequestsIn(
    MockCoreSupervisionApi supervisionApi,
    CoreCohort cohort, {
    List<LinkRequest> linkRequests = const [],
    List<EditRequest> editRequests = const [],
  }) {
    when(
      () => supervisionApi.getLinkRequests(cohort.id),
    ).thenAnswer((_) async => linkRequests);
    when(
      () => supervisionApi.getEditRequests(cohort.id),
    ).thenAnswer((_) async => editRequests);
  }
}
