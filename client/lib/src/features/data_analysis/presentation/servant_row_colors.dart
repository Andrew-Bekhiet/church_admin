import 'package:material_ui/material_ui.dart';

/// Neighbouring colours stay apart for colour-blind readers, and each has a
/// 3:1 contrast with the card it is drawn on.
abstract final class ServantRowColors {
  static const List<Color> _light = [
    Color(0xFF995E1E),
    Color(0xFF714488),
    Color(0xFF3A8F4A),
    Color(0xFF9B4253),
    Color(0xFF275F93),
    Color(0xFF6B690D),
    Color(0xFF904881),
  ];

  static const List<Color> _dark = [
    Color(0xFFC97B36),
    Color(0xFFA57AC4),
    Color(0xFF5EB26D),
    Color(0xFFB95E60),
    Color(0xFF3D8DDC),
    Color(0xFF99A127),
    Color(0xFFB65D91),
  ];

  static List<Color> of(BuildContext context) =>
      switch (Theme.of(context).brightness) {
        Brightness.light => _light,
        Brightness.dark => _dark,
      };
}
