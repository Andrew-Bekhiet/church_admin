import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_action_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/reject_edit_request_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_requests_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_join_requests_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/notebook_entry_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/request_cohorts_while_shown.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The requests of the [ServantRequestsCubit] above it: of all the servant's
/// classes, or of [cohort] alone.
class ServantRequestsView extends ConsumerStatefulWidget {
  /// Null: all his classes.
  final CoreCohort? cohort;

  const ServantRequestsView({this.cohort, super.key});

  @override
  ConsumerState<ServantRequestsView> createState() =>
      _ServantRequestsViewState();
}

class _ServantRequestsViewState extends ConsumerState<ServantRequestsView> {
  late final ServantRequestsCubit _cubit = context.read<ServantRequestsCubit>();

  ServantRequestsSection _section = ServantRequestsSection.join;
  String? _inviteCohortId;
  Map<String, ServantJoinedByLinkAction> _busyJoined = const {};

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return BlocBuilder<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState
    >(
      builder: (context, bootstrap) {
        final bootstrapCubit = context.read<SpiritualNotebookBootstrapCubit>();
        if (bootstrap case SpiritualNotebookBootstrapFailed(
          :final error,
        )) {
          return CoreStatusView.retryableError(
            key: ServantRequestsViewKeys.classesFailed,
            title: texts.notebookClass.loadFailed,
            message: error.userMessage,
            onRetry: () => unawaited(bootstrapCubit.load(force: true)),
          );
        }
        final requestCohorts = switch (widget.cohort) {
          final cohort? => [
            ?bootstrapCubit.reviewableCohortWithId(cohort.id),
          ],
          null => bootstrapCubit.requestCohorts,
        };
        if (bootstrap is SpiritualNotebookBootstrapLoaded &&
            requestCohorts.isEmpty) {
          return CoreStatusView(
            key: ServantRequestsViewKeys.nothingToReview,
            icon: Symbols.fact_check,
            title: texts.notebookRequests.noClassesTitle,
            subtitle: widget.cohort == null
                ? texts.notebookRequests.noClassesHint
                : texts.notebookRequests.notAllowed,
          );
        }
        // A person who joins from an invite lands in its cohort, so
        // only a class gets one.
        final classes = [
          for (final cohort in requestCohorts)
            if (cohort.kind == CoreCohortKind.classCohort) cohort,
        ];
        final inviteClass =
            classes.firstWhereOrNull(
              (cohort) =>
                  cohort.id == (_inviteCohortId ?? bootstrap.myClass?.id),
            ) ??
            classes.firstOrNull;

        return BlocBuilder<ServantRequestsCubit, ServantRequestsState>(
          builder: (_, state) => switch (state) {
            final ServantRequestsLoaded loaded => ServantRequestsContent(
              listsAllClasses: widget.cohort == null,
              invite: switch (inviteClass) {
                final inviteClass? => ServantRequestsInvite(
                  classes: classes,
                  selected: inviteClass,
                  invite: loaded.invites[inviteClass.id],
                  onSelectClass: (cohort) =>
                      setState(() => _inviteCohortId = cohort.id),
                  onCreate: loaded is ServantRequestsSubmitting
                      ? null
                      : () => unawaited(
                          _cubit.createInvite(inviteClass),
                        ),
                  isCreating:
                      _runningActionOf(loaded) ==
                      (ServantRequestsActionKind.createInvite, inviteClass.id),
                  onCopy: (link) => unawaited(_copyInvite(link)),
                  onShare: (link) => _shareInvite(inviteClass, link),
                ),
                null => null,
              },
              section: _section,
              joinCount: loaded.linkRequests.length,
              editCount: loaded.editRequests.length,
              onSectionChanged: (section) => setState(() => _section = section),
              onRefresh: _cubit.refresh,
              requests: switch (_section) {
                ServantRequestsSection.join => ServantJoinRequestsList(
                  requests: loaded.linkRequests,
                  isSubmitting: loaded is ServantRequestsSubmitting,
                  busyJoined: _busyJoined,
                  runningAction: _runningActionOf(loaded),
                  onApproveAll: () => unawaited(_cubit.approveAllLinks()),
                  onApprove: (request) => unawaited(_approveLink(request)),
                  onReject: (request) => unawaited(_confirmRejectLink(request)),
                  onDecideJoined: (request, action) => unawaited(
                    _decideJoined(request, action),
                  ),
                ),
                ServantRequestsSection.edit => ServantEditRequestsList(
                  requests: loaded.editRequests,
                  directory: loaded.directory,
                  isSubmitting: loaded is ServantRequestsSubmitting,
                  runningAction: _runningActionOf(loaded),
                  onApprove: (request) =>
                      unawaited(_cubit.approveEdit(request)),
                  onReject: (request) => unawaited(_confirmRejectEdit(request)),
                ),
              },
            ),
            ServantRequestsLoadFailed(:final error) =>
              CoreStatusView.retryableError(
                key: ServantRequestsViewKeys.loadFailed,
                title: texts.notebookRequests.loadFailed,
                message: error.userMessage,
                onRetry: () => unawaited(_cubit.refresh()),
              ),
            ServantRequestsLoading() => const NotebookSkeleton.page(
              key: ServantRequestsViewKeys.loading,
              shape: NotebookSkeletonShape.cards,
            ),
          },
        );
      },
    );
  }

  ServantRequestsAction? _runningActionOf(ServantRequestsLoaded loaded) =>
      switch (loaded) {
        ServantRequestsSubmitting(:final action) => action,
        _ => null,
      };

  Future<void> _approveLink(LinkRequest request) async {
    final texts = Translations.of(context).notebook;

    if (!request.needsCandidateSelection) {
      await _cubit.approveLink(
        request,
        personRef: request.selectableCandidates.singleOrNull?.personRef,
      );

      return;
    }
    if (!context.isCurrentRoute) return;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final candidate in request.selectableCandidates)
            ListTile(
              key: ServantRequestsViewKeys.candidateFor(
                candidate.personRef ?? '',
              ),
              title: Text(candidate.name),
              subtitle: Text(
                [
                  ?candidate.birthDate?.leftToRightDate,
                  if (candidate.phoneMatches case final match?)
                    Translations.of(context).notebookRequests.link
                        .phoneMatch(match: match),
                ].join(texts.listSeparator),
                key: ServantRequestsViewKeys.candidateDetailFor(
                  candidate.personRef ?? '',
                ),
              ),
              onTap: () => context.popIfCurrent(candidate.personRef),
            ),
        ],
      ),
    );
    if (!mounted || chosen == null) return;
    await _cubit.approveLink(request, personRef: chosen);
  }

  Future<void> _confirmRejectLink(LinkRequest request) async {
    final texts = Translations.of(context);

    if (!context.isCurrentRoute) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.notebookRequests.rejectLinkDialog.title(
          name: request.typedName,
        ),
        explanation: texts.notebookRequests.rejectLinkDialog.explanation,
        confirmLabel: texts.notebookRequests.rejectLinkDialog.confirm,
        cancelLabel: texts.notebook.actions.back,
        isDestructive: true,
      ),
    );
    if (!mounted || confirmed != true) return;
    await _cubit.rejectLink(request);
  }

  // «تمام، سيبه» at once, «شيله من الفصل» once confirmed; the card shows
  // which one is on its way.
  Future<void> _decideJoined(
    LinkRequest request,
    ServantJoinedByLinkAction action,
  ) async {
    final texts = Translations.of(context);

    if (_cubit.state is ServantRequestsSubmitting) return;
    if (action == ServantJoinedByLinkAction.remove) {
      if (!context.isCurrentRoute) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => ConfirmationDialog(
          title: texts.notebookRequests.joinedByLink.removeTitle(
            name: request.typedName,
          ),
          explanation: texts.notebookRequests.joinedByLink.removeExplanation,
          confirmLabel: texts.notebookRequests.joinedByLink.remove,
          cancelLabel: texts.notebook.actions.back,
          isDestructive: true,
        ),
      );
      if (!mounted || confirmed != true) return;
    }

    setState(() => _busyJoined = {request.id: action});
    try {
      await switch (action) {
        ServantJoinedByLinkAction.keep => _cubit.keepJoined(request),
        ServantJoinedByLinkAction.remove => _cubit.removeJoined(request),
      };
    } finally {
      if (mounted) setState(() => _busyJoined = const {});
    }
  }

  Future<void> _confirmRejectEdit(EditRequest request) async {
    if (!context.isCurrentRoute) return;
    final rejection = await RejectEditRequestDialog.show(
      context,
      displayName: request.displayName,
    );
    if (!mounted || rejection == null) return;
    await _cubit.rejectEdit(request, reason: rejection.reason);
  }

  Future<void> _copyInvite(String link) async {
    final texts = Translations.of(context).notebookRequests;

    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(texts.invite.copied)));
  }

  // Shares the link; a phone with nothing to share it to leaves it as is.
  void _shareInvite(CoreCohort cohort, String link) => ref
      .read(shareServiceProvider)
      .shareText(
        Translations.of(context).notebookRequests.invite
            .shareMessage(className: cohort.name, link: link),
      )
      .ignore();
}

abstract final class ServantRequestsViewKeys extends WidgetKeys {
  static const Key classesFailed = ValueKey(
    (ServantRequestsViewKeys, #classesFailed),
  );
  static const Key nothingToReview = ValueKey(
    (ServantRequestsViewKeys, #nothingToReview),
  );
  static const Key loading = ValueKey((ServantRequestsViewKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantRequestsViewKeys, #loadFailed),
  );
  static Key candidateFor(String personRef) =>
      ValueKey((ServantRequestsViewKeys, #candidateFor, personRef));
  static Key candidateDetailFor(String personRef) =>
      ValueKey((ServantRequestsViewKeys, #candidateDetailFor, personRef));
}
