import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_empty_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class OwnAnswersEmptyView extends StatelessWidget {
  final OwnAnswersEmptyReason reason;
  final bool isAllRead;

  const OwnAnswersEmptyView({
    required this.reason,
    required this.isAllRead,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAnswers;

    return switch (reason) {
      OwnAnswersEmptyReason.nothingWritten => CoreStatusView(
        key: OwnAnswersEmptyViewKeys.nothingWritten,
        icon: Symbols.edit_note,
        title: texts.own.nothingWrittenTitle,
        subtitle: texts.own.nothingWrittenHint,
      ),
      OwnAnswersEmptyReason.nothingUnderChip => CoreStatusView(
        key: OwnAnswersEmptyViewKeys.nothingUnderChip,
        icon: Symbols.edit_note,
        title: texts.own.nothingUnderChipTitle,
        subtitle: isAllRead
            ? texts.own.nothingUnderChipHint
            : texts.own.searchedReceivedOnly,
      ),
      OwnAnswersEmptyReason.nothingFound => CoreStatusView(
        key: OwnAnswersEmptyViewKeys.nothingFound,
        icon: Symbols.search_off,
        title: texts.own.nothingFoundTitle,
        subtitle: isAllRead
            ? texts.own.nothingFoundHint
            : texts.own.searchedReceivedOnly,
      ),
    };
  }
}

abstract final class OwnAnswersEmptyViewKeys extends WidgetKeys {
  static const Key nothingWritten = ValueKey(
    (OwnAnswersEmptyViewKeys, #nothingWritten),
  );
  static const Key nothingUnderChip = ValueKey(
    (OwnAnswersEmptyViewKeys, #nothingUnderChip),
  );
  static const Key nothingFound = ValueKey(
    (OwnAnswersEmptyViewKeys, #nothingFound),
  );
}
