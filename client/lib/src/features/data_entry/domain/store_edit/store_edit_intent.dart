import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/edit_intent_json.dart';

sealed class StoreEditIntent extends SerializableExtra {
  @override
  String get typeName => 'StoreEditIntent';

  const StoreEditIntent();

  factory StoreEditIntent.fromJson(Json json) {
    late final subject = EditIntentJson.subjectOf(
      json,
      intentName: 'StoreEditIntent',
    );

    return switch (json[EditIntentJson.kindKey]) {
      UpdateStore.kind => UpdateStore(store: Store.fromJson(subject)),
      CreateStoreOfFamily.kind => CreateStoreOfFamily(
        family: Family.fromJson(subject),
      ),
      _ => const CreateBlankStore(),
    };
  }
}

sealed class CreateStore extends StoreEditIntent {
  const CreateStore();

  Store draftStore(String id);
}

final class CreateBlankStore extends CreateStore {
  static const String kind = 'create';

  const CreateBlankStore();

  @override
  Store draftStore(String id) => Store(id: id, name: '');

  @override
  Json toJson() => EditIntentJson.ofKind(kind);
}

final class CreateStoreOfFamily extends CreateStore {
  static const String kind = 'ofFamily';

  final Family family;

  const CreateStoreOfFamily({required this.family});

  @override
  Store draftStore(String id) =>
      Store(id: id, name: '', family: family, familyId: family.id);

  @override
  Json toJson() => EditIntentJson.ofKind(kind, family);
}

final class UpdateStore extends StoreEditIntent {
  static const String kind = 'update';

  final Store store;

  const UpdateStore({required this.store});

  @override
  Json toJson() => EditIntentJson.ofKind(kind, store);
}
