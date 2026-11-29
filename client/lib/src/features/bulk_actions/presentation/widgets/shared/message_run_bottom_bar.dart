import 'package:material_ui/material_ui.dart';

class MessageRunBottomBar extends StatelessWidget {
  final Widget child;

  const MessageRunBottomBar({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            top: BorderSide(color: ColorScheme.of(context).outlineVariant),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              top: 12,
              bottom: 20,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
