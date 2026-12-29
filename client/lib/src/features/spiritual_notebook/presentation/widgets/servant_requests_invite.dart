import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_invite_link_card.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The invite link of one of the servant's classes, on top of «الطلبات»: a
/// class picker when he has several, then the link once he makes it. A person
/// who joins from it is in the class at once.
class ServantRequestsInvite extends StatelessWidget {
  // The size a button gives its icon.
  static const double _iconSize = 18;

  final List<CoreCohort> classes;
  final CoreCohort selected;

  /// The link made for [selected] on this screen, if any.
  final CohortInvite? invite;
  final ValueChanged<CoreCohort> onSelectClass;

  /// Null while another action is on its way.
  final VoidCallback? onCreate;

  /// The link for [selected] is being made.
  final bool isCreating;
  final ValueChanged<String> onCopy;
  final ValueChanged<String> onShare;

  const ServantRequestsInvite({
    required this.classes,
    required this.selected,
    required this.invite,
    required this.onSelectClass,
    required this.onCreate,
    required this.onCopy,
    required this.onShare,
    this.isCreating = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRequests;
    final localizations = MaterialLocalizations.of(context);
    final link = invite?.shareableOn(CohortInvite.appLinkDomain);
    final lastDay = switch (invite?.expiresAt) {
      final expiresAt? => CairoDay.of(expiresAt),
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (classes.length > 1)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cohort in classes)
                ChoiceChip(
                  key: ServantRequestsInviteKeys.classFor(cohort.id),
                  label: Text(cohort.name),
                  selected: cohort.id == selected.id,
                  onSelected: (_) => onSelectClass(cohort),
                ),
            ],
          ),
        if (link != null)
          ServantInviteLinkCard(
            className: selected.name,
            link: link,
            expiresText: [
              texts.invite.joinsDirectly,
              if (lastDay case CairoDay(:final year, :final month, :final day))
                texts.invite.validUntil(
                  date: localizations.formatShortMonthDay(
                    DateTime.utc(year, month, day),
                  ),
                ),
            ].join(' · '),
            onCopy: () => onCopy(link),
            onShare: () => onShare(link),
          )
        else
          FilledButton.tonalIcon(
            key: ServantRequestsInviteKeys.createButton,
            onPressed: onCreate,
            icon: isCreating
                ? const ServantInlineProgress(
                    progressKey: ServantRequestsInviteKeys.progress,
                    dimension: _iconSize,
                  )
                : const Icon(Symbols.qr_code_2),
            label: Text(texts.invite.create(className: selected.name)),
          ),
      ],
    );
  }
}

abstract final class ServantRequestsInviteKeys extends WidgetKeys {
  static const Key createButton = ValueKey(
    (ServantRequestsInviteKeys, #createButton),
  );

  static const Key progress = ValueKey(
    (ServantRequestsInviteKeys, #progress),
  );

  static Key classFor(String cohortId) =>
      ValueKey((ServantRequestsInviteKeys, #classFor, cohortId));
}
