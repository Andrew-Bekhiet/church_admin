import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_verses_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/verse_split_preview.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/verses_day_preview.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class SplitVersesOutcome extends StatelessWidget {
  final VerseSplitState state;
  final VoidCallback onRetry;

  final CairoDay? recountedFrom;
  final String? bookName;
  final String? message;
  final bool isOwn;
  final CairoDay? endsOn;

  const SplitVersesOutcome({
    required this.state,
    required this.onRetry,
    this.isOwn = false,
    this.recountedFrom,
    this.bookName,
    this.message,
    this.endsOn,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (recountedFrom case final from?)
          Text(
            texts.notebookVerses.split.recounted(
              day: from.dayInWordsFrom(CairoDay.today()),
            ),
            key: RuleVersesSheetKeys.recounted,
          ),
        VerseSplitPreview(state: state, onRetry: onRetry, endsOn: endsOn),
        if (state case VerseSplitCounted(:final choice, :final split))
          if (split.days.firstOrNull case final day?)
            VersesDayPreview(
              words: DayVerses(
                book: choice.book,
                bookName: bookName,
                chapter: choice.chapter,
                fromVerse: day.fromVerse,
                toVerse: day.toVerse,
              ).passageIn(texts),
              message: message,
              isOwn: isOwn,
            ),
      ],
    );
  }
}
