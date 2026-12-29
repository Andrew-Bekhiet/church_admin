import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_save_progress.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ObjectSaveProgressMessage extends StatelessWidget {
  final StateStreamable<ObjectSaveProgress> progress;

  const ObjectSaveProgressMessage({required this.progress, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StateStreamable<ObjectSaveProgress>, ObjectSaveProgress>(
      bloc: progress,
      builder: (_, progress) => Row(
        children: [
          Expanded(
            child: Text(
              progress.message,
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
