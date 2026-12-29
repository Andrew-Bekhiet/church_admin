import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/link_request_written_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_ui/material_ui.dart';

/// A link request with what the servant needs to decide it: what was typed or
/// written, who Church Admin holds, and how well they match.
class ServantLinkRequestCard extends StatelessWidget {
  final LinkRequest request;

  /// The class the request waits in.
  final String className;
  final bool isSubmitting;

  /// Which decision is on its way, if this card's.
  final bool isApproving;
  final bool isRejecting;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ServantLinkRequestCard({
    required this.request,
    required this.className,
    required this.isSubmitting,
    required this.onApprove,
    required this.onReject,
    this.isApproving = false,
    this.isRejecting = false,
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
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        request.typedName,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        className,
                        key: ServantLinkRequestCardKeys.classNameFor(
                          request.id,
                        ),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    texts.notebookRequests.link.state(state: request.state),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Chip(
                  key: ServantLinkRequestCardKeys.tierFor(request.id),
                  label: Text(
                    texts.notebookRequests.link.tier(tier: request.tier),
                  ),
                ),
                Chip(
                  label: Text(
                    texts.notebookRequests.link.source(source: request.source),
                  ),
                ),
                if (request.twin)
                  Chip(label: Text(texts.notebookRequests.link.twin)),
                if (request.phoneMatches case final match?)
                  Chip(
                    key: ServantLinkRequestCardKeys.phoneMatchFor(request.id),
                    label: Text(
                      texts.notebookRequests.link.typedPhoneIs(
                        owner: texts.notebookRequests.link.phoneMatch(
                          match: match,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (request.typedBirthDate case final birthDate?)
              Text(
                texts.notebookRequests.link.typedBirthDate(
                  date: birthDate.leftToRightDate,
                ),
                key: ServantLinkRequestCardKeys.birthDateFor(request.id),
                style: textTheme.bodySmall,
              ),
            if (request.written case final written?)
              Text(
                key: ServantLinkRequestCardKeys.writtenFor(request.id),
                written.summaryIn(texts),
                style: textTheme.bodySmall,
              ),
            if (request.held.isNotEmpty)
              Text(
                texts.notebookRequests.link.held(
                  names: request.held.map((c) => c.name).join(' / '),
                ),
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
                    onPressed: isSubmitting || !request.canBeApproved
                        ? null
                        : onApprove,
                    child: ServantProgressButtonLabel.keepingSize(
                      label: texts.notebookRequests.link.approve,
                      isInProgress: isApproving,
                      progressKey:
                          ServantLinkRequestCardKeys.approveProgressFor(
                            request.id,
                          ),
                    ),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    key: ServantLinkRequestCardKeys.rejectFor(request.id),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.onSurface,
                    ),
                    onPressed: isSubmitting ? null : onReject,
                    child: ServantProgressButtonLabel.keepingSize(
                      label: texts.notebook.actions.reject,
                      isInProgress: isRejecting,
                      progressKey: ServantLinkRequestCardKeys.rejectProgressFor(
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
}

abstract final class ServantLinkRequestCardKeys extends WidgetKeys {
  static Key classNameFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #classNameFor, requestId));
  static Key tierFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #tierFor, requestId));
  static Key phoneMatchFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #phoneMatchFor, requestId));
  static Key writtenFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #writtenFor, requestId));
  static Key birthDateFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #birthDateFor, requestId));
  static Key approveFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #approveFor, requestId));
  static Key rejectFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #rejectFor, requestId));
  static Key approveProgressFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #approveProgressFor, requestId));
  static Key rejectProgressFor(String requestId) =>
      ValueKey((ServantLinkRequestCardKeys, #rejectProgressFor, requestId));
}
