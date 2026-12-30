import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_progress.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_progress_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ObjectSaveProgressSnackBar extends StatefulWidget {
  final StateStreamable<ObjectSaveProgress> progress;
  final Widget child;

  const ObjectSaveProgressSnackBar({
    required this.progress,
    required this.child,
    super.key,
  });

  @override
  State<ObjectSaveProgressSnackBar> createState() =>
      _ObjectSaveProgressSnackBarState();
}

class _ObjectSaveProgressSnackBarState
    extends State<ObjectSaveProgressSnackBar> {
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _snackBar;

  @override
  Widget build(BuildContext context) {
    return BlocListener<
      StateStreamable<ObjectSaveProgress>,
      ObjectSaveProgress
    >(
      bloc: widget.progress,
      listener: (_, progress) => _showWhileSaving(progress),
      child: widget.child,
    );
  }

  void _showWhileSaving(ObjectSaveProgress progress) {
    switch (progress) {
      case NotSavingObject() || AwaitingObjectMoveConfirmation():
        _snackBar?.close();
        _snackBar = null;

      case DeletingObject() || SavingObject() || UploadingObjectPhoto():
        _snackBar ??= _replaceSnackBarsWithSaveProgress();
    }
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>
  _replaceSnackBarsWithSaveProgress() {
    final messenger = ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..removeCurrentSnackBar();

    return messenger.showSnackBar(
      SnackBar(
        duration: const Duration(minutes: 30),
        content: ObjectSaveProgressMessage(progress: widget.progress),
      ),
    );
  }

  @override
  void dispose() {
    _snackBar?.close();
    super.dispose();
  }
}
