import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:collection/collection.dart';

import 'provider_collector.dart';
import 'provider_uses_collector.dart';

/// How a provider reaches another one: `isDependency` when it watches it,
/// `isLazy` when it does so in a closure that may run later.
typedef ProviderUse = ({String target, bool isDependency, bool isLazy});

/// Which provider uses which, read from the source without running it.
class ProviderGraph {
  final Map<String, List<ProviderUse>> _usesByProvider = {};

  /// What the graph could not read, so that nothing goes missing in silence.
  final List<String> unreadable = [];

  int get providerCount => _usesByProvider.length;

  /// The loops that fail when they run. Riverpod lets no provider read one that
  /// depends on it, not even in a closure that runs much later. What a provider
  /// reads while it is built may not lead back to it either.
  List<String> get refusedLoops => [
    for (final (provider, use) in _uses)
      if (_pathOrNull(use.target, provider, (step) => step.isDependency) ??
              (use.isLazy
                  ? null
                  : _pathOrNull(use.target, provider, (step) => !step.isLazy))
          case final path?)
        [provider, ...path].join(' -> '),
  ];

  Iterable<(String, ProviderUse)> get _uses => _usesByProvider.entries.expand(
    (entry) => entry.value.map((use) => (entry.key, use)),
  );

  ProviderGraph.ofSources(Iterable<String> sources) {
    final collector = ProviderCollector();
    for (final source in sources) {
      parseString(content: source).unit.accept(collector);
    }
    unreadable.addAll(collector.unreadable);
    collector.usesByProvider.forEach((provider, uses) {
      final isRefLent = collector.lendsItsRef.contains(provider);
      _usesByProvider[provider] = [
        for (final use in [...uses, if (isRefLent) ...collector.usesOfLentRefs])
          ?_resolvedOrNull(provider, use, collector.usesByProvider.keys),
      ];
    });
  }

  ProviderGraph.ofDirectory(String path)
    : this.ofSources(
        Directory(path)
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .map((file) => file.readAsStringSync())
            .where(ProviderCollector.anyProviderOrRef.hasMatch),
      );

  ProviderUse? _resolvedOrNull(
    String provider,
    NamedProviderUse use,
    Iterable<String> providers,
  ) {
    final target = use.possibleTargets.firstWhereOrNull(providers.contains);
    if (target == null) {
      unreadable.add('$provider uses ${use.possibleTargets.join(' or ')}');

      return null;
    }

    return (
      target: target,
      isDependency: use.isDependency,
      isLazy: use.isLazy,
    );
  }

  List<String>? _pathOrNull(
    String from,
    String to,
    bool Function(ProviderUse use) follows, [
    Set<String>? visited,
  ]) {
    if (from == to) return [to];

    final seen = visited ?? {};
    if (!seen.add(from)) return null;

    return (_usesByProvider[from] ?? const [])
        .where(follows)
        .map((use) => _pathOrNull(use.target, to, follows, seen))
        .nonNulls
        .map((path) => [from, ...path])
        .firstOrNull;
  }
}
