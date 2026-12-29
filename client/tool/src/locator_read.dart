import 'package:analyzer/dart/ast/ast.dart';

/// One read of a provider through the locator: what it covers in the source and
/// what a widget writes in its place.
class LocatorRead {
  static final _refRead = RegExp(r'^ref\s*\.read\(([\w.]+)\)');

  /// The read that [identifier] starts, or null when it uses the container for
  /// something else than a read.
  static LocatorRead? of(SimpleIdentifier identifier, String refExpression) {
    final AstNode access = switch (identifier.parent) {
      final PrefixedIdentifier prefixed
          when prefixed.identifier == identifier =>
        prefixed,
      final PropertyAccess property when property.propertyName == identifier =>
        property,
      final MethodInvocation invocation when invocation.target == identifier =>
        invocation,
      _ => identifier,
    };
    final expression = access is MethodInvocation
        ? access.toSource().replaceFirst(identifier.name, refExpression)
        : refExpression;
    final provider = _refRead.firstMatch(expression)?.group(1);

    return provider == null
        ? null
        : LocatorRead._(identifier, access, expression, provider);
  }

  static String _nameFor(String provider) {
    final parts = provider.split('.');
    final last = parts.last;
    final name = last == 'provider' && parts.length > 1
        ? parts[parts.indexOf(last) - 1]
        : last.endsWith('Provider')
        ? last.substring(0, last.length - 'Provider'.length)
        : last;

    return '${name[0].toLowerCase()}${name.substring(1)}';
  }

  final SimpleIdentifier identifier;
  final AstNode access;
  final String refExpression;
  final String provider;

  /// The name of a local that holds the service.
  String get localName => _nameFor(provider);

  String get localExpression =>
      '$localName${refExpression.replaceFirst(_refRead, '')}';

  String get localDeclaration => 'final $localName = ref.read($provider);';

  const LocatorRead._(
    this.identifier,
    this.access,
    this.refExpression,
    this.provider,
  );
}
