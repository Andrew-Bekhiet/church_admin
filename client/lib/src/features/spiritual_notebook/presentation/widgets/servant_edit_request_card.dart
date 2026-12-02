import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantEditRequestCard extends StatelessWidget {
  final EditRequest request;
  final bool isSubmitting;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ServantEditRequestCard({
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

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text(
              request.displayName,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final entry in request.changes.entries)
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Card.filled(
                      color: colorScheme.surfaceContainerHigh,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(8),
                        child: Text(
                          'دلوقتي (${entry.key}): ${request.current[entry.key] ?? '—'}',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Card.filled(
                      color: colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(8),
                        child: Text(
                          'عايز يبقى: ${entry.value ?? 'مسح'}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            if (request.note case final note? when note.isNotEmpty)
              Text('ملاحظة: $note', style: textTheme.bodySmall),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: isSubmitting ? null : onApprove,
                    child: const Text('وافق'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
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
