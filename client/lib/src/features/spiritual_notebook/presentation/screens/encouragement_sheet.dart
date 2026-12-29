import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_message_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_message_error.dart';
import 'package:material_ui/material_ui.dart';

/// Writes an encouragement; gives back its text (empty: the stage's
/// template), or null when the servant goes back.
class EncouragementSheet extends StatefulWidget {
  static final List<String> presetIdeas = [
    t.notebookClass.encouragement.idea.weMissYou,
    t.notebookClass.encouragement.idea.blessing,
    t.notebookClass.encouragement.idea.prayAgain,
  ];

  static Future<String?> show(
    BuildContext context, {
    required String title,
  }) => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => EncouragementSheet(title: title),
  );

  /// Names whom it goes to: «تشجيع لـ مينا», «تشجيع لكل اللي محتاجين تشجيع».
  final String title;

  const EncouragementSheet({required this.title, super.key});

  @override
  State<EncouragementSheet> createState() => _EncouragementSheetState();
}

class _EncouragementSheetState extends State<EncouragementSheet> {
  final _form = ServantMessageFormController(
    maxLength: ServantMessageFormController.encouragementMaxLength,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        top: 4,
        end: 20,
        bottom: 20 + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            widget.title,
            key: EncouragementSheetKeys.title,
            style: textTheme.titleLarge,
          ),
          Text(
            texts.notebookClass.encouragement.hint,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          for (final (index, idea) in EncouragementSheet.presetIdeas.indexed)
            OutlinedButton(
              key: EncouragementSheetKeys.presetFor(index),
              onPressed: () => _form.text.setValue(idea),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: Text(idea),
            ),
          AdvancedTextInput<ServantMessageError>(
            key: EncouragementSheetKeys.textField,
            field: _form.text,
            translateError: (error) =>
                texts.notebook.messageError(error: error),
            labelText: texts.notebookClass.encouragement.ownWords,
            maxLength: ServantMessageFormController.encouragementMaxLength,
            maxLines: 3,
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: EncouragementSheetKeys.sendButton,
                  onPressed: () => unawaited(_send()),
                  child: Text(texts.notebookClass.encouragement.send),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  key: EncouragementSheetKeys.backButton,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.onSurface,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(texts.notebook.actions.back),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    if (!await _form.validate() || !mounted) return;
    Navigator.of(context).pop(_form.trimmedText ?? '');
  }

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
}

abstract final class EncouragementSheetKeys extends WidgetKeys {
  static const Key title = ValueKey((EncouragementSheetKeys, #title));
  static const Key textField = ValueKey((EncouragementSheetKeys, #textField));
  static const Key sendButton = ValueKey((EncouragementSheetKeys, #sendButton));
  static const Key backButton = ValueKey((EncouragementSheetKeys, #backButton));

  static Key presetFor(int index) =>
      ValueKey((EncouragementSheetKeys, #presetFor, index));
}
