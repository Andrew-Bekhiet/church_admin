import 'package:material_ui/material_ui.dart';

extension ColorArgbValue on Color {
  static const double _maxChannelValue = 255;
  static const int _byteMask = 0xff;
  static const int _alphaShift = 24;
  static const int _redShift = 16;
  static const int _greenShift = 8;

  static int _floatToInt8(double x) {
    return (x * _maxChannelValue).round() & _byteMask;
  }

  int get argbValue {
    return _floatToInt8(a) << _alphaShift |
        _floatToInt8(r) << _redShift |
        _floatToInt8(g) << _greenShift |
        _floatToInt8(b) << 0;
  }
}
