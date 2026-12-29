import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:church_admin_lints/src/rules/copy_every_form_field/member_reads.dart';

/// What a form passes to `registerFields` and `addSubform`. A subform that is
/// a plain `AdvancedFormController` only groups fields of the form itself, so
/// it holds nothing to copy.
class RegisteredFields extends RecursiveAstVisitor<void> {
  static const _registeringMethods = {'registerFields', 'addSubform'};
  static const _groupType = 'AdvancedFormController';

  static Map<FieldElement, AstNode> of(ClassDeclaration form) {
    final visitor = RegisteredFields._();
    form.accept(visitor);

    return visitor._placeByField;
  }

  final Map<FieldElement, AstNode> _placeByField = {};

  RegisteredFields._();

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_registeringMethods.contains(node.methodName.name)) {
      _addFieldsIn(node.argumentList.arguments.firstOrNull);
    }
    super.visitMethodInvocation(node);
  }

  void _addFieldsIn(AstNode? registered) {
    switch (registered) {
      case ListLiteral(:final elements):
        elements.forEach(_addFieldsIn);

      case SimpleIdentifier():
        final field = MemberReads.fieldReadBy(registered);
        if (field == null || _isGroup(field.type)) return;
        _placeByField.putIfAbsent(field, () => registered);
    }
  }

  bool _isGroup(DartType type) =>
      type is InterfaceType && type.element.name == _groupType;
}
