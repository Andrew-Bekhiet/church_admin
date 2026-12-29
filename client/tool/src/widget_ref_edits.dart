import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:collection/collection.dart';

import 'declared_names.dart';
import 'lazy_field_uses.dart';
import 'locator_accessors.dart';
import 'locator_read.dart';
import 'method_uses.dart';
import 'ref_locals.dart';
import 'ref_timing.dart';
import 'source_edits.dart';

/// Rewrites the locator reads of the widgets in one file, and names the reads
/// that need a person.
class WidgetRefEdits extends RecursiveAstVisitor<void> {
  static const _refParameter = 'WidgetRef ref';

  final ResolvedUnitResult _unit;
  final LocatorAccessors _accessors;
  final SourceEdits source;
  final List<String> leftForHand = [];
  final Map<ClassDeclaration, List<LocatorRead>> _reads = {};
  int rewrittenReads = 0;
  int convertedWidgets = 0;

  WidgetRefEdits(this._unit, this._accessors)
    : source = SourceEdits(_unit.content);

  void build() {
    _unit.unit.accept(this);
    for (final MapEntry(key: owner, value: reads) in _reads.entries) {
      final converts = switch (owner.extendsClause?.superclass) {
        NamedType(name: final base, :final typeArguments?)
            when base.lexeme.endsWith('State') =>
          _convertState(owner, typeArguments.arguments.first),
        NamedType(name: final base) when base.lexeme == 'StatelessWidget' =>
          _convertStatelessWidget(owner, reads),
        _ => false,
      };
      if (!converts) {
        for (final read in reads) {
          _leave(
            read.identifier,
            'not in a widget that can become a Consumer widget',
          );
        }
        continue;
      }
      convertedWidgets++;
      _replaceReads(reads);
      _makeLate({
        for (final read in reads)
          ?read.access.thisOrAncestorOfType<FieldDeclaration>(),
      });
    }
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final text = _accessors.isContainer(node)
        ? 'ref'
        : _accessors.refExpressionFor(node);
    final isDeclaredHere =
        node.thisOrAncestorOfType<MethodDeclaration>()?.name.lexeme ==
        LocatorAccessors.accessorName;
    if (text == null || isDeclaredHere || node.parent is Combinator) return;

    final owner = node.thisOrAncestorOfType<ClassDeclaration>();
    final read = LocatorRead.of(node, text);
    final problem = read == null
        ? 'not a read of a provider'
        : _problemOf(read, owner);
    if (owner == null || read == null || problem != null) {
      _leave(node, problem ?? 'not in a class');
    } else {
      (_reads[owner] ??= []).add(read);
    }
  }

  String? _problemOf(LocatorRead read, ClassDeclaration? owner) {
    final member = read.access.thisOrAncestorOfType<ClassMember>();
    final needsLocal = RefTiming.mayRunWithoutWidget(read.access);

    return switch (member) {
      MethodDeclaration(isStatic: true) => 'in a static method',
      FieldDeclaration(isStatic: true) => 'in a static field',
      MethodDeclaration(name: Token(lexeme: 'dispose' || 'deactivate')) =>
        'ref is gone in ${member.name.lexeme}',
      ConstructorDeclaration() => 'in a constructor',
      FieldDeclaration(:final fields)
          when fields.lateKeyword != null &&
              LazyFieldUses.mayFirstBeReadByDispose(fields) =>
        'a lazy field that dispose may be the first to read',
      FieldDeclaration(:final fields)
          when fields.lateKeyword == null &&
              !LazyFieldUses.areSurelyReadBeforeDispose(fields) =>
        'an eager field that initState and build may not read',
      FieldDeclaration() when needsLocal =>
        'a closure in a field, which may run when ref is gone',
      _ when RefTiming.isInStoredClosure(read.access) =>
        'in a closure that a variable, a list or a record holds',
      _ when RefTiming.isInMethodThatMayRunWithoutWidget(read.access) =>
        'in a method that may run when ref is gone',
      MethodDeclaration() when needsLocal && _isTaken(read.localName, owner) =>
        "needs a local, and '${read.localName}' is taken",
      MethodDeclaration() when needsLocal && read.localName.endsWith('Cubit') =>
        'needs a local, which would create the cubit too early',
      _ => null,
    };
  }

  bool _isTaken(String name, ClassDeclaration? owner) {
    final declared = DeclaredNames();
    owner?.accept(declared);

    return declared.names.contains(name);
  }

