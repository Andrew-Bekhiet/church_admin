import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class VersesDayPreview extends StatelessWidget {
  final String words;
  final String? message;
  final bool isOwn;

  const VersesDayPreview({
    required this.words,
    this.isOwn = false,
    this.message,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookVerses;
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          isOwn ? texts.sheet.previewOwn : texts.sheet.previewMember,
          key: VersesDayPreviewKeys.title,
          style: textTheme.titleSmall,
        ),
        Card.outlined(
          margin: EdgeInsets.zero,
          color: ColorScheme.of(context).surfaceContainerLowest,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  words,
                  key: VersesDayPreviewKeys.verses,
                  style: textTheme.titleMedium,
                ),
                if (message case final message?)
                  Text(
                    message,
                    key: VersesDayPreviewKeys.message,
                    style: textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

abstract final class VersesDayPreviewKeys extends WidgetKeys {
  static const Key title = ValueKey((VersesDayPreviewKeys, #title));
  static const Key verses = ValueKey((VersesDayPreviewKeys, #verses));
  static const Key message = ValueKey((VersesDayPreviewKeys, #message));
}
