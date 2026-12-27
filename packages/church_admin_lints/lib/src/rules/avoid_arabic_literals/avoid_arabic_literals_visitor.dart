import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class AvoidArabicLiteralsVisitor extends SimpleAstVisitor<void> {
  /// Arabic script without its digits, which numbers are formatted in.
  static final _arabicScript = RegExp(
    r'[\u0600-\u065F\u066A-\u06EF\u06FA-\u06FF\u0750-\u077F\u08A0-\u08FF'
    r'\uFB50-\uFDFF\uFE70-\uFEFF]',
  );
  static const _generatedFileSuffixes = [
    '.g.dart',
    '.freezed.dart',
    '.mocks.dart',
  ];

  final HouseRule _rule;
  final RuleOptions _options;

  AvoidArabicLiteralsVisitor(this._rule, this._options);

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) =>
      _reportIfArabic(node, node.value);

  @override
  void visitInterpolationString(InterpolationString node) =>
      _reportIfArabic(node, node.value);

  void _reportIfArabic(AstNode node, String text) {
    if (!_arabicScript.hasMatch(text) || !_isInCoveredFile(node)) return;

    _rule.reportAtNode(node, arguments: [_quotedWithoutEscapes(text)]);
  }

  bool _isInCoveredFile(AstNode node) {
    final unit = node.root;
    final filePath = unit is CompilationUnit
        ? unit.declaredFragment?.source.fullName
        : null;

    return filePath != null &&
        _options.covers(filePath) &&
        !_generatedFileSuffixes.any(filePath.endsWith);
  }

  String _quotedWithoutEscapes(String text) {
    final visibleText = text
        .replaceAll('\n', '\u21B5')
        .replaceAll(r'\', '\u29F5');

    return '"$visibleText"';
  }
}
