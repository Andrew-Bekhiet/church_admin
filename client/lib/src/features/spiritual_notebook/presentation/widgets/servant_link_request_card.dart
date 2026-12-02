import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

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
                Chip(
                  label: Text(
                    request.isProvisional ? 'مربوط مؤقتاً' : 'بانتظار الموافقة',
                  ),
                ),
              ],
            ),
            if (request.typedBirthDate case final birthDate?)
              Text(
                'تاريخ الميلاد المكتوب: $birthDate',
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
                    onPressed: isSubmitting ? null : onApprove,
                    child: const Text('اقبل في الفصل'),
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
