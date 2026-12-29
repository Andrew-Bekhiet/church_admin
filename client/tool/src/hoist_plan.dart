import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:collection/collection.dart';

import 'hoist_candidate.dart';
import 'locator_expression.dart';

typedef ArgumentFix = ({CallSite site, Argument? replaced});

class HoistPlan {
  final Map<String, HoistCandidate> _candidates;
  final Map<String, List<CallSite>> _callSites;
  final Map<String, String> blocked = {};
  final Map<String, LocatorExpression> fallbacks = {};
  final Map<String, List<ArgumentFix>> argumentFixes = {};

  Iterable<HoistCandidate> get hoisted => [
    for (final key in fallbacks.keys) hoistedByKey(key),
  ];

  Iterable<HoistCandidate> get blockedSeeds => [
    for (final key in blocked.keys)
      if (_candidates[key] case final candidate?
          when candidate.fallback != null)
        candidate,
  ];

  HoistPlan(Iterable<HoistCandidate> candidates, this._callSites)
    : _candidates = {
        for (final candidate in candidates) candidate.key: candidate,
      };

  HoistCandidate hoistedByKey(String key) =>
      _candidates[key] ?? (throw StateError('No hoist candidate for $key'));

  LocatorExpression fallbackByKey(String key) =>
      fallbacks[key] ?? (throw StateError('No fallback for $key'));

  void settle() {
    bool changed = true;
    while (changed) {
      _resolveFallbacks();
      argumentFixes.clear();
      changed = false;
      for (final key in fallbacks.keys) {
        final reason = _collectArgumentFixes(hoistedByKey(key));
        if (reason == null) continue;

        blocked[key] = reason;
        changed = true;
      }
    }
  }

  void _resolveFallbacks() {
    fallbacks.clear();
    for (final candidate in _candidates.values) {
      if (_fallbackOf(candidate, {}) case final fallback?) {
        fallbacks[candidate.key] = fallback;
      }
    }
  }

  LocatorExpression? _fallbackOf(HoistCandidate candidate, Set<String> seen) {
    if (blocked.containsKey(candidate.key) || !seen.add(candidate.key)) {
      return null;
    }
    if (candidate.fallback case final fallback?) return fallback;

    final target = _candidates[candidate.forwardsTo];

    return target == null ? null : _fallbackOf(target, seen);
  }

  String? _collectArgumentFixes(HoistCandidate candidate) {
    final fixes = <ArgumentFix>[];
    for (final site
        in _callSites[candidate.constructorKey] ?? const <CallSite>[]) {
      final arguments = site.arguments;
      if (arguments == null) return 'constructor tear-off at ${_where(site)}';
      if (_forwardsThroughSuperParameter(site, candidate)) continue;

      final argument = arguments.arguments.firstWhereOrNull(
        (argument) =>
            HoistCandidate.parameterKeyOf(argument.correspondingParameter) ==
            candidate.key,
      );
      if (_blockerOfArgument(argument, site, candidate, fixes)
          case final reason?) {
        return reason;
      }
    }
    argumentFixes[candidate.key] = fixes;

    return null;
  }

  String? _blockerOfArgument(
    Argument? argument,
    CallSite site,
    HoistCandidate candidate,
    List<ArgumentFix> fixes,
  ) {
    final value = _valueOf(argument);
    if (value == null && candidate.declaration.isPositional) {
      return 'positional argument omitted at ${_where(site)}';
    }
    if (value == null || value is NullLiteral) {
      return _recordReplacementOrBlocker(
        site,
        candidate,
        value == null ? null : argument,
        fixes,
      );
    }
    if (_forwardsHoistedParameter(value)) return null;
    if (_isNullable(_declaredTypeOf(value))) {
      return 'nullable argument ${value.toSource()} at ${_where(site)}';
    }

    return null;
  }

  Expression? _valueOf(Argument? argument) => switch (argument) {
    final NamedArgument named => named.argumentExpression,
    final Expression expression => expression,
    _ => null,
  };

  String? _recordReplacementOrBlocker(
    CallSite site,
    HoistCandidate candidate,
    Argument? replaced,
    List<ArgumentFix> fixes,
  ) {
    if (_clashOf(fallbackByKey(candidate.key), site) case final clash?) {
      return '$clash already names something else at ${_where(site)}';
    }
    fixes.add((site: site, replaced: replaced));

    return null;
  }

  bool _forwardsHoistedParameter(Expression value) => switch (value) {
    SimpleIdentifier(element: final FormalParameterElement parameter) =>
      fallbacks.containsKey(HoistCandidate.parameterKeyOf(parameter)),
    _ => false,
  };

  DartType? _declaredTypeOf(Expression value) => switch (value) {
    MethodInvocation(
      methodName: SimpleIdentifier(name: 'watch' || 'read'),
      argumentList: ArgumentList(arguments: [final Expression provider]),
      staticType: final type?,
    )
        when type.nullabilitySuffix == NullabilitySuffix.question =>
      switch (provider.staticType) {
        InterfaceType(typeArguments: [final exposed]) => exposed,
        _ => type,
      },
    _ => value.staticType,
  };

  bool _isNullable(DartType? type) =>
      type == null ||
      type is DynamicType ||
      type.nullabilitySuffix == NullabilitySuffix.question;

  bool _forwardsThroughSuperParameter(
    CallSite site,
    HoistCandidate candidate,
  ) {
    if (site.node is! SuperConstructorInvocation) return false;

    final enclosing = site.node.thisOrAncestorOfType<ConstructorDeclaration>();

    return enclosing?.parameters.parameters.any(
          (parameter) =>
              parameter is SuperFormalParameter &&
              HoistCandidate.parameterKeyOf(
                    (parameter.declaredFragment?.element
                            as SuperFormalParameterElement?)
                        ?.superConstructorParameter,
                  ) ==
                  candidate.key,
        ) ??
        false;
  }

  String? _clashOf(LocatorExpression fallback, CallSite site) {
    final scope = site.unit.unit.declaredFragment?.scope;

    return fallback.requiredElements
        .where((element) {
          final visible = scope?.lookup(element.name ?? '').getter;

          return visible != null && visible.baseElement != element;
        })
        .map((element) => element.name)
        .firstOrNull;
  }

  String _where(CallSite site) =>
      '${site.unit.path}:${site.unit.lineInfo.getLocation(site.node.offset).lineNumber}';
}
