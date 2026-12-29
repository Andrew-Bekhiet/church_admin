import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_action_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_request_card.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «تعديل بيانات»: the edit requests waiting in all the servant's classes.
class ServantEditRequestsList extends StatelessWidget {
  final List<CohortRequest<EditRequest>> requests;

  /// Church Admin's own record of each requester, by `person_ref`.
  final Map<String, ResolvedPersonInfo> directory;
  final bool isSubmitting;

  /// The action on its way, when it is on this list.
  final ServantRequestsAction? runningAction;
  final ValueChanged<EditRequest> onApprove;
  final ValueChanged<EditRequest> onReject;

  const ServantEditRequestsList({
    required this.requests,
    required this.directory,
    required this.isSubmitting,
    required this.onApprove,
    required this.onReject,
    this.runningAction,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRequests;

    if (requests.isEmpty) {
      return CoreStatusView(
        key: ServantEditRequestsListKeys.empty,
        icon: Symbols.check_circle,
        title: texts.edit.emptyTitle,
        subtitle: texts.edit.emptyHint,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final CohortRequest(:cohort, :request) in requests)
          ServantEditRequestCard(
            key: ServantEditRequestsListKeys.requestFor(request.id),
            request: request,
            className: cohort.name,
            churchAdminRecord: switch (directory[request.personRef]) {
              final record? when !record.isCoreOnly => record,
              _ => null,
            },
            isSubmitting: isSubmitting,
            isApproving:
                runningAction ==
                (ServantRequestsActionKind.approveEdit, request.id),
            isRejecting:
                runningAction ==
                (ServantRequestsActionKind.rejectEdit, request.id),
            onApprove: () => onApprove(request),
            onReject: () => onReject(request),
          ),
      ],
    );
  }
}

abstract final class ServantEditRequestsListKeys extends WidgetKeys {
  static const Key empty = ValueKey((ServantEditRequestsListKeys, #empty));

  static Key requestFor(String requestId) =>
      ValueKey((ServantEditRequestsListKeys, #requestFor, requestId));
}
