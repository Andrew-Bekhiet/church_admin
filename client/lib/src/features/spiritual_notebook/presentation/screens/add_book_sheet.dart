import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/add_book_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_stage.dart';
import 'package:material_ui/material_ui.dart';

/// «ضيف كتاب»: the priest fills in a Google Drive book; it gives back the
/// book, or null when he goes back.
class AddBookSheet extends StatefulWidget {
  static Future<AddBookSheetResult?> show(BuildContext context) =>
      showModalBottomSheet<AddBookSheetResult>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => const AddBookSheet(),
      );

  const AddBookSheet({super.key});

  @override
  State<AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends State<AddBookSheet> {
  final _form = AddBookFormController();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        top: 4,
        end: 20,
        bottom: 24 + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(texts.notebookLibrary.form.title, style: textTheme.titleLarge),
          AdvancedTextInput<AddBookError>(
            key: AddBookSheetKeys.driveUrlField,
            field: _form.driveUrl,
            translateError: (error) =>
                texts.notebookLibrary.form.error(error: error),
            labelText: texts.notebookLibrary.form.driveUrl,
            hintText: 'https://drive.google.com/file/d/...',
            keyboardType: TextInputType.url,
          ),
          AdvancedTextInput<AddBookError>(
            key: AddBookSheetKeys.titleField,
            field: _form.title,
            translateError: (error) =>
                texts.notebookLibrary.form.error(error: error),
            labelText: texts.notebookLibrary.form.bookTitle,
            maxLength: AddBookFormController.titleMaxLength,
          ),
          AdvancedTextInput<AddBookError>(
            key: AddBookSheetKeys.authorField,
            field: _form.author,
            translateError: (error) =>
                texts.notebookLibrary.form.error(error: error),
            labelText: texts.notebookLibrary.form.author,
            maxLength: AddBookFormController.authorMaxLength,
          ),
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AdvancedTextInput<AddBookError>(
                  key: AddBookSheetKeys.categoryField,
                  field: _form.category,
                  translateError: (error) =>
                      texts.notebookLibrary.form.error(error: error),
                  labelText: texts.notebookLibrary.form.category,
                  maxLength: AddBookFormController.categoryMaxLength,
                ),
              ),
              Expanded(
                child: AdvancedTextInput<AddBookError>(
                  key: AddBookSheetKeys.pagesField,
                  field: _form.pages,
                  translateError: (error) =>
                      texts.notebookLibrary.form.error(error: error),
                  labelText: texts.notebookLibrary.form.pages,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          AdvancedTextInput<AddBookError>(
            key: AddBookSheetKeys.noteField,
            field: _form.note,
            translateError: (error) =>
                texts.notebookLibrary.form.error(error: error),
            labelText: texts.notebookLibrary.form.note,
            maxLength: AddBookFormController.noteMaxLength,
            maxLines: 2,
          ),
          AdvancedFieldBuilder<Set<LibraryStage>, AddBookError>(
            field: _form.stages,
            builder: (_, state, _) => Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final stage in LibraryStage.values)
                  FilterChip(
                    key: AddBookSheetKeys.stageFor(stage),
                    label: Text(texts.notebookLibrary.form.stage(stage: stage)),
                    selected: state.value.contains(stage),
                    onSelected: (_) => _form.stages.toggleElement(stage),
                  ),
              ],
            ),
          ),
          Text(
            texts.notebookLibrary.form.stagesHint,
            style: textTheme.bodySmall,
          ),
          AdvancedFieldBuilder<bool, AddBookError>(
            field: _form.notify,
            builder: (_, state, _) => SwitchListTile(
              key: AddBookSheetKeys.notifySwitch,
              contentPadding: EdgeInsetsDirectional.zero,
              title: Text(texts.notebookLibrary.form.notify),
              subtitle: Text(texts.notebookLibrary.form.notifyHint),
              value: state.value,
              onChanged: _form.notify.getValueSetter(),
            ),
          ),
          AdvancedTextInput<AddBookError>(
            key: AddBookSheetKeys.notifyTextField,
            field: _form.notifyText,
            translateError: (error) =>
                texts.notebookLibrary.form.error(error: error),
            labelText: texts.notebookLibrary.form.notifyText,
            hintText: texts.notebookLibrary.form.defaultNotification,
            maxLength: AddBookFormController.notifyTextMaxLength,
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: AddBookSheetKeys.submitButton,
                  onPressed: () => unawaited(_submit()),
                  child: Text(texts.notebookLibrary.form.submit),
                ),
              ),
              Expanded(
                child: OutlinedButton(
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

  Future<void> _submit() async {
    final book = await _form.validatedBook();
    if (book == null || !mounted) return;
    Navigator.of(context).pop(book);
  }

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
}

abstract final class AddBookSheetKeys extends WidgetKeys {
  static const Key driveUrlField = ValueKey((AddBookSheetKeys, #driveUrlField));
  static const Key titleField = ValueKey((AddBookSheetKeys, #titleField));
  static const Key authorField = ValueKey((AddBookSheetKeys, #authorField));
  static const Key categoryField = ValueKey((AddBookSheetKeys, #categoryField));
  static const Key pagesField = ValueKey((AddBookSheetKeys, #pagesField));
  static const Key noteField = ValueKey((AddBookSheetKeys, #noteField));
  static const Key notifySwitch = ValueKey((AddBookSheetKeys, #notifySwitch));
  static const Key notifyTextField = ValueKey(
    (AddBookSheetKeys, #notifyTextField),
  );
  static const Key submitButton = ValueKey((AddBookSheetKeys, #submitButton));

  static Key stageFor(LibraryStage stage) =>
      ValueKey((AddBookSheetKeys, #stageFor, stage));
}
