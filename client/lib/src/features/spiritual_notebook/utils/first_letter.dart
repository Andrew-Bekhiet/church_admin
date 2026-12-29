import 'package:material_ui/material_ui.dart';

extension FirstLetter on String {
  /// What the circle of a name shows; none for a blank name.
  String? get firstLetter => trim().characters.firstOrNull;
}
