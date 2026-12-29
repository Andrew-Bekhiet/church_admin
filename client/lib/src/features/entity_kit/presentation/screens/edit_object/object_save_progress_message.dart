import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_progress.dart';
import 'package:church_admin/src/features/entity_kit/presentation/utils/object_save_progress_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ObjectSaveProgressMessage extends StatelessWidget {
  final StateStreamable<ObjectSaveProgress> progress;

  const ObjectSaveProgressMessage({required this.progress, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StateStreamable<ObjectSaveProgress>, ObjectSaveProgress>(
      bloc: progress,
      builder: (context, progress) => Row(
        children: [
          Expanded(
            child: Text(
              progress.messageIn(Translations.of(context)),
              key: ObjectSaveProgressMessageKeys.message,
            ),
          ),
          CircularProgressIndicator(
            value: switch (progress) {
              UploadingObjectPhoto(:final progress) => progress,
              NotSavingObject() ||
              AwaitingObjectMoveConfirmation() ||
              DeletingObject() ||
              SavingObject() => null,
            },
          ),
        ],
      ),
    );
  }
}

abstract final class ObjectSaveProgressMessageKeys extends WidgetKeys {
  static const Key message = ValueKey((
    ObjectSaveProgressMessageKeys,
    #message,
  ));
}
