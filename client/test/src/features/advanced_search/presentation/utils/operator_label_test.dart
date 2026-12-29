import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/presentation/utils/operator_label.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every condition a field can be searched by has a name', () {
    final texts = AppLocale.arEg.buildSync();

    for (final type in AdvancedQueriesMetadata().allQueryables) {
      for (final field in type.fieldsMetadata) {
        for (final operator in field.operators) {
          expect(
            operator.labelIn(texts),
            isNotEmpty,
            reason: '${type.name}.${field.name}: ${operator.serializationId}',
          );
        }
      }
    }
  });
}
