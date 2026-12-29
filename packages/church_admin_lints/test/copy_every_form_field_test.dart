// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/copy_every_form_field/copy_every_form_field_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CopyEveryFormFieldTest);
  });
}

@reflectiveTest
class CopyEveryFormFieldTest extends HouseRuleTestBase {
  static const _forms = '''
class AdvancedFieldController<T> {
  T get fieldValue => throw 0;
}

class AdvancedFormController {
  void registerFields(List<AdvancedFieldController<Object?>> fields) {}
  void addSubform(AdvancedFormController form) {}
}

class Area {
  final String name;
  final String? color;
  const Area(this.name, [this.color]);
}

abstract class ObjectForm extends AdvancedFormController {
  final photo = AdvancedFieldController<String>();
  final name = AdvancedFieldController<String>();
  Area toObject();
}
''';

  @override
  String get ruleSettings =>
      '{copying_methods: [toObject, applyTo], saved_apart: [photo]}';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      CopyEveryFormFieldRule(optionsLoader: optionsLoader);

  Future<void> test_registeredFieldThatIsNeverCopied() =>
      assertDiagnosticsInRanges(
        '''
$_forms
class AreaForm extends ObjectForm {
  final color = AdvancedFieldController<String?>();
  AreaForm() {
    registerFields([photo, name, [!color!]]);
  }
  @override
  Area toObject() => Area(name.fieldValue);
}
''',
        messageContainsAll: ["'color'", "never read by 'toObject'"],
      );

  Future<void> test_inheritedFieldThatIsNeverCopied() =>
      assertDiagnosticsInRanges('''
$_forms
class AreaForm extends ObjectForm {
  AreaForm() {
    registerFields([photo, [!name!]]);
  }
  @override
  Area toObject() => const Area('');
}
''');

  Future<void> test_sectionThatIsNeverCopied() => assertDiagnosticsInRanges(
    '''
$_forms
class ColorSection extends AdvancedFormController {
  final color = AdvancedFieldController<String?>();
  ColorSection() {
    registerFields([color]);
  }
  Area applyTo(Area area) => Area(area.name, color.fieldValue);
}

class AreaForm extends ObjectForm {
  final shades = ColorSection();
  AreaForm() {
    registerFields([photo, name]);
    addSubform([!shades!]);
  }
  @override
  Area toObject() => Area(name.fieldValue);
}
''',
    messageContainsAll: ["'shades'"],
  );

  Future<void> test_declaredFieldThatIsNeverRegistered() =>
      assertDiagnosticsInRanges(
        '''
$_forms
class AreaForm extends ObjectForm {
  final [!color = AdvancedFieldController<String?>()!];
  AreaForm() {
    registerFields([photo, name]);
  }
  @override
  Area toObject() => Area(name.fieldValue, color.fieldValue);
}
''',
        messageContainsAll: ['never registered'],
      );

  Future<void> test_inheritedFieldThatIsCopiedButNeverRegistered() =>
      assertDiagnosticsInRanges('''
$_forms
class AreaForm extends ObjectForm {
  AreaForm() {
    registerFields([photo]);
  }
  @override
  Area toObject() => Area([!name!].fieldValue);
}
''');

  Future<void> test_oneFieldNeverCopiedAndAnotherNeverRegistered() =>
      assertDiagnosticsInRanges('''
$_forms
class AreaForm extends ObjectForm {
  final color = AdvancedFieldController<String?>();
  final /*[0*/shade = AdvancedFieldController<String?>()/*0]*/;
  AreaForm() {
    registerFields([photo, name, /*[1*/color/*1]*/]);
  }
  @override
  Area toObject() => Area(name.fieldValue);
}
''');

  Future<void> test_everyFieldRegisteredAndCopied() => assertNoDiagnostics('''
$_forms
class AreaForm extends ObjectForm {
  final color = AdvancedFieldController<String?>();
  AreaForm() {
    registerFields([photo, name, color]);
  }
  @override
  Area toObject() => Area(name.fieldValue, color.fieldValue);
}
''');

  Future<void> test_fieldsCopiedThroughOtherMembers() => assertNoDiagnostics('''
$_forms
class AreaForm extends ObjectForm {
  final color = AdvancedFieldController<String?>();
  String? get _shownColor => _valueOf(this.color);
  AreaForm() {
    registerFields([photo, name, color]);
  }
  @override
  Area toObject() => Area(_editedName(), _shownColor);
  String _editedName() => name.fieldValue;
  String? _valueOf(AdvancedFieldController<String?> field) => field.fieldValue;
}
''');

  Future<void> test_groupOfTheFormsOwnFields() => assertNoDiagnostics('''
$_forms
class AreaForm extends ObjectForm {
  final color = AdvancedFieldController<String?>();
  final looks = AdvancedFormController();
  AreaForm() {
    registerFields([photo, name]);
    looks.registerFields([color]);
    addSubform(looks);
  }
  @override
  Area toObject() => Area(name.fieldValue, color.fieldValue);
}
''');

  Future<void> test_formThatReturnsNoObject() => assertNoDiagnostics('''
$_forms
class SearchForm extends AdvancedFormController {
  final text = AdvancedFieldController<String>();
  SearchForm() {
    registerFields([text]);
  }
}
''');
}
