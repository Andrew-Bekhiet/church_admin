import 'package:material_ui/material_ui.dart';

extension CalendarDialogSize on BuildContext {
  static const double _horizontalInset = 16;
  static const double _height = 410;

  Size get calendarDialogSize =>
      Size(MediaQuery.widthOf(this) - _horizontalInset, _height);
}
