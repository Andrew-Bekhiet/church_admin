import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_save_cubit.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/to_json.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_progress.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ObjectDeleteButton<T extends ViewableWithIDAndImage>
    extends StatelessWidget {
  final ObjectSaveCubit<T> saveCubit;
  final T savedObject;

  const ObjectDeleteButton({
    required this.saveCubit,
    required this.savedObject,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ObjectSaveCubit<T>, ObjectSaveProgress>(
      bloc: saveCubit,
      builder: (context, progress) => IconButton(
        key: ObjectDeleteButtonKeys.deleteButton,
        onPressed: switch (progress) {
          NotSavingObject() => () => _delete(context),
          AwaitingObjectMoveConfirmation() ||
          DeletingObject() ||
          SavingObject() ||
          UploadingObjectPhoto() => null,
        },
        icon: const Icon(Symbols.delete),
        tooltip: Translations.of(context).entityKit.editObject.delete,
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final texts = Translations.of(context).entityKit;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final iconColor = Theme.of(context).primaryIconTheme.color;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmationDialog(objectName: savedObject.name),
    );
    if (confirmed != true || !context.mounted) return;

    final bool deleted;
    try {
      deleted = await saveCubit.tryDeleteSavedObject();
    } on Exception catch (error, stackTrace) {
      if (!context.mounted) return;

      await LoggingService.I.showErrorDialogAndReport(
        context,
        LogRecord(
          error: error,
          stackTrace: stackTrace,
          data: {
            'objectType': '$T',
            'initialObject': switch (savedObject) {
              final ToJson serializable => serializable.toJson(),
              _ => savedObject.id,
            },
          },
        ),
      );

      return;
    }
    if (!deleted || !context.mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text(texts.editObject.deleted)),
            Icon(Symbols.done, color: iconColor),
          ],
        ),
      ),
    );

    navigator.pop();
    WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pop());
  }
}

abstract final class ObjectDeleteButtonKeys extends WidgetKeys {
  static const Key deleteButton = ValueKey((
    ObjectDeleteButtonKeys,
    #deleteButton,
  ));
}
