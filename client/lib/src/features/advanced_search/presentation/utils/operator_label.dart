import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/birthday_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/gender_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/phone_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/point_spatial_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/spatial_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/within_distance_operator.dart';

extension OperatorLabel on Operator<Object?> {
  String labelIn(Translations texts) {
    final labels = texts.advancedSearch.operator;

    return switch (this) {
      StringOperator.contains || PhoneOperator.contains => labels.contains,
      StringOperator.doesNotContain ||
      PhoneOperator.doesNotContain => labels.doesNotContain,
      StringOperator.startsWith ||
      PhoneOperator.startsWith => labels.startsWith,
      StringOperator.endsWith || PhoneOperator.endsWith => labels.endsWith,
      StringOperator.eq || PhoneOperator.eq => labels.equalsExactly,
      StringOperator.neq || PhoneOperator.neq => labels.notEqualsExactly,
      StringOperator.isEmpty ||
      PhoneOperator.isEmpty ||
      PrimitiveOperator.isNull ||
      MultiSelectOperator.isEmpty => labels.isEmpty,
      StringOperator.isNotEmpty ||
      PhoneOperator.isNotEmpty ||
      PrimitiveOperator.isNotNull ||
      MultiSelectOperator.isNotEmpty => labels.isNotEmpty,
      BooleanOperator.is$ ||
      GenderOperator.is$ ||
      ColorOperator.eq ||
      PrimitiveOperator.eq => labels.equals,
      BooleanOperator.isNot ||
      GenderOperator.isNot ||
      ColorOperator.neq ||
      PrimitiveOperator.neq => labels.notEquals,
      PrimitiveOperator.lt => '<',
      PrimitiveOperator.lte => '<=',
      PrimitiveOperator.gt => '>',
      PrimitiveOperator.gte => '>=',
      BirthdayOperator.equals => '=',
      DateTimeOperator.isOn => labels.sameDay,
      DateTimeOperator.isAfter => labels.after,
      DateTimeOperator.isOnOrAfter => labels.sameDayOrAfter,
      DateTimeOperator.isBefore => labels.before,
      DateTimeOperator.isOnOrBefore => labels.sameDayOrBefore,
      DateRangeOperator.isBetween => labels.betweenDates,
      SpatialOperator.intersects ||
      PointSpatialOperator.intersects => labels.intersects,
      WithinDistanceOperator(:final meters) => labels.withinDistance(
        meters: meters,
      ),
      LogicalOperator.or => labels.or,
      LogicalOperator.and => labels.and,
      LogicalOperator.not => labels.not,
      MultiSelectOperator.anyOf => labels.anyOf,
      MultiSelectOperator.noneOf => labels.noneOf,
      _ => throw UnsupportedError('$this has no label'),
    };
  }
}
