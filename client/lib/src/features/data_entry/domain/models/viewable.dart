import 'package:material_ui/material_ui.dart';

@immutable
abstract class Viewable {
  String get name;
  Color? get color => null;
  String? get distinguishingDetail => null;
  const Viewable();
  Future<String?> getSecondLine() async => null;
}
