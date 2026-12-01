import 'package:equatable/equatable.dart';

class ResolvedPersonInfo extends Equatable {
  static const String coreOnlyFallbackName = 'انضم من الأبلكيشن';

  final String personRef;
  final String displayName;
  final bool isCoreOnly;
  final String? phone;
  final String? birthDate;

  String get firstName {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return '';

    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initial {
    final trimmed = displayName.trim();

    return trimmed.isEmpty ? '؟' : trimmed.substring(0, 1);
  }

  @override
  List<Object?> get props => [
    personRef,
    displayName,
    isCoreOnly,
    phone,
    birthDate,
  ];

  const ResolvedPersonInfo({
    required this.personRef,
    required this.displayName,
    required this.isCoreOnly,
    this.phone,
    this.birthDate,
  });

  factory ResolvedPersonInfo.coreOnly(String personRef) => ResolvedPersonInfo(
    personRef: personRef,
    displayName: coreOnlyFallbackName,
    isCoreOnly: true,
  );
}
