import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:material_ui/material_ui.dart';

abstract final class ColorPickerDialog {
  static Future<Color?> pick(
    BuildContext context, {
    required Color initial,
  }) async {
    final texts = Translations.of(context).entityKit;
    final themeData = Theme.of(context);
    final primaryColor = themeData.primaryColor;
    Color? pickedColor;

    final confirmed = await ColorPicker(
      color: initial,
      onColorChanged: (newColor) => pickedColor = newColor,
      title: Text(
        texts.colorPicker.title,
        style: themeData.textTheme.titleLarge,
      ),
      subheading: Text(
        texts.colorPicker.shade,
        style: themeData.textTheme.bodyLarge,
      ),
      tonalSubheading: Text(
        texts.colorPicker.tonalShade,
        style: themeData.textTheme.bodyLarge,
      ),
      spacing: 10,
      runSpacing: 10,
      borderRadius: 20,
      wheelDiameter: 165,
      enableTonalPalette: true,
      showColorCode: true,
      pickerTypeLabels: {
        ColorPickerType.custom: texts.colorPicker.presets,
        ColorPickerType.wheel: texts.colorPicker.advanced,
      },
      pickersEnabled: const <ColorPickerType, bool>{
        ColorPickerType.wheel: true,
        ColorPickerType.both: false,
        ColorPickerType.primary: false,
        ColorPickerType.accent: false,
        ColorPickerType.bw: false,
        ColorPickerType.custom: true,
        ColorPickerType.customSecondary: false,
      },
      customColorSwatchesAndNames: {
        for (final color in ColorTools.primaryAndAccentColors)
          color: ColorTools.nameThatColor(color),
        ColorTools.primarySwatch(primaryColor): ColorTools.nameThatColor(
          primaryColor,
        ),
      },
      copyPasteBehavior: const ColorPickerCopyPasteBehavior(
        copyButton: true,
        pasteButton: true,
        longPressMenu: true,
      ),
    ).showPickerDialog(context, barrierColor: Colors.black54);

    return confirmed ? pickedColor : null;
  }
}
