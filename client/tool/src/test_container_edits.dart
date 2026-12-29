import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;

import 'declared_names.dart';
import 'locator_accessors.dart';
import 'source_edits.dart';

/// Rewrites the locator reads of one test file: to its own container when the
/// file sets one up, to a fake or a plain instance when it does not.
class TestContainerEdits extends RecursiveAstVisitor<void> {
  static const _name = 'container';
  static const _setUpFunction = 'initGlobalProviderContainer';
  static const _riverpod = 'package:flutter_riverpod/flutter_riverpod.dart';
  static const _fakeLogging = 'src/fakes/fake_logging_service.dart';
  static const _standIns = {
    'LoggingService': 'FakeLoggingService()',
    'AnalyticsService': 'AnalyticsService(const [], FakeLoggingService())',
    'CurrentPlatformService': 'const CurrentPlatformService()',
    'PhoneNumberService': 'const PhoneNumberService()',
  };

  final ResolvedUnitResult _unit;
  final LocatorAccessors _accessors;
  final String testRoot;
  final SourceEdits source;
  final List<String> leftForHand = [];
  final List<MethodInvocation> _setUps = [];
  final List<({AstNode node, String expression, String? service})> _reads = [];
  final Set<String> _imported = {};
  int rewrittenReads = 0;

  FunctionDeclaration? get _main => _unit.unit.declarations
      .whereType<FunctionDeclaration>()
      .where((function) => function.name.lexeme == 'main')
      .firstOrNull;

  TestContainerEdits(
    this._unit,
    this._accessors, {
    required this.testRoot,
  }) : source = SourceEdits(_unit.content);

  void build() {
    _unit.unit.accept(this);
    if (_reads.isEmpty) return;

    final declared = DeclaredNames()..visitCompilationUnit(_unit.unit);
    if (_setUps.isEmpty) {
      _reads.forEach(_passStandIn);
    } else if (declared.names.contains(_name)) {
      _leave(_reads.first.node, 'the file has another $_name');
    } else if (_main case final main?) {
      _readOwnContainer(main);
    } else {
      _leave(_reads.first.node, 'support code that sets up the container');
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == _setUpFunction) _setUps.add(node);
    super.visitMethodInvocation(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_accessors.isContainer(node)) {
      _reads.add((node: node, expression: _name, service: null));
    }

    final refExpression = _accessors.refExpressionFor(node);
    final access = node.parent;
    if (refExpression == null || access is! PrefixedIdentifier) return;

    _reads.add((
      node: access,
      expression: refExpression.replaceFirst('ref', _name),
      service: access.prefix.name,
    ));
  }

  void _readOwnContainer(FunctionDeclaration main) {
    for (final (:node, :expression, service: _) in _reads) {
      source.replace(node.offset, node.end, expression);
    }
    for (final setUp in _setUps) {
      source.insert(setUp.offset, '$_name = ');
    }
    _declareContainer(main);
    _import(_riverpod);
    rewrittenReads = _reads.length;
  }

  // Inside `main` when nothing outside of it needs the container.
  void _declareContainer(FunctionDeclaration main) {
    final uses = [..._setUps, for (final read in _reads) read.node];
    final body = main.functionExpression.body;
    final isUsedInMainOnly = uses.every(
      (use) => use.offset > main.offset && use.end < main.end,
    );
    final AstNode next = isUsedInMainOnly && body is BlockFunctionBody
        ? body.block.statements.first
        : main;
    final gap = next is VariableDeclarationStatement ? '\n' : '\n\n';
    source.insert(next.offset, 'late ProviderContainer $_name;$gap');
  }

  void _passStandIn(
    ({AstNode node, String expression, String? service}) read,
  ) {
    final standIn = _standIns[read.service];
    if (standIn == null) {
      _leave(read.node, 'no container and no stand-in for ${read.node}');

      return;
    }

    source.replace(read.node.offset, read.node.end, standIn);
    if (standIn.contains('Fake')) {
      final fake = p.join(testRoot, _fakeLogging);
      _import(p.relative(fake, from: p.dirname(_unit.path)));
    }
    rewrittenReads++;
  }

  void _import(String uri) {
    final imports = _unit.unit.directives.whereType<ImportDirective>();
    if (imports.any((import) => import.uri.stringValue == uri)) return;
    if (!_imported.add(uri)) return;

    source.insert(imports.last.end, "\nimport '$uri';");
  }

  void _leave(AstNode node, String reason) {
    final line = _unit.lineInfo.getLocation(node.offset).lineNumber;
    leftForHand.add('${_unit.path}:$line: $reason');
  }
}
