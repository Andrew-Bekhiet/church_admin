import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/list_arrangement_sheet.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:rxdart/rxdart.dart';

class ListArrangementController {
  final QueryableType type;
  final bool inServiceContext;
  final UserPreferencesService _preferences;

  final BehaviorSubject<ListArrangement> _arrangementSubject;

  ListArrangement get value => _arrangementSubject.value;

  Stream<ListArrangement> get stream => _arrangementSubject.stream;

  Stream<List<OrderBy>> get orderByStream => _arrangementSubject
      .map((arrangement) => arrangement.orderBy)
      .distinct(const ListEquality<OrderBy>().equals);

  Stream<FieldMetadata?> get secondLineFieldStream => _arrangementSubject
      .map((arrangement) => arrangement.secondLineField)
      .distinct();

  ListArrangementController({
    required this.type,
    required this._preferences,
    required List<OrderBy> Function() defaultOrderBy,
    this.inServiceContext = false,
  }) : _arrangementSubject = BehaviorSubject.seeded(
         ViewObjectDetails.getLastArrangementFor(
           preferences: _preferences,
           type: type,
           orElse: defaultOrderBy,
           inServiceContext: inServiceContext,
         ),
       );

  Future<void> edit(BuildContext context) async {
    final editedArrangement = await ListArrangementSheet.show(
      context,
      queryableType: type,
      initialArrangement: value,
    );
    if (editedArrangement == null) return;

    _maybeTrackArrangementSave(editedArrangement);
    _arrangementSubject.add(editedArrangement);
    unawaited(
      ViewObjectDetails.saveLastArrangementFor(
        preferences: _preferences,
        type: type,
        arrangement: editedArrangement,
        inServiceContext: inServiceContext,
      ),
    );
  }

  void _maybeTrackArrangementSave(ListArrangement editedArrangement) {
    if (editedArrangement == value) return;

    AnalyticsService.I.track(ListArrangementSave(type, editedArrangement));
  }

  void dispose() {
    unawaited(_arrangementSubject.close());
  }
}
