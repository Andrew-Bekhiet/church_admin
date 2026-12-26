import 'package:material_ui/material_ui.dart';

/// Neighbouring colours stay apart for colour-blind readers, and each has a
/// 3:1 contrast with the card it is drawn on.
class ServedStudyYearColors extends ThemeExtension<ServedStudyYearColors> {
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

  final List<Color> colors;

  const ServedStudyYearColors({required this.colors});

  factory ServedStudyYearColors.forBrightness(Brightness brightness) =>
      ServedStudyYearColors(
        colors: switch (brightness) {
          Brightness.light => _light,
          Brightness.dark => _dark,
        },
      );

  factory ServedStudyYearColors.of(BuildContext context) =>
      Theme.of(context).extension<ServedStudyYearColors>() ??
      ServedStudyYearColors.forBrightness(Theme.of(context).brightness);

  @override
  ServedStudyYearColors copyWith({List<Color>? colors}) =>
      ServedStudyYearColors(colors: colors ?? this.colors);

  @override
  ServedStudyYearColors lerp(ServedStudyYearColors? other, double t) {
    if (other == null) return this;

    return ServedStudyYearColors(
      colors: [
        for (final (index, color) in colors.indexed)
          Color.lerp(color, other.colors.elementAtOrNull(index), t) ?? color,
      ],
    );
  }
}
