import 'package:church_admin/church_admin.dart';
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
    if (requests.isEmpty) {
      return const CoreStatusView(
        key: ServantEditRequestsListKeys.empty,
        icon: Symbols.check_circle,
        title: 'مفيش طلبات تعديل دلوقتي',
        subtitle: 'لما حد من فصولك يطلب يعدّل بياناته من الأبلكيشن، هيظهر هنا.',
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
