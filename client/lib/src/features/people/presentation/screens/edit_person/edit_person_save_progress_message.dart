import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_save_progress.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class EditPersonSaveProgressMessage extends StatelessWidget {
  final ValueListenable<PersonSaveProgress> progress;

  const EditPersonSaveProgressMessage({required this.progress, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return ValueListenableBuilder<PersonSaveProgress>(
      valueListenable: progress,
      builder: (_, progress, _) => Row(
        children: [
          Expanded(
            child: Text(
              switch (progress) {
                UploadingPhoto() => texts.edit.uploadingPhoto,
                NotSaving() ||
                AwaitingMoveConfirmation() ||
                SavingPerson() => texts.edit.saving,
              },
              key: EditPersonSaveProgressMessageKeys.message,
            ),
          ),
          CircularProgressIndicator(
            value: switch (progress) {
              UploadingPhoto(:final progress) => progress,
              NotSaving() ||
              AwaitingMoveConfirmation() ||
              SavingPerson() => null,
            },
          ),
        ],
      ),
    );
  }
}

abstract final class EditPersonSaveProgressMessageKeys extends WidgetKeys {
  static const Key message = ValueKey((
    EditPersonSaveProgressMessageKeys,
    #message,
  ));
}
