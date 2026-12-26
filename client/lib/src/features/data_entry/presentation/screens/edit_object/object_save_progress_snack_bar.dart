import 'package:church_admin/church_admin.dart';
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
      listener: (context, progress) => _showWhileSaving(progress),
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
