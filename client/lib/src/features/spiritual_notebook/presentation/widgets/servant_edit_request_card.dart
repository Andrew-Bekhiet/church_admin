import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/edit_request_field_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/resolved_person_info_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_ui/material_ui.dart';

/// An edit request: each field asked for, next to the value it has now.
class ServantEditRequestCard extends StatelessWidget {
  final EditRequest request;

  /// The class the request waits in.
  final String className;

  /// Church Admin's own record of the person; null when it has none (a
  /// `core:` person).
  final ResolvedPersonInfo? churchAdminRecord;
  final bool isSubmitting;

  /// Which decision is on its way, if this card's.
  final bool isApproving;
  final bool isRejecting;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ServantEditRequestCard({
    required this.request,
    required this.className,
    required this.isSubmitting,
    required this.onApprove,
    required this.onReject,
    this.isApproving = false,
    this.isRejecting = false,
    this.churchAdminRecord,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Card.outlined(
      color: colorScheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  request.displayName,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  className,
                  key: ServantEditRequestCardKeys.classNameFor(request.id),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            for (final MapEntry(key: field, value: asked)
                in request.changes.entries)
              Row(
                key: ServantEditRequestCardKeys.changeFor(request.id, field),
                spacing: 8,
                children: [
                  Expanded(
                    child: Card.filled(
                      color: colorScheme.surfaceContainerHigh,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(8),
                        child: Text(
                          texts.notebookRequests.edit.current(
                            field: texts.notebookRequests.edit.field(
                              field: field,
                            ),
                            value: _currentValueOf(field) ?? '—',
                          ),
                          key: ServantEditRequestCardKeys.currentFor(
                            request.id,
                            field,
                          ),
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
                          texts.notebookRequests.edit.asked(
                            value:
                                field.valueIn(texts, asked) ??
                                texts.notebookRequests.edit.cleared,
                          ),
                          key: ServantEditRequestCardKeys.askedFor(
                            request.id,
                            field,
                          ),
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
              Text(
                texts.notebookRequests.edit.note(note: note),
                style: textTheme.bodySmall,
              ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: FilledButton(
                    key: ServantEditRequestCardKeys.approveFor(request.id),
                    onPressed: isSubmitting ? null : onApprove,
                    child: ServantProgressButtonLabel.keepingSize(
                      label: texts.notebookRequests.edit.approve,
                      isInProgress: isApproving,
                      progressKey:
                          ServantEditRequestCardKeys.approveProgressFor(
                            request.id,
                          ),
                    ),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    key: ServantEditRequestCardKeys.rejectFor(request.id),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.onSurface,
                    ),
                    onPressed: isSubmitting ? null : onReject,
                    child: ServantProgressButtonLabel.keepingSize(
                      label: texts.notebook.actions.reject,
                      isInProgress: isRejecting,
                      progressKey: ServantEditRequestCardKeys.rejectProgressFor(
                        request.id,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Church Admin's value for a field the Core keeps none of, else the
  // Core's.
  String? _currentValueOf(EditRequestField field) =>
      switch (churchAdminRecord) {
        final record? when field.isHeldOnlyByChurchAdmin =>
          record.churchAdminValueIn(t, field),
        _ => field.valueIn(t, request.current[field]),
      };
}

abstract final class ServantEditRequestCardKeys extends WidgetKeys {
  static Key classNameFor(String requestId) =>
      ValueKey((ServantEditRequestCardKeys, #classNameFor, requestId));
  static Key changeFor(String requestId, EditRequestField field) =>
      ValueKey((ServantEditRequestCardKeys, #changeFor, requestId, field));
  static Key currentFor(String requestId, EditRequestField field) =>
      ValueKey((ServantEditRequestCardKeys, #currentFor, requestId, field));
  static Key askedFor(String requestId, EditRequestField field) =>
      ValueKey((ServantEditRequestCardKeys, #askedFor, requestId, field));
  static Key approveFor(String requestId) =>
      ValueKey((ServantEditRequestCardKeys, #approveFor, requestId));
  static Key rejectFor(String requestId) =>
      ValueKey((ServantEditRequestCardKeys, #rejectFor, requestId));
  static Key approveProgressFor(String requestId) =>
      ValueKey((ServantEditRequestCardKeys, #approveProgressFor, requestId));
  static Key rejectProgressFor(String requestId) =>
      ValueKey((ServantEditRequestCardKeys, #rejectProgressFor, requestId));
}
