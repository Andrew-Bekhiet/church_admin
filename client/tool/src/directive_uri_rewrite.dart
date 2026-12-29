import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

class DirectiveUriRewrite {
  static const _packagePrefix = 'package:church_admin/';

  final String _root;
  final Map<String, String> _moves;

  DirectiveUriRewrite(this._root, this._moves);

  String rewrittenSourceOf(String path, String source) {
    final unit = parseString(
      content: source,
      path: p.join(_root, path),
      throwIfDiagnostics: false,
    ).unit;
    final uriLiterals = [
      for (final directive in unit.directives) ..._uriLiteralsOf(directive),
    ]..sort((a, b) => b.offset.compareTo(a.offset));

    String rewritten = source;
    for (final literal in uriLiterals) {
      final uri = literal.stringValue;
      if (uri == null) continue;
      final movedUri = uriAfterMoves(uri, importerPath: path);
      if (movedUri == uri) continue;
      rewritten = rewritten.replaceRange(
        literal.contentsOffset,
        literal.contentsEnd,
        movedUri,
      );
    }

    return rewritten;
  }

  Iterable<SimpleStringLiteral> _uriLiteralsOf(Directive directive) =>
      switch (directive) {
        NamespaceDirective(:final uri, :final configurations) => [
          uri,
          for (final configuration in configurations) configuration.uri,
        ],
        PartDirective(:final uri) => [uri],
        PartOfDirective(:final uri?) => [uri],
        _ => const <StringLiteral>[],
      }.whereType<SimpleStringLiteral>();

  String uriAfterMoves(String uri, {required String importerPath}) {
    final isPackageUri = uri.startsWith(_packagePrefix);
    if (uri.contains(':') && !isPackageUri) return uri;

    final target = isPackageUri
        ? p.posix.join('lib', uri.substring(_packagePrefix.length))
        : p.posix.normalize(
            p.posix.join(p.posix.dirname(importerPath), uri),
          );
    final movedTarget = _moves[target] ?? target;
    if (isPackageUri) {
      return '$_packagePrefix${p.posix.relative(movedTarget, from: 'lib')}';
    }

    final movedImporter = _moves[importerPath] ?? importerPath;

    return p.posix.relative(
      movedTarget,
      from: p.posix.dirname(movedImporter),
    );
  }
}
