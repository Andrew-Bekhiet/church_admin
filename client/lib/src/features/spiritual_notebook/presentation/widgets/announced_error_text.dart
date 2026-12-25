import 'package:material_ui/material_ui.dart';

/// Why something was not taken, read out when it appears.
class AnnouncedErrorText extends StatelessWidget {
  final String error;
  final Key textKey;
  final TextAlign? textAlign;

  const AnnouncedErrorText(
    this.error, {
    required this.textKey,
    this.textAlign,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      error,
      key: textKey,
      style: TextTheme.of(
        context,
      ).bodyMedium?.copyWith(color: ColorScheme.of(context).error),
      textAlign: textAlign,
    ),
  );
}
