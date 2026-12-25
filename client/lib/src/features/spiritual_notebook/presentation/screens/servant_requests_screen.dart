import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «الطلبات»: the join and edit requests of all the servant's classes, and a
/// class's invite link. It reads them only while it is shown, as reading edit
/// requests is logged for every requester.
class ServantRequestsScreen extends StatefulWidget {
  const ServantRequestsScreen({super.key});

  @override
  State<ServantRequestsScreen> createState() => _ServantRequestsScreenState();
}

class _ServantRequestsScreenState extends State<ServantRequestsScreen> {
  late final ServantRequestsCubit _cubit = ServantRequestsCubit();

  ServantRequestsSection _section = ServantRequestsSection.join;
  String? _inviteCohortId;
  Map<String, ServantJoinedByLinkAction> _busyJoined = const {};
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _cubit.followCohorts(
      context.read<SpiritualNotebookBootstrapCubit>().requestCohortsWhileShown,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<ServantRequestsCubit, ServantRequestsState>(
        listener: _reportOutcome,
        child:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              builder: (context, bootstrap) {
                final bootstrapCubit = context
                    .read<SpiritualNotebookBootstrapCubit>();
                if (bootstrap case SpiritualNotebookBootstrapFailed(
                  :final error,
                )) {
                  return CoreStatusView.retryableError(
                    key: ServantRequestsScreenKeys.classesFailed,
                    title: 'تعذر تحميل الفصول',
                    message: error.userMessage,
                    onRetry: () => unawaited(bootstrapCubit.load(force: true)),
                  );
                }
                final requestCohorts = bootstrapCubit.requestCohorts;
                if (bootstrap is SpiritualNotebookBootstrapLoaded &&
                    requestCohorts.isEmpty) {
                  return const CoreStatusView(
                    key: ServantRequestsScreenKeys.noClasses,
                    icon: Symbols.fact_check,
                    title: 'مفيش طلبات هنا',
                    subtitle:
                        'الطلبات بتوصل لخادم الفصل، ولسه مفيش فصل متسجل ليك.',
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
                          cohort.id ==
                          (_inviteCohortId ?? bootstrap.selectedCohort?.id),
                    ) ??
                    classes.firstOrNull;

                return BlocBuilder<ServantRequestsCubit, ServantRequestsState>(
                  builder: (context, state) => switch (state) {
                    final ServantRequestsLoaded loaded =>
                      ServantRequestsContent(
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
                            onCopy: (link) =>
                                unawaited(_copyInvite(context, link)),
                            onShare: (link) => _shareInvite(inviteClass, link),
                          ),
                          null => null,
                        },
                        section: _section,
                        joinCount: loaded.linkRequests.length,
                        editCount: loaded.editRequests.length,
                        onSectionChanged: (section) =>
                            setState(() => _section = section),
                        onRefresh: _cubit.refresh,
                        requests: switch (_section) {
                          ServantRequestsSection.join =>
                            ServantJoinRequestsList(
                              requests: loaded.linkRequests,
                              isSubmitting: loaded is ServantRequestsSubmitting,
                              busyJoined: _busyJoined,
                              onApproveAll: () =>
                                  unawaited(_cubit.approveAllLinks()),
                              onApprove: (request) =>
                                  unawaited(_approveLink(context, request)),
                              onReject: (request) => unawaited(
                                _confirmRejectLink(context, request),
                              ),
                              onDecideJoined: (request, action) => unawaited(
                                _decideJoined(context, request, action),
                              ),
                            ),
                          ServantRequestsSection.edit =>
                            ServantEditRequestsList(
                              requests: loaded.editRequests,
                              directory: loaded.directory,
                              isSubmitting: loaded is ServantRequestsSubmitting,
                              onApprove: (request) =>
                                  unawaited(_cubit.approveEdit(request)),
                              onReject: (request) => unawaited(
                                _confirmRejectEdit(context, request),
                              ),
                            ),
                        },
                      ),
                    ServantRequestsLoadFailed(:final error) =>
                      CoreStatusView.retryableError(
                        key: ServantRequestsScreenKeys.loadFailed,
                        title: 'تعذر تحميل الطلبات',
                        message: error.userMessage,
                        onRetry: () => unawaited(_cubit.refresh()),
                      ),
                    ServantRequestsLoading() => const NotebookSkeleton.page(
                      key: ServantRequestsScreenKeys.loading,
                      shape: NotebookSkeletonShape.cards,
                    ),
                  },
                );
              },
            ),
      ),
    );
  }

  /// Keeps the bell's count, says what an action did, and reloads the cohorts
  /// on a 403.
  void _reportOutcome(BuildContext context, ServantRequestsState state) {
    final bootstrap = context.read<SpiritualNotebookBootstrapCubit>();
    if (state is ServantRequestsLoaded) {
      bootstrap.setPendingRequestsCount(state.totalCount);
    }
    if (state
        case ServantRequestsLoadFailed(
              error: CoreForbiddenException(),
            ) ||
            ServantRequestsActionFailed(error: CoreForbiddenException())) {
      unawaited(bootstrap.load(force: true));
    }
    final message = switch (state) {
      ServantRequestsActionDone(:final outcome) => switch (outcome) {
        LinkRequestApproved(:final typedName) => 'تم قبول طلب $typedName',
        LinkRequestRejected(:final typedName) => 'تم رفض طلب $typedName',
        JoinedByLinkKept(:final typedName) => '$typedName فضل في الفصل',
        JoinedByLinkRemoved(:final typedName) => '$typedName اتشال من الفصل',
        LinkRequestsApprovedAll(:final count) => switch (count) {
          0 => 'مفيش طلبات اتأكدت',
          1 => 'تم تأكيد طلب واحد',
          2 => 'تم تأكيد طلبين',
          <= 10 => 'تم تأكيد ${count.inArabicDigits} طلبات',
          _ => 'تم تأكيد ${count.inArabicDigits} طلب',
        },
        EditRequestApproved(:final displayName, waitsForChurchAdmin: true) =>
          'تمت الموافقة على تعديل $displayName، '
              'وهيظهر في بياناته بعد شوية',
        EditRequestApproved(:final displayName) =>
          'تمت الموافقة على تعديل $displayName',
        EditRequestRejected(:final displayName) => 'تم رفض تعديل $displayName',
      },
      ServantRequestsActionFailed(error: CoreConflictException()) =>
        'الطلب ده اتحسم قبل كده بشكل تاني، حدّثنا القائمة',
      ServantRequestsActionFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, key: ServantRequestsScreenKeys.outcomeMessage),
      ),
    );
  }

  Future<void> _approveLink(BuildContext context, LinkRequest request) async {
    if (!request.needsCandidateSelection) {
      await _cubit.approveLink(
        request,
        personRef: request.selectableCandidates.singleOrNull?.personRef,
      );

      return;
    }
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final String? chosen;
    try {
      chosen = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (context) => ListView(
          shrinkWrap: true,
          children: [
            for (final candidate in request.selectableCandidates)
              ListTile(
                key: ServantRequestsScreenKeys.candidateFor(
                  candidate.personRef ?? '',
                ),
                title: Text(candidate.name),
                subtitle: Text(
                  [
                    ?candidate.birthDate?.leftToRightDate,
                    ?candidate.phoneMatches?.label,
                  ].join('، '),
                  key: ServantRequestsScreenKeys.candidateDetailFor(
                    candidate.personRef ?? '',
                  ),
                ),
                onTap: () => Navigator.of(context).pop(candidate.personRef),
              ),
          ],
        ),
      );
    } finally {
      _isSheetOpen = false;
    }
    if (!mounted || chosen == null) return;
    await _cubit.approveLink(request, personRef: chosen);
  }

  Future<void> _confirmRejectLink(
    BuildContext context,
    LinkRequest request,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'ترفض طلب ${request.typedName}؟',
        explanation:
            'هنقوله إن الطلب ما اتقبلش. يقدر يكلّمك أو يطلب تاني من الأبلكيشن.',
        confirmLabel: 'ارفض الطلب',
        cancelLabel: 'رجوع',
        isDestructive: true,
      ),
    );
    if (!mounted || confirmed != true) return;
    await _cubit.rejectLink(request);
  }

  /// «تمام، سيبه» at once, «شيله من الفصل» once confirmed; the card shows
  /// which one is on its way.
  Future<void> _decideJoined(
    BuildContext context,
    LinkRequest request,
    ServantJoinedByLinkAction action,
  ) async {
    if (_cubit.state is ServantRequestsSubmitting) return;
    if (action == ServantJoinedByLinkAction.remove) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => ConfirmationDialog(
          title: 'تشيل ${request.typedName} من الفصل؟',
          explanation: 'هيخرج من الفصل ويتفك ربط حسابه، والعلامات اللي سجّلها من ساعة ما دخل هتتمسح.',
          confirmLabel: 'شيله من الفصل',
          cancelLabel: 'رجوع',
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

  Future<void> _confirmRejectEdit(
    BuildContext context,
    EditRequest request,
  ) async {
    final rejection = await RejectEditRequestDialog.show(
      context,
      displayName: request.displayName,
    );
    if (!mounted || rejection == null) return;
    await _cubit.rejectEdit(request, reason: rejection.reason);
  }

  Future<void> _copyInvite(BuildContext context, String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ لينك الدعوة')));
  }

  /// Shares the link; a phone with nothing to share it to leaves it as is.
  void _shareInvite(CoreCohort cohort, String link) => ShareService.I
      .shareText('انضم لفصل ${cohort.name} في تطبيق خين اتفي:\n$link')
      .ignore();

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantRequestsScreenKeys extends WidgetKeys {
  static const Key classesFailed = ValueKey(
    (ServantRequestsScreenKeys, #classesFailed),
  );
  static const Key noClasses = ValueKey(
    (ServantRequestsScreenKeys, #noClasses),
  );
  static const Key loading = ValueKey((ServantRequestsScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantRequestsScreenKeys, #loadFailed),
  );
  static const Key outcomeMessage = ValueKey(
    (ServantRequestsScreenKeys, #outcomeMessage),
  );

  static Key candidateFor(String personRef) =>
      ValueKey((ServantRequestsScreenKeys, #candidateFor, personRef));
  static Key candidateDetailFor(String personRef) =>
      ValueKey((ServantRequestsScreenKeys, #candidateDetailFor, personRef));
}
