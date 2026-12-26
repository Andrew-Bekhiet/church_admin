import 'package:material_ui/material_ui.dart';

class MeetingActionButton extends StatelessWidget {
  static const double _spinnerSize = 18;

  final String label;
  final IconData icon;
  final bool isRunning;
  final VoidCallback? onPressed;

  const MeetingActionButton({
    required this.label,
    required this.icon,
    required this.isRunning,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = ColorScheme.of(context).onSurface;

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        iconColor: foreground,
      ),
      onPressed: onPressed,
      icon: isRunning
          ? const SizedBox.square(
              dimension: _spinnerSize,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon),
      label: Text(label),
    );
  }
}
