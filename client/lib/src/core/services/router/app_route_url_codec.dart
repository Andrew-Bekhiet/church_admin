import 'dart:async';

import 'package:church_admin/src/core/domain/entity/id.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/route_not_found_exception.dart';
import 'package:church_admin/src/features/families/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/class_edit/class_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/group_edit/group_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/service_edit/service_edit_intent.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/area_edit/area_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/store_edit/store_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/street_edit/street_edit_intent.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:flutter/foundation.dart';
import 'package:kaisel/kaisel.dart';

class AppRouteUrlCodec extends KaiselStackCodec<AppRoute> {
  final FeatureFlagsRepository _featureFlags;
  final LoggingService _loggingService;

  const AppRouteUrlCodec({
    required this._featureFlags,
    required this._loggingService,
  });

  @override
  Uri encode(List<AppRoute> stack) {
    final screen = stack.last;

    return switch (screen) {
      ViewPersonRoute(:final id) ||
      ViewAreaRoute(:final id) ||
      ViewServiceRoute(:final id) ||
      ViewGroupRoute(:final id) ||
      ViewClassRoute(:final id) ||
      ViewFamilyRoute(:final id) ||
      ViewStreetRoute(:final id) ||
      ViewStoreRoute(:final id) ||
      ViewMeetingRoute(:final id) ||
      ViewUserRoute(uid: final id) ||
      EditPersonRoute(intent: UpdatePerson(person: ID(:final id))) ||
      EditAreaRoute(intent: UpdateArea(area: ID(:final id))) ||
      EditServiceRoute(intent: UpdateService(service: ID(:final id))) ||
      EditGroupRoute(intent: UpdateGroup(group: ID(:final id))) ||
      EditClassRoute(intent: UpdateClass(class$: ID(:final id))) ||
      EditFamilyRoute(intent: UpdateFamily(family: ID(:final id))) ||
      EditStreetRoute(intent: UpdateStreet(street: ID(:final id))) ||
      EditStoreRoute(intent: UpdateStore(store: ID(:final id))) ||
      EditMeetingRoute(intent: UpdateMeeting(meeting: ID(:final id))) ||
      EditUserRoute(intent: UpdateUser(user: User(uid: final id))) ||
      PersonAnalysisRoute(person: ID(:final id)) ||
      UserAnalysisRoute(user: User(uid: final id)) => Uri(
        path: screen.path,
        queryParameters: {'id': id},
      ),
      BiometricsAuthRoute(next: final next?) => Uri(
        path: screen.path,
        queryParameters: {
          'next': encode([next]).toString(),
        },
      ),
      NotFoundRoute(:final address) => address,
      HomeScreenRoute() ||
      HomeScreenWebRoute() ||
      LoginRoute() ||
      ForgotPasswordRoute() ||
      EmailVerificationRoute() ||
      UnapprovedUserRoute() ||
      UpdateUserSpiritDataRoute() ||
      BiometricsAuthRoute() ||
      ForceUpdateRoute() ||
      UnderMaintenanceRoute() ||
      OutdatedFeatureRoute() ||
      DownloadAppRoute() ||
      SettingsRoute() ||
      VisitsMapRoute() ||
      MyAccountRoute() ||
      ManageUsersRoute() ||
      ExportEntitiesSelectionRoute() ||
      AdvancedSearchRoute() ||
      MeetingsAnalysisRoute() ||
      RecordAttendanceRoute() ||
      AttendanceExportRoute() ||
      ServantNotebookRoute() ||
      OwnAnswersRoute() ||
      ServantAccountRoute() ||
      ServantClassRoute() ||
      ServantMemberRoute() ||
      ServantMemberLookupRoute() ||
      ServantOwnMedalsRoute() ||
      ServantOwnRuleRoute() ||
      OwnItemsRoute() ||
      ServantRequestsRoute() ||
      ServantLibraryRoute() ||
      CohortAnswersRoute() ||
      CohortRulesRoute() ||
      PersonAnswersRoute() ||
      GroupRuleEditorRoute() ||
      GroupRuleRoute() ||
      ServantMemberRuleRoute() ||
      ServantMemberMedalsRoute() ||
      ServantLeaderboardRoute() ||
      StandingQuestionsRoute() ||
      AnswerQuestionRoute() ||
      EditPersonRoute() ||
      EditAreaRoute() ||
      EditServiceRoute() ||
      EditGroupRoute() ||
      EditClassRoute() ||
      EditFamilyRoute() ||
      EditStreetRoute() ||
      EditStoreRoute() ||
      EditMeetingRoute() ||
      EditUserRoute() => Uri(path: screen.path),
    };
  }

  @override
  List<AppRoute> decode(Uri uri) {
    try {
      return (_maybeScreenAt(uri) ?? _reportNotFound(uri)).breadcrumbs;
    } on FormatException {
      return _reportNotFound(uri).breadcrumbs;
    }
  }

