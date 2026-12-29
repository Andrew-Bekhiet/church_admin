import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:material_ui/material_ui.dart';

/// A setting with its switch; while the Core is asked to change it, a spinner
/// stands in the switch's place.
class ServantSettingTile extends StatelessWidget {
  static const double _switchWidth = 52;

  final Widget title;
  final Widget? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isSaving;

  /// The spinner's key.
  final Key progressKey;

  /// The row's key, on whichever tile it is.
  final Key tileKey;

  const ServantSettingTile({
    required this.title,
    required this.value,
    required this.onChanged,
    required this.isSaving,
    required this.progressKey,
    required this.tileKey,
    this.subtitle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!isSaving) {
      return SwitchListTile(
        key: tileKey,
        title: title,
        subtitle: subtitle,
        value: value,
        onChanged: onChanged,
      );
    }

    return ListTile(
      key: tileKey,
      title: title,
      subtitle: subtitle,
      trailing: SizedBox(
        width: _switchWidth,
        height: kMinInteractiveDimension,
        child: Center(
          child: ServantInlineProgress(progressKey: progressKey),
        ),
      ),
    );
  }
}
