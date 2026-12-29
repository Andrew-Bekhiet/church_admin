// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_enum_over_string_literals/prefer_enum_over_string_literals_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferEnumOverStringLiteralsTest);
  });
}

@reflectiveTest
class PreferEnumOverStringLiteralsTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => '''

    allowed:
      - lib/data/**
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      PreferEnumOverStringLiteralsRule(optionsLoader: optionsLoader);

  Future<void> test_switchStatementOnString() => assertDiagnosticsInRanges(
    '''
int f(String kind) {
  switch (kind) {
    case [!'sms'!]:
      return 1;
    default:
      return 0;
  }
}
''',
    messageContainsAll: ['stand in for a closed set'],
  );

  Future<void> test_switchExpressionOnNullableString() =>
      assertDiagnosticsInRanges('''
int f(String? kind) => switch (kind) {
  [!'sms'!] => 1,
  '' => 2,
  _ => 0,
};
''');

  Future<void> test_ifCase() => assertDiagnosticsInRanges('''
bool f(String kind) {
  if (kind case [!'sms'!]) return true;
  return false;
}
''');

  Future<void> test_insideRecordPattern() => assertDiagnosticsInRanges('''
int f(String a, int b) => switch ((a, b)) {
  ([!'sms'!], _) => 1,
  _ => 0,
};
''');

  Future<void> test_insideObjectPattern() => assertDiagnosticsInRanges('''
class Field {
  final String name;
  const Field(this.name);
}
int f(Field field) => switch (field) {
  Field(name: [!'id'!]) => 1,
  _ => 0,
};
''');

  Future<void> test_equalityWithLiteral() => assertDiagnosticsInRanges('''
bool f(String kind) => [!kind == 'sms'!];
''');

  Future<void> test_inequalityWithLiteralOnTheLeft() =>
      assertDiagnosticsInRanges('''
bool f(String kind) => [!'sms' != kind!];
''');

  Future<void> test_mapWithThreeLiteralKeys() => assertDiagnosticsInRanges('''
const labels = <String, String>[!{!]'a': 'A', 'b': 'B', 'c': 'C'};
''');

  Future<void> test_emptyStringAndInterpolation() => assertNoDiagnostics(r'''
bool f(String kind, String other) =>
    kind == '' || kind != other || kind == '$other';
int g(String kind) => switch (kind) {
  '' => 1,
  _ => 0,
};
''');

  Future<void> test_nonStringMatchedValue() => assertNoDiagnostics('''
int f(Object kind) => switch (kind) {
  'sms' => 1,
  _ => 0,
};
bool g(Object kind) => kind == 'sms';
''');

  Future<void> test_smallOrUntypedMaps() => assertNoDiagnostics('''
const two = <String, String>{'a': 'A', 'b': 'B'};
const wire = <String, Object?>{'a': 1, 'b': 2, 'c': 3};
const loose = <String, dynamic>{'a': 1, 'b': 2, 'c': 3};
const byInt = <int, String>{1: 'A', 2: 'B', 3: 'C'};
''');

  Future<void> test_mapPassedToMemberDeclaredOutsideThePackage() =>
      assertNoDiagnostics('''
import 'dart:convert';

String f(String a, String? b) => jsonEncode({'a': a, 'b': b, 'c': a});
String g(String a) => json.encode({'a': a, 'b': a, 'c': a});
''');

  Future<void> test_mapPassedToMemberOfThisPackage() =>
      assertDiagnosticsInRanges('''
int count(Map<String, String> labels) => labels.length;
int f() => count([!{!]'a': 'A', 'b': 'B', 'c': 'C'});
''');

  Future<void> test_mapNestedInsideJsonShapedLiteral() =>
      assertNoDiagnostics('''
Map<String, Object> f(String a) => {
  'id': a,
  'address': {
    'data': {'a': a, 'b': a, 'c': a},
  },
};
List<Map<String, Object?>> g(List<String> ids) => [
  for (final id in ids)
    {
      'id': id,
      'place': {'a': id, 'b': id, 'c': id},
    },
];
const nonNullableValues = <String, Object>{'a': 1, 'b': 2, 'c': 3};
''');

  Future<void> test_mapNestedInsideTypedLiteral() =>
      assertDiagnosticsInRanges('''
const byKind = <String, Map<String, String>>{
  'k': [!{!]'a': 'A', 'b': 'B', 'c': 'C'},
};
''');

  Future<void> test_memberOfTypeDeclaredOutsideThePackage() =>
      assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

bool ofAPackage(Text text) => text.data == 'https';
int switchOfAPackage(Text text) => switch (text.data) {
  'https' => 1,
  _ => 0,
};
bool ofTheSdk(Uri uri) => uri.toString() == 'https';
int switchOfTheSdk(Uri uri) => switch (uri.toString()) {
  'https' => 1,
  _ => 0,
};
''');

  Future<void> test_objectPatternFieldOfTypeDeclaredOutsideThePackage() =>
      assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

int f(Text text) => switch (text) {
  Text(data: 'https') => 1,
  _ => 0,
};
''');

  Future<void> test_wireBoundaryMethods() => assertNoDiagnostics('''
class Wire {
  final String kind;
  const Wire(this.kind);

  factory Wire.fromJson(Map<String, Object?> json) {
    final kind = json['kind'] as String;
    return Wire(kind == 'a' ? 'b' : kind);
  }

  Map<String, String> toJson() => {'a': 'A', 'b': 'B', 'c': 'C'};

  static Object? readValue(Map<Object?, Object?> map, String key) =>
      key == 'a' ? 1 : null;
}
''');

  Future<void> test_allowedFile() async {
    final file = newFile('$testPackageRootPath/lib/data/wire.dart', '''
bool f(String kind) => kind == 'sms';
''');
    await assertNoDiagnosticsInFile(file.path);
  }
}
