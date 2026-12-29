import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/link_request_written_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/first_letter.dart';
import 'package:material_ui/material_ui.dart';

/// A person who joined from the class link ([LinkRequest.joinedByLink]), with
/// what he wrote and whether the class's data holds him, for the servant to
/// keep him or take him out.
class ServantJoinedByLinkCard extends StatelessWidget {
  static const double _minButtonHeight = 48;

  final LinkRequest request;

  /// The class he joined.
  final String className;
  final String when;

  /// Another decision is on its way.
  final bool isSubmitting;
  final VoidCallback onKeep;
  final VoidCallback onRemove;

  /// The decision on its way for him.
  final ServantJoinedByLinkAction? busyAction;

  const ServantJoinedByLinkCard({
    required this.request,
    required this.className,
    required this.when,
    required this.isSubmitting,
    required this.onKeep,
    required this.onRemove,
    this.busyAction,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final textTheme = TextTheme.of(context);
    final id = request.id;
    final isBusy = busyAction != null || isSubmitting;
    final isInClassData = request.joinedAsChurchAdminPerson;
    final initial = request.typedName.firstLetter ?? '';
    final detail = request.written?.summaryIn(texts) ?? '';

    return Card.outlined(
      key: ServantJoinedByLinkCardKeys.selfFor(id),
      color: colorScheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              spacing: 8,
              children: [
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colorScheme.secondaryContainer,
                    shape: const StadiumBorder(),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      texts.notebookRequests.joinedByLink.title,
                      key: ServantJoinedByLinkCardKeys.titleFor(id),
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  when,
                  key: ServantJoinedByLinkCardKeys.whenFor(id),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Row(
              spacing: 10,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      initial,
                      style: textTheme.titleSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        request.typedName,
                        key: ServantJoinedByLinkCardKeys.personNameFor(id),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        className,
                        key: ServantJoinedByLinkCardKeys.classNameFor(id),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text(
              texts.notebookRequests.joinedByLink.note,
              key: ServantJoinedByLinkCardKeys.noteFor(id),
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (detail.isNotEmpty)
              Text(
                detail,
                key: ServantJoinedByLinkCardKeys.detailFor(id),
                style: textTheme.bodyMedium,
              ),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: isInClassData
                    ? notebookColors.successContainer
                    : notebookColors.warningContainer,
                shape: const StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                child: Text(
                  isInClassData
                      ? texts.notebookRequests.joinedByLink.inClassData
                      : texts.notebookRequests.joinedByLink.notInClassData,
                  key: ServantJoinedByLinkCardKeys.tagFor(id),
                  style: textTheme.labelMedium?.copyWith(
                    color: isInClassData
                        ? notebookColors.onSuccessContainer
                        : notebookColors.onWarningContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: FilledButton(
                    key: ServantJoinedByLinkCardKeys.keepButtonFor(id),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, _minButtonHeight),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 12,
                      ),
                    ),
                    onPressed: isBusy ? null : onKeep,
                    child: ServantProgressButtonLabel(
                      label: texts.notebookRequests.joinedByLink.keep,
                      isInProgress:
                          busyAction == ServantJoinedByLinkAction.keep,
                      progressKey: ServantJoinedByLinkCardKeys.keepProgressFor(
                        id,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    key: ServantJoinedByLinkCardKeys.removeButtonFor(id),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, _minButtonHeight),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 12,
                      ),
                      foregroundColor: colorScheme.error,
                      side: BorderSide(
                        color: isBusy
                            ? colorScheme.outlineVariant
                            : colorScheme.error,
                      ),
                    ),
                    onPressed: isBusy ? null : onRemove,
                    child: ServantProgressButtonLabel(
                      label: texts.notebookRequests.joinedByLink.remove,
                      isInProgress:
                          busyAction == ServantJoinedByLinkAction.remove,
                      progressKey:
                          ServantJoinedByLinkCardKeys.removeProgressFor(
                            id,
                          ),
                      progressColor: colorScheme.error,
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

enum ServantJoinedByLinkAction { keep, remove }

abstract final class ServantJoinedByLinkCardKeys extends WidgetKeys {
  static Key selfFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #selfFor, requestId));
  static Key titleFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #titleFor, requestId));
  static Key personNameFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #personNameFor, requestId));
  static Key classNameFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #classNameFor, requestId));
  static Key whenFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #whenFor, requestId));
  static Key noteFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #noteFor, requestId));
  static Key detailFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #detailFor, requestId));
  static Key tagFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #tagFor, requestId));
  static Key keepButtonFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #keepButtonFor, requestId));
  static Key removeButtonFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #removeButtonFor, requestId));
  static Key keepProgressFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #keepProgressFor, requestId));
  static Key removeProgressFor(String requestId) =>
      ValueKey((ServantJoinedByLinkCardKeys, #removeProgressFor, requestId));
}
