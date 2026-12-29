import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_progress.dart';

extension ObjectSaveProgressText on ObjectSaveProgress {
  String messageIn(Translations texts) {
    final messages = texts.entityKit.saveProgress;

    return switch (this) {
      UploadingObjectPhoto() => messages.uploadingPhoto,
      DeletingObject() => messages.deleting,
      NotSavingObject() ||
      AwaitingObjectMoveConfirmation() ||
      SavingObject() => messages.saving,
    };
  }
}
