import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits_in_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:material_ui/material_ui.dart';

class OwnAnswerCard extends StatelessWidget {
  final OwnAnswer answer;
  final VoidCallback onTap;

  const OwnAnswerCard({required this.answer, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Card.outlined(
      key: OwnAnswerCardKeys.selfFor(answer.day, answer.itemKey),
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Text(
                  [
                        CairoDay.tryParseWire(answer.day)?.dayAndMonth ??
                            answer.day.withArabicDigits,
                        texts.notebookAnswers.visibility(
                          visibility: answer.visibility,
                        ),
                      ]
                      .where((part) => part.isNotEmpty)
                      .join(texts.notebook.listSeparator),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(answer.questionText, style: textTheme.titleSmall),
                if (answer.verse case final verse?)
                  Text(verse.inWords, style: textTheme.labelLarge),
                if (answer.text.isNotEmpty) Text(answer.text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class OwnAnswerCardKeys extends WidgetKeys {
  static Key selfFor(String day, String itemKey) =>
      ValueKey((OwnAnswerCardKeys, #selfFor, day, itemKey));
}
