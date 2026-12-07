import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The waiting link and edit requests of a cohort.
class ServantRequestsList extends StatelessWidget {
  final ServantRequestsLoaded state;
  final bool isSubmitting;
  final VoidCallback onApproveAllLinks;
  final ValueChanged<LinkRequest> onApproveLink;
  final ValueChanged<LinkRequest> onRejectLink;
  final ValueChanged<EditRequest> onApproveEdit;
  final ValueChanged<EditRequest> onRejectEdit;

  const ServantRequestsList({
    required this.state,
    required this.isSubmitting,
    required this.onApproveAllLinks,
    required this.onApproveLink,
    required this.onRejectLink,
    required this.onApproveEdit,
    required this.onRejectEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final sectionStyle = TextTheme.of(
      context,
    ).titleMedium?.copyWith(fontWeight: FontWeight.w700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (state.linkRequests.isNotEmpty)
          Row(
            children: [
              Expanded(
                child: Text(
                  'طلبات الانضمام (${state.linkRequests.length})',
                  style: sectionStyle,
                ),
              ),
              if (state.hasApprovableByApproveAll)
                TextButton(
                  key: ServantRequestsListKeys.approveAllButton,
                  onPressed: isSubmitting ? null : onApproveAllLinks,
                  child: const Text('قبول الكل'),
                ),
            ],
          ),
        for (final request in state.linkRequests)
          ServantLinkRequestCard(
            key: ServantRequestsListKeys.linkRequestFor(request.id),
            request: request,
            isSubmitting: isSubmitting,
            onApprove: () => onApproveLink(request),
            onReject: () => onRejectLink(request),
          ),
        if (state.editRequests.isNotEmpty)
          Text(
            'تعديل بيانات (${state.editRequests.length})',
            style: sectionStyle,
          ),
        for (final request in state.editRequests)
          ServantEditRequestCard(
            key: ServantRequestsListKeys.editRequestFor(request.id),
            request: request,
            churchAdminRecord: switch (state.directory[request.personRef]) {
              final record? when !record.isCoreOnly => record,
              _ => null,
            },
            isSubmitting: isSubmitting,
            onApprove: () => onApproveEdit(request),
            onReject: () => onRejectEdit(request),
          ),
      ],
    );
  }
}

abstract final class ServantRequestsListKeys extends WidgetKeys {
  static const Key approveAllButton = ValueKey(
    (ServantRequestsListKeys, #approveAllButton),
  );

  static Key linkRequestFor(String id) =>
      ValueKey((ServantRequestsListKeys, #linkRequestFor, id));
  static Key editRequestFor(String id) =>
      ValueKey((ServantRequestsListKeys, #editRequestFor, id));
}
