import 'package:material_ui/material_ui.dart';

/// One tab's label, shrunk to its tab where the tabs share the width.
class ServantClassTabLabel extends StatelessWidget {
  final bool isShrunkToFit;
  final Widget child;

  const ServantClassTabLabel({
    required this.isShrunkToFit,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return isShrunkToFit
        ? FittedBox(fit: BoxFit.scaleDown, child: child)
        : child;
  }
}
