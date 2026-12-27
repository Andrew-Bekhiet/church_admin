class StringLiterals {
  int switchOnKind(String kind) {
    switch (kind) {
      // expect_lint: prefer_enum_over_string_literals
      case 'sms':
        return 1;
      default:
        return 0;
    }
  }

  int switchExpressionOnKind(String? kind) => switch (kind) {
    // expect_lint: prefer_enum_over_string_literals
    'sms' => 1,
    '' => 2,
    _ => 0,
  };

  bool ifCase(String kind) {
    // expect_lint: prefer_enum_over_string_literals
    if (kind case 'sms') return true;

    return false;
  }

  // expect_lint: prefer_enum_over_string_literals
  bool equalsLiteral(String kind) => kind == 'sms';

  // expect_lint: prefer_enum_over_string_literals
  bool differsFromLiteral(String kind) => 'sms' != kind;

  // expect_lint: prefer_enum_over_string_literals
  static const labels = <String, String>{'a': 'A', 'b': 'B', 'c': 'C'};

  static const twoLabels = <String, String>{'a': 'A', 'b': 'B'};
  static const untypedValues = <String, Object?>{'a': 1, 'b': 2, 'c': 3};

  bool comparesWithEmptyOrVariable(String kind, String other) =>
      kind == '' || kind != other;

  bool comparesNonString(Object kind) => kind == 'sms';

  bool comparesMemberOfExternalType(Uri uri) => uri.scheme == 'https';

  int switchesOnMemberOfExternalType(Uri uri) => switch (uri.scheme) {
    'https' => 1,
    _ => 0,
  };

  int switchesOnObjectPatternOfExternalType(Uri uri) => switch (uri) {
    Uri(scheme: 'https') => 1,
    _ => 0,
  };
}

class WireBoundary {
  final String kind;

  const WireBoundary(this.kind);

  factory WireBoundary.fromJson(Map<String, Object?> json) {
    final kind = json['kind'] as String;

    return WireBoundary(kind == 'a' ? 'b' : kind);
  }

  Map<String, String> toJson() => {'a': 'A', 'b': 'B', 'c': 'C'};
}
