import 'package:json_annotation/json_annotation.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

@JsonEnum(valueField: 'storedName')
enum UserType {
  human(storedName: 'human', icon: Symbols.person),
  fingerprintBot(
    storedName: 'fingerprint_bot',
    icon: Symbols.fingerprint,
  ),
  maintenanceBot(
    storedName: 'maintenance_bot',
    icon: Symbols.build,
  ),
  unknownNonHuman(
    storedName: 'unknown_non_human',
    icon: Symbols.smart_toy,
  );

  final String storedName;
  final IconData icon;

  bool get isHuman => this == UserType.human;

  bool get isAutomated => !isHuman;

  const UserType({
    required this.storedName,
    required this.icon,
  });
}
