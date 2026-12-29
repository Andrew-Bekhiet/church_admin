import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rule_base/type_checks.dart';
import 'package:church_admin_lints/src/rules/avoid_verify_only_tests/test_checks.dart';

class AvoidVerifyOnlyTestsVisitor extends SimpleAstVisitor<void> {
  static const _testFunctions = {'test', 'testWidgets', 'blocTest'};

  final HouseRule _rule;

  /// Classes at the edge of the app, where the call itself is what the user or
  /// the server gets.
  final List<String> edges;

  AvoidVerifyOnlyTestsVisitor(this._rule, {required this.edges});

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target != null) return;
    if (!_testFunctions.contains(node.methodName.name)) return;

    final checks = TestChecks();
    node.argumentList.accept(checks);
    if (checks.hasExpectation || checks.verifiedTypes.isEmpty) return;

    final isAtTheEdge = checks.verifiedTypes.any(
      (type) => edges.any((edge) => TypeChecks.isOrExtends(type, edge)),
    );
    if (isAtTheEdge) return;

    _rule.reportAtNode(
      node.methodName,
      arguments: [
        {
          for (final type in checks.verifiedTypes)
            type?.getDisplayString() ?? 'a mock',
        }.join(', '),
      ],
    );
  }
}
