import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/hobby.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/tag.dart';

List<Class>? personsClassesFromJson(List<dynamic>? data) => data
    ?.map((e) => Class.fromJson((e as Map)['class'] as Map<String, Object?>))
    .toList();
List<Json>? personsClassesToJson(List<Class>? classes) =>
    classes?.map((e) => {'class': e.toJson()}).toList();

List<Group>? personsGroupsFromJson(List<dynamic>? data) => data
    ?.map((e) => Group.fromJson((e as Map)['group'] as Map<String, Object?>))
    .toList();
List<Json>? personsGroupsToJson(List<Group>? groups) =>
    groups?.map((e) => {'group': e.toJson()}).toList();

List<Service>? personsServicesFromJson(List<dynamic>? data) => data
    ?.map(
      (e) => Service.fromJson((e as Map)['service'] as Map<String, Object?>),
    )
    .toList();
List<Json>? personsServicesToJson(List<Service>? services) =>
    services?.map((e) => {'service': e.toJson()}).toList();

List<Tag>? personsTagsFromJson(List<dynamic>? data) => data
    ?.map((e) => Tag.fromJson((e as Map)['tag'] as Map<String, Object?>))
    .toList();
List<Json>? personsTagsToJson(List<Tag>? tags) =>
    tags?.map((e) => {'tag': e.toJson()}).toList();

List<Hobby>? personsHobbiesFromJson(List<dynamic>? data) => data
    ?.map((e) => Hobby.fromJson((e as Map)['hobby'] as Map<String, Object?>))
    .toList();
List<Json>? personsHobbiesToJson(List<Hobby>? hobbies) =>
    hobbies?.map((e) => {'hobby': e.toJson()}).toList();
