import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/edit_intent_json.dart';

sealed class ClassEditIntent extends SerializableExtra {
  @override
  String get typeName => 'ClassEditIntent';

  const ClassEditIntent();

  factory ClassEditIntent.fromJson(Json json) {
    late final subject = EditIntentJson.subjectOf(
      json,
      intentName: 'ClassEditIntent',
    );

    return switch (json[EditIntentJson.kindKey]) {
      UpdateClass.kind => UpdateClass(class$: Class.fromJson(subject)),
      CreateClassInService.kind => CreateClassInService(
        service: Service.fromJson(subject),
      ),
      _ => const CreateBlankClass(),
    };
  }
}

sealed class CreateClass extends ClassEditIntent {
  const CreateClass();

  Class draftClass(String id);
}

final class CreateBlankClass extends CreateClass {
  static const String kind = 'create';

  const CreateBlankClass();

  @override
  Class draftClass(String id) => Class(id: id, name: '');

  @override
  Json toJson() => EditIntentJson.ofKind(kind);
}

final class CreateClassInService extends CreateClass {
  static const String kind = 'inService';

  final Service service;

  const CreateClassInService({required this.service});

  @override
  Class draftClass(String id) =>
      Class(id: id, name: '', service: service, serviceId: service.id);

  @override
  Json toJson() => EditIntentJson.ofKind(kind, service);
}

final class UpdateClass extends ClassEditIntent {
  static const String kind = 'update';

  final Class class$;

  const UpdateClass({required this.class$});

  @override
  Json toJson() => EditIntentJson.ofKind(kind, class$);
}
