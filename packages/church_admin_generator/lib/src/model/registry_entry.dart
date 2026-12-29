import 'package:church_admin_generator/src/model/label.dart';

final class RegistryEntry {
  final String typeName;
  final Label label;
  final bool isEnum;
  final String? keyFieldMemberName;

  String get memberName {
    final lowerFirst = typeName[0].toLowerCase() + typeName.substring(1);

    return lowerFirst == 'class' ? r'$class' : lowerFirst;
  }

  const RegistryEntry({
    required this.typeName,
    required this.label,
    required this.isEnum,
    this.keyFieldMemberName,
  });
}
