import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:collection/collection.dart';

class DatedVersesFormController extends AdvancedFormController {
  final DatedVerses? _held;

  late final AdvancedFieldController<List<DatedPassage>, DatedVersesError>
  passages = AdvancedFieldController(
    initialValue: _held?.days.sortedBy((passage) => passage.date) ?? const [],
    validator: (passages) => passages.isEmpty ? DatedVersesError.noDates : null,
  );

  late final AdvancedFieldController<String?, DatedVersesError> remindAt =
      AdvancedFieldController(initialValue: _held?.remindAt);

  bool get isFull => passages.fieldValue.length >= DatedVersesWindow.maxDates;

  DatedVersesFormController({this._held})
    : super(
        debugName: 'dated verses',
        validationMode: ValidationMode.onUserInteraction,
      ) {
    registerFields([passages, remindAt]);
  }

  Set<String> takenDates({DatedPassage? except}) => {
    for (final passage in passages.fieldValue)
      if (passage != except) passage.date,
  };

  void put(DatedPassage passage, {DatedPassage? replacing}) {
    if (replacing == null && isFull) return;
    passages.setValue(
      [
        ...passages.fieldValue.where((held) => held != replacing),
        passage,
      ].sortedBy((held) => held.date),
    );
  }

  void remove(DatedPassage passage) => passages.setValue(
    passages.fieldValue.where((held) => held != passage).toList(),
  );

  Future<NewVersesItem?> validatedVerses() async {
    if (!await validate()) return null;
    final verses = DatedVerses(
      days: passages.fieldValue,
      remindAt: remindAt.fieldValue,
    );

    return NewVersesItem(
      verses,
      chosenDays: verses.weekdaysAmong(const {}, held: const {}),
    );
  }
}