  bool _convertState(ClassDeclaration state, TypeAnnotation widgetType) {
    final widget = _unit.unit.declarations
        .whereType<ClassDeclaration>()
        .firstWhereOrNull(
          (declaration) =>
              declaration.namePart.typeName.lexeme ==
              (widgetType as NamedType).name.lexeme,
        );
    final base = state.extendsClause?.superclass;
    if (base == null) return false;

    if (widget
        case ClassDeclaration(
          extendsClause: ExtendsClause(superclass: final widgetBase),
          :final body,
        )
        when base.name.lexeme == 'State' &&
            widgetBase.name.lexeme == 'StatefulWidget') {
      source
        ..replace(base.name.offset, base.name.end, 'ConsumerState')
        ..replace(
          widgetBase.name.offset,
          widgetBase.name.end,
          'ConsumerStatefulWidget',
        );
      final createState = body.members
          .whereType<MethodDeclaration>()
          .firstWhereOrNull((method) => method.name.lexeme == 'createState');
      if (createState?.returnType case final NamedType returned
          when returned.name.lexeme == 'State') {
        source.replace(
          returned.name.offset,
          returned.name.end,
          'ConsumerState',
        );
      }

      return true;
    }

    return base.name.lexeme == 'ConsumerState';
  }

  bool _convertStatelessWidget(
    ClassDeclaration widget,
    List<LocatorRead> reads,
  ) {
    final methods = widget.body.members.whereType<MethodDeclaration>().toList();
    final build = methods.firstWhereOrNull(
      (method) => method.name.lexeme == 'build',
    );
    final needingRef = {
      for (final read in reads)
        read.access.thisOrAncestorOfType<MethodDeclaration>(),
    };
    final calls = <MethodDeclaration, List<MethodInvocation>>{};
    bool grew = true;
    while (grew) {
      grew = false;
      for (final method in {...needingRef}.nonNulls) {
        if (method == build || calls.containsKey(method)) continue;

        final uses = MethodUses(method);
        widget.accept(uses);
        if (method.isGetter || uses.tearOffs.isNotEmpty) return false;

        calls[method] = uses.invocations;
        needingRef.addAll([
          for (final call in uses.invocations)
            call.thisOrAncestorOfType<MethodDeclaration>(),
        ]);
        grew = true;
      }
    }
    final base = widget.extendsClause?.superclass.name;
    if (build == null || base == null || needingRef.contains(null)) {
      return false;
    }

    source.replace(base.offset, base.end, 'ConsumerWidget');
    _insertFirst(build.parameters, _refParameter);
    for (final MapEntry(key: method, value: invocations) in calls.entries) {
      _insertFirst(method.parameters, _refParameter);
      for (final invocation in invocations) {
        _insertArgument(method, invocation.argumentList);
      }
    }

    return true;
  }

  bool _takesContextFirst(FormalParameterList? parameters) =>
      parameters?.parameters.firstOrNull?.name?.lexeme == 'context';

  void _insertFirst(FormalParameterList? parameters, String text) {
    if (parameters == null) return;

    if (_takesContextFirst(parameters)) {
      source.insert(parameters.parameters.first.end, ', $text');
    } else {
      final isAlone = parameters.parameters.isEmpty;
      source.insert(
        parameters.leftParenthesis.end,
        isAlone ? text : '$text, ',
      );
    }
  }

  void _insertArgument(MethodDeclaration method, ArgumentList arguments) {
    if (_takesContextFirst(method.parameters)) {
      source.insert(arguments.arguments.first.end, ', ref');
    } else {
      source.insert(
        arguments.leftParenthesis.end,
        arguments.arguments.isEmpty ? 'ref' : 'ref, ',
      );
    }
  }

  // A State has its ref from initState on, so a field that reads it is late.
  void _makeLate(Set<FieldDeclaration> fieldsThatReadRef) {
    for (final field in fieldsThatReadRef) {
      if (field.fields.lateKeyword != null) continue;

      source.insert(field.fields.offset, 'late ');
    }
  }

  // Reads a service into a local where one of its uses may outlive the widget,
  // and in place everywhere else.
  void _replaceReads(List<LocatorRead> reads) {
    final locals = RefLocals(reads);
    for (final read in reads) {
      source.replace(
        read.access.offset,
        read.access.end,
        locals.covers(read) ? read.localExpression : read.refExpression,
      );
      rewrittenReads++;
    }
    locals.declareIn(source);
  }

  void _leave(SimpleIdentifier read, String reason) {
    final line = _unit.lineInfo.getLocation(read.offset).lineNumber;
    leftForHand.add('${_unit.path}:$line: $reason');
  }
}
