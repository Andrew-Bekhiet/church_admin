import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:graphql/client.dart';

/// Why the server refused a save because of the row or the user's rights, not
/// because of the network or the values.
enum SaveRefusal {
  /// Hasura's own code for a row that the role's permission rejects.
  notPermitted('permission-error'),

  /// The server took the update, but no row fits it.
  noRowChanged('no-row-changed');

  static const String _hasuraCodeKey = 'code';

  static SaveRefusal? maybeOf(Object? error) => switch (error) {
    ObjectUpdateNotSavedException() => noRowChanged,
    OperationException(:final graphqlErrors)
        when graphqlErrors.any(
          (error) => error.extensions?[_hasuraCodeKey] == notPermitted.code,
        ) =>
      notPermitted,
    _ => null,
  };

  /// What support looks the failure up by.
  final String code;

  const SaveRefusal(this.code);
}
