import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:equatable/equatable.dart';

sealed class ObjectSaveProgress extends Equatable {
  @override
  List<Object?> get props => const [];

  String get message => switch (this) {
    UploadingObjectPhoto() => t.entityKit.saveProgress.uploadingPhoto,
    DeletingObject() => t.entityKit.saveProgress.deleting,
    NotSavingObject() ||
    AwaitingObjectMoveConfirmation() ||
    SavingObject() => t.entityKit.saveProgress.saving,
  };

  const ObjectSaveProgress();
}

final class AwaitingObjectMoveConfirmation extends ObjectSaveProgress {
  const AwaitingObjectMoveConfirmation();
}

final class DeletingObject extends ObjectSaveProgress {
  const DeletingObject();
}

final class NotSavingObject extends ObjectSaveProgress {
  const NotSavingObject();
}

final class SavingObject extends ObjectSaveProgress {
  const SavingObject();
}

final class UploadingObjectPhoto extends ObjectSaveProgress {
  final double? progress;

  @override
  List<Object?> get props => [progress];

  const UploadingObjectPhoto({this.progress});
}
