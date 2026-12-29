import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits_in_text.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_action_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_link_request_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «انضمام»: the join requests waiting in all the servant's classes, with the
/// people who joined from a class link.
class ServantJoinRequestsList extends StatelessWidget {
  final List<CohortRequest<LinkRequest>> requests;
  final bool isSubmitting;

  /// The decision on its way for a person who joined from a class link, by
  /// request id.
  final Map<String, ServantJoinedByLinkAction> busyJoined;

  /// The action on its way, when it is on this list.
  final ServantRequestsAction? runningAction;
  final VoidCallback onApproveAll;
  final ValueChanged<LinkRequest> onApprove;
  final ValueChanged<LinkRequest> onReject;
  final void Function(LinkRequest request, ServantJoinedByLinkAction action)
  onDecideJoined;

  const ServantJoinRequestsList({
    required this.requests,
    required this.isSubmitting,
    required this.busyJoined,
    required this.onApproveAll,
    required this.onApprove,
    required this.onReject,
    required this.onDecideJoined,
    this.runningAction,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRequests;

    if (requests.isEmpty) {
      return CoreStatusView(
        key: ServantJoinRequestsListKeys.empty,
        icon: Symbols.check_circle,
        title: texts.link.emptyTitle,
        subtitle: texts.link.emptyHint,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (requests.any((listed) => listed.request.isApprovedByApproveAll))
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: ServantJoinRequestsListKeys.approveAllButton,
              onPressed: isSubmitting ? null : onApproveAll,
              child: ServantProgressButtonLabel.keepingSize(
                label: texts.link.approveAll,
                isInProgress:
                    runningAction?.$1 ==
                    ServantRequestsActionKind.approveAllLinks,
                progressKey: ServantJoinRequestsListKeys.approveAllProgress,
              ),
            ),
          ),
        for (final CohortRequest(:cohort, :request) in requests)
          if (request.joinedByLink)
            ServantJoinedByLinkCard(
              key: ServantJoinRequestsListKeys.requestFor(request.id),
              request: request,
              className: cohort.name,
              when:
                  request.createdAt?.toDurationString().withArabicDigits ?? '',
              isSubmitting: isSubmitting,
              busyAction: busyJoined[request.id],
              onKeep: () =>
                  onDecideJoined(request, ServantJoinedByLinkAction.keep),
              onRemove: () =>
                  onDecideJoined(request, ServantJoinedByLinkAction.remove),
            )
          else
            ServantLinkRequestCard(
              key: ServantJoinRequestsListKeys.requestFor(request.id),
              request: request,
              className: cohort.name,
              isSubmitting: isSubmitting,
              isApproving:
                  runningAction ==
                  (ServantRequestsActionKind.approveLink, request.id),
              isRejecting:
                  runningAction ==
                  (ServantRequestsActionKind.rejectLink, request.id),
              onApprove: () => onApprove(request),
              onReject: () => onReject(request),
            ),
      ],
    );
  }
}

abstract final class ServantJoinRequestsListKeys extends WidgetKeys {
  static const Key empty = ValueKey((ServantJoinRequestsListKeys, #empty));
  static const Key approveAllButton = ValueKey(
    (ServantJoinRequestsListKeys, #approveAllButton),
  );

  static const Key approveAllProgress = ValueKey(
    (ServantJoinRequestsListKeys, #approveAllProgress),
  );

  static Key requestFor(String requestId) =>
      ValueKey((ServantJoinRequestsListKeys, #requestFor, requestId));
}
