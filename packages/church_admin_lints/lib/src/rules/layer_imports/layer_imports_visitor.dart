import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/layer_imports/layer_rule.dart';
import 'package:path/path.dart' as p;

class LayerImportsVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;
  final RuleOptions _options;
  final List<LayerRule> _layerRules;

  LayerImportsVisitor(
    this._rule,
    this._options,
    this._layerRules,
  );

  @override
  void visitImportDirective(ImportDirective node) =>
      _maybeReport(node, node.libraryImport?.importedLibrary);

  @override
  void visitExportDirective(ExportDirective node) =>
      _maybeReport(node, node.libraryExport?.exportedLibrary);

  void _maybeReport(NamespaceDirective node, LibraryElement? library) {
    final importingFile = _filePathOf(node);
    if (importingFile == null) return;

    final importingPath = _options.relativePathOf(importingFile);

    final importedCandidates = _importedCandidatesOf(
      node,
      library,
      importingFile,
    );
    for (final layerRule in _layerRules) {
      final forbidden = layerRule.forbiddenPatternMatching(
        importingPath: importingPath,
        importedCandidates: importedCandidates,
      );
      if (forbidden == null) continue;

      _rule.reportAtNode(
        node,
        arguments: [
          layerRule.name,
          forbidden.source,
          node.uri.stringValue ?? '',
        ],
      );

      return;
    }
  }

  String? _filePathOf(AstNode node) => switch (node.root) {
    CompilationUnit(:final declaredFragment?) =>
      declaredFragment.source.fullName,
    _ => null,
  };

  List<String> _importedCandidatesOf(
    NamespaceDirective node,
    LibraryElement? library,
    String importingFile,
  ) {
    final written = node.uri.stringValue;
    final resolvedPath =
        library?.firstFragment.source.fullName ??
        (written == null || Uri.tryParse(written)?.hasScheme != false
            ? null
            : p.normalize(p.join(p.dirname(importingFile), written)));

    return [
      ?library?.uri.toString(),
      ?written,
      if (resolvedPath != null) _options.relativePathOf(resolvedPath),
    ];
  }
}
