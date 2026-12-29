import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/edit_intent_json.dart';

sealed class ServiceEditIntent extends SerializableExtra {
  @override
  String get typeName => 'ServiceEditIntent';

  const ServiceEditIntent();

  factory ServiceEditIntent.fromJson(Json json) =>
      switch (json[EditIntentJson.kindKey]) {
        UpdateService.kind => UpdateService(
          service: Service.fromJson(
            EditIntentJson.subjectOf(json, intentName: 'ServiceEditIntent'),
          ),
        ),
        _ => const CreateBlankService(),
      };
}

sealed class CreateService extends ServiceEditIntent {
  const CreateService();

  Service draftService(String id);
}

final class CreateBlankService extends CreateService {
  static const String kind = 'create';

  const CreateBlankService();

  @override
  Service draftService(String id) => Service(id: id, name: '');

  @override
  Json toJson() => EditIntentJson.ofKind(kind);
}

final class UpdateService extends ServiceEditIntent {
  static const String kind = 'update';

  final Service service;

  const UpdateService({required this.service});

  @override
  Json toJson() => EditIntentJson.ofKind(kind, service);
}
