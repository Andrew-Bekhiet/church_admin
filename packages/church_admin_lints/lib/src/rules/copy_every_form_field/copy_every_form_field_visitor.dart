import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rule_base/type_checks.dart';
import 'package:church_admin_lints/src/rules/copy_every_form_field/member_reads.dart';
import 'package:church_admin_lints/src/rules/copy_every_form_field/registered_fields.dart';

class CopyEveryFormFieldVisitor extends SimpleAstVisitor<void> {
  static const _formType = 'AdvancedFormController';
  static const _fieldType = 'AdvancedFieldController';
  static const _neverRegistered =
      'never registered, so the form neither validates it nor notices that it '
      'changed.';

  final HouseRule _rule;
  final List<String> copyingMethods;
  final List<String> savedApart;

  CopyEveryFormFieldVisitor(
    this._rule, {
    required this.copyingMethods,
    required this.savedApart,
  });

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final form = node.declaredFragment?.element;
    if (form == null || form.isAbstract) return;
    if (!TypeChecks.isElementOrExtends(form, _formType)) return;

    final methods = node.body.members.whereType<MethodDeclaration>().toList();
    final copying = methods.where(
      (method) => copyingMethods.contains(method.name.lexeme),
    );
    if (copying.isEmpty) return;

    final registered = RegisteredFields.of(node);
    final reads = MemberReads(form, methods);
    copying.forEach(reads.follow);

    _reportNotCopied(registered, reads, copying.first.name.lexeme);
    _reportNotRegistered(node, registered, reads);
  }

  void _reportNotCopied(
    Map<FieldElement, AstNode> registered,
    MemberReads reads,
    String copyingMethod,
  ) {
    for (final MapEntry(key: field, value: place) in registered.entries) {
      if (reads.placeByField.containsKey(field)) continue;
      if (savedApart.contains(field.displayName)) continue;

      _rule.reportAtNode(
        place,
        arguments: [
          field.displayName,
          "never read by '$copyingMethod', so what the user enters is lost.",
        ],
      );
    }
  }

  void _reportNotRegistered(
    ClassDeclaration form,
    Map<FieldElement, AstNode> registered,
    MemberReads reads,
  ) {
    final placeByField = {
      ...reads.placeByField,
      for (final member in form.body.members.whereType<FieldDeclaration>())
        for (final variable in member.fields.variables)
          if (variable.declaredFragment?.element case final FieldElement field)
            field.baseElement: variable,
    };

    for (final MapEntry(key: field, value: place) in placeByField.entries) {
      if (registered.containsKey(field)) continue;
      if (!TypeChecks.isOrExtends(field.type, _fieldType)) continue;

      _rule.reportAtNode(
        place,
        arguments: [
          field.displayName,
          _neverRegistered,
        ],
      );
    }
  }
}
