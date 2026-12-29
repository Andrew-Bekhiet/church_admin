import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_arabic_literals/avoid_arabic_literals_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_assignment_in_argument/avoid_assignment_in_argument_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_date_time_now_in_tests/avoid_date_time_now_in_tests_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_finders_by_content/avoid_finders_by_content_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_nested_cascade/avoid_nested_cascade_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_part_directives/avoid_part_directives_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_private_widget_classes/avoid_private_widget_classes_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_returning_closures/avoid_returning_closures_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_service_locator/avoid_service_locator_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_verify_only_tests/avoid_verify_only_tests_rule.dart';
import 'package:church_admin_lints/src/rules/copy_every_form_field/copy_every_form_field_rule.dart';
import 'package:church_admin_lints/src/rules/dispose_last/dispose_last_rule.dart';
import 'package:church_admin_lints/src/rules/dispose_returns_void/dispose_returns_void_rule.dart';
import 'package:church_admin_lints/src/rules/doc_comment_on_private_member/doc_comment_on_private_member_rule.dart';
import 'package:church_admin_lints/src/rules/known_source_folders/known_source_folders_rule.dart';
import 'package:church_admin_lints/src/rules/layer_imports/layer_imports_rule.dart';
import 'package:church_admin_lints/src/rules/max_file_lines/max_file_lines_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_bloc_test/prefer_bloc_test_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_enum_over_string_literals/prefer_enum_over_string_literals_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_stadium_border/prefer_stadium_border_rule.dart';
import 'package:church_admin_lints/src/rules/widget_key_value/widget_key_value_rule.dart';
import 'package:church_admin_lints/src/rules/widget_keys_last/widget_keys_last_rule.dart';

abstract final class HouseRules {
  static List<HouseRule> all(LintOptionsLoader optionsLoader) => [
    AvoidNestedCascadeRule(optionsLoader: optionsLoader),
    DisposeLastRule(optionsLoader: optionsLoader),
    DisposeReturnsVoidRule(optionsLoader: optionsLoader),
    WidgetKeysLastRule(optionsLoader: optionsLoader),
    AvoidPrivateWidgetClassesRule(optionsLoader: optionsLoader),
    AvoidReturningClosuresRule(optionsLoader: optionsLoader),
    AvoidAssignmentInArgumentRule(optionsLoader: optionsLoader),
    PreferStadiumBorderRule(optionsLoader: optionsLoader),
    MaxFileLinesRule(optionsLoader: optionsLoader),
    WidgetKeyValueRule(optionsLoader: optionsLoader),
    AvoidDateTimeNowInTestsRule(optionsLoader: optionsLoader),
    PreferBlocTestRule(optionsLoader: optionsLoader),
    AvoidVerifyOnlyTestsRule(optionsLoader: optionsLoader),
    DocCommentOnPrivateMemberRule(optionsLoader: optionsLoader),
    AvoidPartDirectivesRule(optionsLoader: optionsLoader),
    PreferEnumOverStringLiteralsRule(optionsLoader: optionsLoader),
    CopyEveryFormFieldRule(optionsLoader: optionsLoader),
    AvoidFindersByContentRule(optionsLoader: optionsLoader),
    LayerImportsRule(optionsLoader: optionsLoader),
    KnownSourceFoldersRule(optionsLoader: optionsLoader),
    AvoidArabicLiteralsRule(optionsLoader: optionsLoader),
    AvoidServiceLocatorRule(optionsLoader: optionsLoader),
  ];
}
