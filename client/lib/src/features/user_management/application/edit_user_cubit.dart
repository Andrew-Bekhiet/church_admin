import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/analytics/domain/models/attempt_outcome.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/invitations_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/user_permissions_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/invitation_choice.dart';
import 'package:church_admin/src/features/user_management/domain/mixed_service_scopes.dart';
import 'package:church_admin/src/features/user_management/domain/person_link.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:church_admin/src/features/user_management/domain/user_update.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

class EditUserCubit extends UserFormCubit {
  final User _userBeforeEditing;
  User _persistedUser;
  final UsersDAO _usersDao;
  final UserPermissionsDAO _permissionsDao;
  final InvitationsDAO _invitationsDao;
  final AuthBloc _authBloc;

  EditUserCubit({
    required User user,
    required this._usersDao,
    required this._permissionsDao,
    required this._invitationsDao,
    required this._authBloc,
    required super.analyticsService,
    required super.loggingService,
  }) : _userBeforeEditing = user,
       _persistedUser = user,
       super(UserDraft.fromUser(user));

  @override
  @protected
  List<Service> mixedServicesToCorrectIn(UserDraft draft) {
    final servicesMixedBefore = {
      for (final service
          in (_persistedUser.adminOn ?? const <AdminOnData>[])
              .servicesCoveredAsWholeAndByStudyYear)
        service.id,
    };

    return [
      for (final service
          in draft.adminOn
              .where(_callerManagesUsersOfContainerIn)
              .servicesCoveredAsWholeAndByStudyYear)
        if (!servicesMixedBefore.contains(service.id) ||
            draft.adminOn
                .where((scope) => scope.service?.id == service.id)
                .every(_callerScopesCover))
          service,
    ];
  }

  @override
  @protected
  Future<String> persist(UserDraft draft) async {
    final newPermissions = draft.permissions.validated();
    final newAdminOn = _restrictAdminOnToCallerScopes(draft.adminOn);

    await _permissionsDao.updateUserPermissions(
      userId: _persistedUser.uid,
      oldPermissions: _persistedUser.permissions,
      newPermissions: newPermissions,
      newAdminOn: newAdminOn,
      oldAdminOn: _persistedUser.adminOn ?? [],
    );
    _persistedUser = _persistedUser.copyWith(
      permissions: newPermissions,
      adminOn: newAdminOn,
    );

    final update = _buildUserUpdate(draft);

    if (update.hasChanges) {
      await _usersDao.updateUser(update);
      _persistedUser = _persistedUser.copyWith(
        name: draft.name,
        email: draft.email.isEmpty ? null : draft.email,
        person: switch (draft.person) {
          LinkExistingPerson(:final person) => person,
          NoPersonSelected() || CreateNewPerson() => null,
        },
      );
    }

    await _persistInvitation(draft);

    return _persistedUser.uid;
  }

  @override
  @protected
  UserSaveAttemptEvent saveEventOf(UserDraft draft, AttemptOutcome outcome) =>
      UserSave(
        _userBeforeEditing,
        outcome is AttemptSucceeded
            ? draft.copyWith(adminOn: _persistedUser.adminOn ?? [])
            : draft,
        outcome,
      );

  List<AdminOnData> _restrictAdminOnToCallerScopes(
    List<AdminOnData> newAdminOn,
  ) => [
    ...(_persistedUser.adminOn ?? []).whereNot(
      _callerManagesUsersOfContainerIn,
    ),
    ...newAdminOn.where(_callerManagesUsersOfContainerIn),
  ];

  bool _callerManagesUsersOfContainerIn(AdminOnData data) {
    final caller = _authBloc.currentUserData;
    if (caller?.permissions.manageAllUsers ?? false) return true;

    return (caller?.adminOn ?? []).any(
      (scope) =>
          (data.area != null &&
              scope.area?.id == data.area?.id &&
              (scope.areaAdminOnUsers ?? false)) ||
          (data.service != null &&
              scope.service?.id == data.service?.id &&
              (scope.serviceAdminOnUsers ?? false)) ||
          (data.group != null &&
              scope.group?.id == data.group?.id &&
              (scope.groupAdminOnUsers ?? false)),
    );
  }

  bool _callerScopesCover(AdminOnData serviceScope) {
    final caller = _authBloc.currentUserData;
    if (caller?.permissions.manageAllUsers ?? false) return true;

    return (caller?.adminOn ?? []).any(
      (scope) =>
          scope.service?.id == serviceScope.service?.id &&
          (scope.serviceAdminOnUsers ?? false) &&
          (scope.serviceStudyYearData == null ||
              scope.serviceStudyYearData?.order ==
                  serviceScope.serviceStudyYearData?.order) &&
          (scope.serviceGender == Gender.any ||
              scope.serviceGender == serviceScope.serviceGender),
    );
  }

  UserUpdate _buildUserUpdate(UserDraft draft) {
    final oldPersonId = _personIdOf(UserDraft.fromUser(_persistedUser).person);
    final newPersonId = _personIdOf(draft.person);

    return UserUpdate(
      uid: _persistedUser.uid,
      name: draft.name != _persistedUser.name ? draft.name : null,
      email: draft.email != (_persistedUser.email ?? '') ? draft.email : null,
      linkPersonId: newPersonId != oldPersonId ? newPersonId : null,
      unlinkPersonId: oldPersonId != null && oldPersonId != newPersonId
          ? oldPersonId
          : null,
    );
  }

  String? _personIdOf(PersonLink person) => switch (person) {
    LinkExistingPerson(:final person) => person.id,
    NoPersonSelected() || CreateNewPerson() => null,
  };

  Future<void> _persistInvitation(UserDraft draft) async {
    switch (draft.invitation) {
      case InvitationRequest(:final expiresAt)
          when _persistedUser.invitation == null:
        final created = await _invitationsDao.createInvitation(
          userUid: _persistedUser.uid,
          expiresAt: expiresAt,
        );
        _persistedUser = _persistedUser.copyWith(invitation: created);

      case ExistingInvitation(:final invitation)
          when invitation.expiresAt != _persistedUser.invitation?.expiresAt:
        await _invitationsDao.updateInvitationExpiry(
          id: invitation.id,
          expiresAt: invitation.expiresAt,
        );
        _persistedUser = _persistedUser.copyWith(invitation: invitation);

      case InvitationRequest() || ExistingInvitation() || NoInvitation():
        return;
    }
  }
}
