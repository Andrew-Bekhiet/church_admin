import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/utils/snackbar_icons.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/domain/models/sign_out_source.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_on_data_widget.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/permissions_set_widget.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/send_password_reset_button.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/user_account_card.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/user_section_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewUser extends ConsumerStatefulWidget {
  final User? user;
  final String userId;

  const ViewUser({
    required this.userId,
    this.user,
    super.key,
  });

  @override
  ConsumerState<ViewUser> createState() => _ViewUserState();
}

class _ViewUserState extends ConsumerState<ViewUser> {
  static const int _finalDeletionConfirmationStep = 2;

  final scrollController = ScrollController();

  late final stream = ref
      .read(databaseServiceProvider)
      .users
      .streamSingleById(
        id: widget.userId,
        fullData: true,
      );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).userManagement;

    return ViewObjectDetails<User>(
      objectId: widget.userId,
      object: widget.user,
      objectStream: stream,
      detailsBuilder: (context, user) {
        final databaseService = ref.read(databaseServiceProvider);

        if (user.userType.isAutomated) {
          return SliverToBoxAdapter(child: UserAccountCard(user));
        }

        final currentUserData = ref.read(authBlocProvider).currentUserData;
        final appUserPermissions =
            currentUserData?.permissions ?? const PermissionsSet.empty();
        final isMyAccount = currentUserData?.id == user.id;
        final isUserApproved = user.permissions.approved;

        final permissions = user.permissions;

        final userInfoWidgets = [
          if (user.person case final person?)
            UserSectionCard(
              icon: Symbols.person,
              title: texts.viewUser.linkedPerson,
              child: ViewableObjectWidget(
                person,
                key: ViewUserScreenKeys.linkedPerson,
                onTap: (person) => ViewPersonRoute(
                  id: person.id,
                  person: person,
                ).push(context),
              ),
            ),
          if (permissions.permissions.isEmpty)
            ListTile(
              title: Text(texts.viewUser.permissions),
              subtitle: Text(texts.viewUser.noPermissions),
            )
          else
            PermissionsSetWidget(permissions: permissions),
          AdminOnDataWidget(adminOn: user.adminOn ?? []),
          const SizedBox(height: 10),
          const Divider(thickness: 1),
          ListTile(
            title: FilledButton.tonalIcon(
              style: Theme.of(context).filledTonalButtonStyleWorkaround,
              icon: const Icon(Symbols.query_stats),
              label: Text(texts.viewUser.attendanceStats),
              onPressed: () => _attendanceAnalysis(user),
            ),
          ),
          const Divider(thickness: 1),
          HistoryProperty(
            name: texts.viewUser.lastEdit,
            value: user.lastEdit?.time,
            getHistoryListController: () => ViewableObjectListController(
              objectsPaginatableStream: databaseService.history
                  .paginateEditHistory<User>(id: user.id),
            ),
          ),
          const Divider(thickness: 1),
          if (isMyAccount)
            ListTile(
              title: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ColorScheme.of(context).error,
                  foregroundColor: ColorScheme.of(context).onError,
                ),
                icon: const Icon(Symbols.delete_forever),
                label: Text(texts.viewUser.deleteMyAccount),
                onPressed: _confirmDeleteMyAccount,
              ),
            ),
        ];

        return SliverList(
          delegate: SliverChildListDelegate(
            [
              UserAccountCard(user),
              if (appUserPermissions.manageAllUsers && !isUserApproved) ...[
                ListTile(
                  leading: const Icon(Symbols.person_off),
                  title: Text(texts.viewUser.notApproved),
                  subtitle: Text(texts.viewUser.notApprovedHint),
                ),
                ListTile(
                  key: ViewUserScreenKeys.approveButton,
                  title: FilledButton.tonalIcon(
                    style: Theme.of(context).filledTonalButtonStyleWorkaround,
                    icon: const Icon(Symbols.person_check),
                    label: Text(texts.viewUser.approve),
                    onPressed: () => _approveUser(user),
                  ),
                ),
              ],
              if (isUserApproved) ...userInfoWidgets,
              if (user
                  case User(
                    :final uid,
                    :final email?,
                    authId: _?,
                    :final currentUserCanManageThisUser,
                  )
                  when email.isNotEmpty &&
                      !isMyAccount &&
                      (appUserPermissions.manageAllUsers ||
                          currentUserCanManageThisUser))
                SendPasswordResetButton(userId: uid, email: email),
              if (appUserPermissions.manageAllUsers &&
                  isUserApproved &&
                  !isMyAccount)
                ListTile(
                  title: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: ColorScheme.of(context).errorContainer,
                      foregroundColor: ColorScheme.of(context).onErrorContainer,
                    ),
                    icon: const Icon(Symbols.person_off),
                    label: Text(texts.viewUser.unapprove),
                    onPressed: () => _unapproveUser(user),
                  ),
                ),
              const SizedBox(height: 50),
            ],
          ),
        );
      },
      editButtonBuilder: (context, user) => IconButton(
        key: ViewUserScreenKeys.editButton,
        tooltip: texts.viewUser.edit,
        onPressed: () =>
            EditUserRoute(intent: UpdateUser(user: user)).push(context),
        icon: const Icon(Symbols.edit),
      ),
      notFoundBuilder: (context) => Center(
        child: Text(
          texts.viewUser.notFound,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }

  Future<void> _attendanceAnalysis(User user) async {
    await UserAnalysisRoute(
      user: user,
    ).push(context);
  }

  Future<void> _confirmDeleteMyAccount() async {
    final texts = Translations.of(context).userManagement;
    final functionsService = ref.read(functionsServiceProvider);
    final authBloc = ref.read(authBlocProvider);

    bool? dialogResult = await showDialog(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.viewUser.deleteAccountFirstTitle,
        confirmLabel: texts.viewUser.deleteAccountFirstConfirm,
        isDestructive: true,
      ),
    );
    AnalyticsService.I.track(
      AccountDeletionAnswer(
        confirmationStep: 1,
        isConfirmed: dialogResult ?? false,
      ),
    );

    if (dialogResult != true || !mounted) return;

    dialogResult = await showDialog(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.viewUser.deleteAccountFinalTitle,
        explanation: texts.viewUser.deleteAccountFinalExplanation,
        confirmLabel: texts.viewUser.deleteAccountFinalConfirm,
        cancelLabel: texts.viewUser.deleteAccountFinalCancel,
        isDestructive: true,
      ),
    );
    AnalyticsService.I.track(
      AccountDeletionAnswer(
        confirmationStep: _finalDeletionConfirmationStep,
        isConfirmed: dialogResult ?? false,
      ),
    );

    if (dialogResult != true) return;

    try {
      await _awaitAndTrackOutcome(
        functionsService.deleteMyAccount(),
        ({required isSuccess}) => MyAccountDelete(isSuccess: isSuccess),
      );
      authBloc.add(const SignOut(SignOutSource.accountDeletion));
    } catch (err, stkTrace) {
      await LoggingService.I.exception(
        LogRecord(error: err, stackTrace: stkTrace),
      );

      scaffoldMessenger?.showErrorSnackBar(
        texts.viewUser.deleteAccountFailed,
      );

      return;
    }

    scaffoldMessenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texts.viewUser.accountDeleted),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _approveUser(User user) async {
    final texts = Translations.of(context).userManagement;

    try {
      await _awaitAndTrackOutcome(
        ref.read(databaseServiceProvider).userPermissions.approveUser(user.uid),
        ({required isSuccess}) => UserApprove(user.uid, isSuccess: isSuccess),
      );

      if (!mounted) return;

      scaffoldMessenger?.showSnackBar(
        SnackBar(
          content: Text(texts.viewUser.accountApproved),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (err, stkTrace) {
      await LoggingService.I.exception(
        LogRecord(error: err, stackTrace: stkTrace),
      );

      if (!mounted) return;

      scaffoldMessenger?.showErrorSnackBar(
        texts.viewUser.approveFailed,
      );
    }
  }

  Future<void> _unapproveUser(User user) async {
    final texts = Translations.of(context).userManagement;
    final databaseService = ref.read(databaseServiceProvider);

    final bool? dialogResult = await showDialog(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.viewUser.unapproveTitle,
        explanation: texts.viewUser.unapproveExplanation(name: user.name),
        confirmLabel: texts.viewUser.unapproveConfirm,
        isDestructive: true,
      ),
    );

    if (dialogResult != true || !mounted) return;

    try {
      await _awaitAndTrackOutcome(
        databaseService.userPermissions.unapproveUser(user.uid),
        ({required isSuccess}) => UserUnapprove(user.uid, isSuccess: isSuccess),
      );

      if (!mounted) return;

      scaffoldMessenger?.showSnackBar(
        SnackBar(
          content: Text(texts.viewUser.accountUnapproved),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (err, stkTrace) {
      await LoggingService.I.exception(
        LogRecord(error: err, stackTrace: stkTrace),
      );

      if (!mounted) return;

      scaffoldMessenger?.showErrorSnackBar(
        texts.viewUser.unapproveFailed,
      );
    }
  }

  Future<void> _awaitAndTrackOutcome(
    Future<void> operation,
    AnalyticsEvent Function({required bool isSuccess}) eventFor,
  ) async {
    try {
      await operation;
    } catch (_) {
      AnalyticsService.I.track(eventFor(isSuccess: false));
      rethrow;
    }

    AnalyticsService.I.track(eventFor(isSuccess: true));
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}

abstract final class ViewUserScreenKeys extends WidgetKeys {
  static const Key editButton = ValueKey((ViewUserScreenKeys, #editButton));
  static const Key linkedPerson = ValueKey((ViewUserScreenKeys, #linkedPerson));
  static const Key approveButton = ValueKey(
    (ViewUserScreenKeys, #approveButton),
  );
}
