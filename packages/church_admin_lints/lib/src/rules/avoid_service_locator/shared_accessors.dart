import 'package:church_admin_lints/src/config/path_pattern.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';

/// The classes that keep their static `I` getter, and the folders that may read
/// it.
class SharedAccessors {
  final Set<String> _classNames;
  final List<PathPattern> _readableIn;

  SharedAccessors(RuleOptions options)
    : _classNames = {
        ...RuleOptions.stringsAt(options.values, 'shared_accessors'),
      },
      _readableIn = [
        for (final pattern in RuleOptions.stringsAt(
          options.values,
          'shared_accessors_readable_in',
        ))
          PathPattern(pattern),
      ];

  bool belongTo(String? className) => _classNames.contains(className);

  bool mayBeReadIn(String relativePath) =>
      _readableIn.any((pattern) => pattern.matches(relativePath));
}
