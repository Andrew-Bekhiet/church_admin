import 'package:material_ui/material_ui.dart';

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

ScaffoldMessengerState get scaffoldMessenger =>
    scaffoldMessengerKey.currentState ??
    (throw StateError('The app scaffold messenger is not mounted'));
