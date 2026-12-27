import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/edit_intent_json.dart';

sealed class StreetEditIntent extends SerializableExtra {
  @override
  String get typeName => 'StreetEditIntent';

  const StreetEditIntent();

  factory StreetEditIntent.fromJson(Json json) {
    late final subject = EditIntentJson.subjectOf(
      json,
      intentName: 'StreetEditIntent',
    );

    return switch (json[EditIntentJson.kindKey]) {
      UpdateStreet.kind => UpdateStreet(street: Street.fromJson(subject)),
      CreateStreetInArea.kind => CreateStreetInArea(
        area: Area.fromJson(subject),
      ),
      _ => const CreateBlankStreet(),
    };
  }
}

sealed class CreateStreet extends StreetEditIntent {
  const CreateStreet();

  Street draftStreet(String id);
}

final class CreateBlankStreet extends CreateStreet {
  static const String kind = 'create';

  const CreateBlankStreet();

  @override
  Street draftStreet(String id) => Street(id: id, name: '', areas: const []);

  @override
  Json toJson() => EditIntentJson.ofKind(kind);
}

final class CreateStreetInArea extends CreateStreet {
  static const String kind = 'inArea';

  final Area area;

  const CreateStreetInArea({required this.area});

  @override
  Street draftStreet(String id) => Street(id: id, name: '', areas: [area]);

  @override
  Json toJson() => EditIntentJson.ofKind(kind, area);
}

final class UpdateStreet extends StreetEditIntent {
  static const String kind = 'update';

  final Street street;

  const UpdateStreet({required this.street});

  @override
  Json toJson() => EditIntentJson.ofKind(kind, street);
}
