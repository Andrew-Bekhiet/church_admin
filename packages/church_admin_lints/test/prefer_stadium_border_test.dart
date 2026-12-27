// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_stadium_border/prefer_stadium_border_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferStadiumBorderTest);
  });
}

@reflectiveTest
class PreferStadiumBorderTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      PreferStadiumBorderRule(optionsLoader: optionsLoader);

  Future<void> test_largeCircularBorderRadius() => assertLintAt(
    '''
import 'package:flutter/painting.dart';
final BorderRadius radius = BorderRadius.circular(999);
''',
    'BorderRadius.circular(999)',
  );

  Future<void> test_largeRadiusInsideBorderRadiusAll() => assertLintAt(
    '''
import 'package:flutter/painting.dart';
final BorderRadius radius = BorderRadius.all(Radius.circular(500));
''',
    'Radius.circular(500)',
  );

  Future<void> test_smallRadius() => assertNoDiagnostics('''
import 'package:flutter/painting.dart';
final BorderRadius radius = BorderRadius.circular(8);
''');

  Future<void> test_largeRadiusInsideAWidgetTree() => assertLintAt(
    '''
import 'package:flutter/widgets.dart';
class Pill extends StatelessWidget {
  const Pill({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(500)),
        ),
      ),
    ],
  );
}
''',
    'Radius.circular(500)',
  );

  Future<void> test_doubleRadiusInsideAConstDecoration() => assertLintAt(
    '''
import 'package:flutter/painting.dart';
const BorderRadius radius = BorderRadius.all(Radius.circular(100.0));
''',
    'Radius.circular(100.0)',
  );
}
