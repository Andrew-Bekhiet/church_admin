import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A link request with what the servant needs to decide it: what was typed
/// or written, who Church Admin holds, and how well they match
/// (church-admin.md §A9).
class ServantLinkRequestCard extends StatelessWidget {
  final LinkRequest request;
  final bool isSubmitting;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ServantLinkRequestCard({
    required this.request,
    required this.isSubmitting,
    required this.onApprove,
    required this.onReject,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final written = request.written;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.typedName,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(label: Text(request.state.label)),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Chip(
                  key: ServantLinkRequestCardKeys.tierFor(request.id),
                  label: Text(request.tier.label),
                ),
                Chip(label: Text(request.source.label)),
                if (request.twin) const Chip(label: Text('توأم')),
                if (request.phoneMatches case final match?)
                  Chip(
                    key: ServantLinkRequestCardKeys.phoneMatchFor(request.id),
                    label: Text('الموبايل المكتوب هو ${match.label}'),
                  ),
              ],
            ),
            if (request.typedBirthDate case final birthDate?)
              Text(
                'تاريخ الميلاد المكتوب: $birthDate',
                style: textTheme.bodySmall,
              ),
            if (written != null)
              Text(
                key: ServantLinkRequestCardKeys.writtenFor(request.id),
                [
                  if (EditRequestField.gender.display(written.gender)
                      case final gender?)
                    gender,
                  if (EditRequestField.studyYear.display(written.studyYear)
                      case final year?)
                    year,
                  if (written.phone case final phone?) 'موبايله: $phone',
                  if (written.fatherPhone case final phone?) 'الأب: $phone',
                  if (written.motherPhone case final phone?) 'الأم: $phone',
                ].join(' · '),
                style: textTheme.bodySmall,
              ),
            if (request.held.isNotEmpty)
              Text(
                'المطابق في الكنيسة: ${request.held.map((c) => c.name).join(' / ')}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    key: ServantLinkRequestCardKeys.approveFor(request.id),
                    onPressed: isSubmitting ? null : onApprove,
                    child: const Text('اقبل في الفصل'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    key: ServantLinkRequestCardKeys.rejectFor(request.id),
                    onPressed: isSubmitting ? null : onReject,
                    child: const Text('ارفض'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class ServantLinkRequestCardKeys extends WidgetKeys {
  static Key tierFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #tierFor, requestId));
  static Key phoneMatchFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #phoneMatchFor, requestId));
  static Key writtenFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #writtenFor, requestId));
  static Key approveFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #approveFor, requestId));
  static Key rejectFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #rejectFor, requestId));
}
