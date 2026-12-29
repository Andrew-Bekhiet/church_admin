import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/screens/advanced_search_screen.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/filter_builder.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/filters_builder.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/value_input_widget.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'e2e_app.dart';
import 'e2e_widget_tester.dart';

class AdvancedSearchRobot {
  final WidgetTester tester;

  Finder get _searchButton => find.byKey(AdvancedSearchScreenKeys.searchButton);
  Finder get _resultsCount => find.byKey(AdvancedSearchScreenKeys.resultsCount);

  const AdvancedSearchRobot(this.tester);

  Future<void> open() async {
    await E2eApp.openDrawerItem(tester, HomeDrawerKeys.advancedSearch);
    await tester.waitFor(_searchButton);
  }

  Future<void> searchIn(QueryableType type) async {
    await _pickFromDropdown(
      AdvancedSearchScreenKeys.queryableTypeDropdown,
      AdvancedSearchScreenKeys.queryableTypeItem(type),
    );
    await tester.waitFor(
      find.byWidgetPredicate(
        (widget) => widget is FiltersBuilder && widget.queryableType == type,
      ),
    );
  }

  Future<void> filterBy(FieldMetadata field) async {
    await _pickFromDropdown(
      FilterBuilderKeys.fieldDropdown,
      FilterBuilderKeys.fieldItem(field),
    );
    await _waitForFilter((filter) => filter.field == field);
  }

  Future<void> useOperator(Operator<Object?> operator) async {
    await _pickFromDropdown(
      FilterBuilderKeys.operatorDropdown,
      FilterBuilderKeys.operatorItem(operator),
    );
    await _waitForFilter((filter) => filter.operator == operator);
  }

  Future<void> enterValue(String value) async {
    await tester.typeInto(find.byKey(ValueInputWidgetKeys.textField), value);
    await _waitForFilter((filter) => filter.value == value);
  }

  Future<int> searchAndReadResultsCount() async {
    await tester.tapOn(_searchButton);
    await tester.waitFor(_resultsCount, timeout: const Duration(minutes: 1));
    final countText = tester.widget<Text>(_resultsCount).data ?? '';

    return NumberFormat('#', 'ar_EG').parse(countText.split(' ').first).toInt();
  }

  Future<void> backToQuery() async {
    await tester.tapOn(find.byType(BackButton).hitTestable());
    await tester.waitForAbsent(_resultsCount);
    await tester.waitFor(_searchButton);
  }

  Future<void> _pickFromDropdown(Key dropdown, Key item) async {
    await tester.tapOn(find.byKey(dropdown));
    await tester.tapOn(find.byKey(item).last);
  }

  Future<void> _waitForFilter(bool Function(Filter filter) matches) =>
      tester.waitFor(
        find.byWidgetPredicate(
          (widget) => widget is FilterBuilder && matches(widget.filter),
        ),
      );
}
