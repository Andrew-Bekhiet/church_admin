import 'package:analysis_server_plugin/edit/change_builder/change_builder.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analysis_server_plugin/edit/fix/fix.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:church_admin_lints/src/rules/widget_key_value/widget_key_shape.dart';

class RecordWidgetKeyFix extends ResolvedCorrectionProducer {
  static const _message = 'Use ValueKey((<Widget>Keys, #member))';

  @override
  FixKind get fixKind => const FixKind(
    'church_admin_lints.fix.widget_key_value',
    DartFixKindPriority.standard,
    _message,
  );

  @override
  FixKind get multiFixKind => const FixKind(
    'church_admin_lints.fix.multi.widget_key_value',
    DartFixKindPriority.standard,
    '$_message everywhere in the file',
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  RecordWidgetKeyFix({required super.context});

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final variable = node.thisOrAncestorOfType<VariableDeclaration>();
    final initializer = variable?.initializer;
    final companion = variable?.thisOrAncestorOfType<ClassDeclaration>();
    final isStaticField = switch (variable?.parent?.parent) {
      FieldDeclaration(:final isStatic) => isStatic,
      _ => false,
    };
    if (variable == null ||
        initializer == null ||
        companion == null ||
        !isStaticField ||
        !WidgetKeyShape.isKeysCompanion(companion)) {
      return;
    }

    final className = companion.namePart.typeName.lexeme;
    await builder.addDartFileEdit(
      file,
      (builder) => builder.addSimpleReplacement(
        initializer.sourceRange,
        'ValueKey(($className, #${variable.name.lexeme}))',
      ),
    );
  }
}