  AppRoute? _maybeScreenAt(Uri uri) {
    final params = uri.queryParameters;

    return switch ((uri.path, params['id'])) {
      (HomeScreenRoute.routePath, _) => AppRoute.home,
      (LoginRoute.routePath, _) => const LoginRoute(),
      (ForgotPasswordRoute.routePath, _) => const ForgotPasswordRoute(),
      (EmailVerificationRoute.routePath, _) => const EmailVerificationRoute(),
      (UnapprovedUserRoute.routePath, _) => const UnapprovedUserRoute(),
      (ForceUpdateRoute.routePath, _) => const ForceUpdateRoute(),
      (UnderMaintenanceRoute.routePath, _) => const UnderMaintenanceRoute(),
      (OutdatedFeatureRoute.routePath, _) => const OutdatedFeatureRoute(),
      (DownloadAppRoute.routePath, _) => const DownloadAppRoute(),
      (SettingsRoute.routePath, _) => const SettingsRoute(),
      (VisitsMapRoute.routePath, _) => const VisitsMapRoute(),
      (MyAccountRoute.routePath, _) => const MyAccountRoute(),
      (ManageUsersRoute.routePath, _) => const ManageUsersRoute(),
      (ExportEntitiesSelectionRoute.routePath, _) =>
        const ExportEntitiesSelectionRoute(),
      (AdvancedSearchRoute.routePath, _) => const AdvancedSearchRoute(),
      (ServantNotebookRoute.routePath, _) => const ServantNotebookRoute(),
      (ServantAccountRoute.routePath, _) => const ServantAccountRoute(),
      // Their profile comes with the session, not the address: reopen the
      // notebook they belong to.
      (
        ServantOwnMedalsRoute.routePath ||
            ServantOwnRuleRoute.routePath ||
            OwnAnswersRoute.routePath,
        _,
      ) =>
        const ServantNotebookRoute(),
      (ServantRequestsRoute.routePath, _) => const ServantRequestsRoute(),
      (ServantLibraryRoute.routePath, _) => const ServantLibraryRoute(),
      // «فصلي» opens only from the home card, which is «قريبا» while the
      // class follow-up is off.
      (ServantClassRoute.routePath, _)
          when _featureFlags.enableSpiritualNotebookSupervision =>
        const ServantClassRoute(),
      (ServantClassRoute.routePath, _) => AppRoute.home,
      (UpdateUserSpiritDataRoute.routePath, _) =>
        const UpdateUserSpiritDataRoute(),
      (BiometricsAuthRoute.routePath, _) => BiometricsAuthRoute(
        next: switch (params['next']) {
          final nextAddress? => _maybeScreenToUnlock(Uri.parse(nextAddress)),
          null => null,
        },
      ),
      (
        ViewPersonRoute.routePath ||
            EditPersonRoute.routePath ||
            PersonAnalysisRoute.routePath,
        final id?,
      ) =>
        ViewPersonRoute(id: id),
      (ViewAreaRoute.routePath || EditAreaRoute.routePath, final id?) =>
        ViewAreaRoute(id: id),
      (ViewServiceRoute.routePath || EditServiceRoute.routePath, final id?) =>
        ViewServiceRoute(id: id),
      (ViewGroupRoute.routePath || EditGroupRoute.routePath, final id?) =>
        ViewGroupRoute(id: id),
      (ViewClassRoute.routePath || EditClassRoute.routePath, final id?) =>
        ViewClassRoute(id: id),
      (ViewFamilyRoute.routePath || EditFamilyRoute.routePath, final id?) =>
        ViewFamilyRoute(id: id),
      (ViewStreetRoute.routePath || EditStreetRoute.routePath, final id?) =>
        ViewStreetRoute(id: id),
      (ViewStoreRoute.routePath || EditStoreRoute.routePath, final id?) =>
        ViewStoreRoute(id: id),
      (ViewMeetingRoute.routePath || EditMeetingRoute.routePath, final id?) =>
        ViewMeetingRoute(id: id),
      (
        ViewUserRoute.routePath ||
            EditUserRoute.routePath ||
            UserAnalysisRoute.routePath,
        final id?,
      ) =>
        ViewUserRoute(uid: id),
      (EditPersonRoute.routePath, null) => const EditPersonRoute(),
      (EditAreaRoute.routePath, null) => const EditAreaRoute(),
      (EditServiceRoute.routePath, null) => const EditServiceRoute(),
      (EditGroupRoute.routePath, null) => const EditGroupRoute(),
      (EditClassRoute.routePath, null) => const EditClassRoute(),
      (EditFamilyRoute.routePath, null) => const EditFamilyRoute(),
      (EditStreetRoute.routePath, null) => const EditStreetRoute(),
      (EditStoreRoute.routePath, null) => const EditStoreRoute(),
      (EditUserRoute.routePath, null) => const EditUserRoute(
        intent: CreateUser(),
      ),
      (
        PersonAnalysisRoute.routePath ||
            UserAnalysisRoute.routePath ||
            MeetingsAnalysisRoute.routePath ||
            RecordAttendanceRoute.routePath ||
            EditMeetingRoute.routePath ||
            AttendanceExportRoute.routePath ||
            ServantMemberRoute.routePath ||
            ServantMemberLookupRoute.routePath ||
            CohortAnswersRoute.routePath ||
            CohortRulesRoute.routePath ||
            PersonAnswersRoute.routePath ||
            GroupRuleEditorRoute.routePath ||
            GroupRuleRoute.routePath ||
            ServantMemberRuleRoute.routePath ||
            ServantMemberMedalsRoute.routePath ||
            ServantLeaderboardRoute.routePath ||
            StandingQuestionsRoute.routePath ||
            AnswerQuestionRoute.routePath ||
            OwnItemsRoute.routePath,
        _,
      ) =>
        AppRoute.home,
      _ => null,
    };
  }

  AppRoute? _maybeScreenToUnlock(Uri address) =>
      address.path == BiometricsAuthRoute.routePath
      ? null
      : _maybeScreenAt(address);

  NotFoundRoute _reportNotFound(Uri uri) {
    if (kReleaseMode) {
      unawaited(
        _loggingService.error(LogRecord(error: RouteNotFoundException(uri))),
      );
    }

    return NotFoundRoute(uri);
  }
}
