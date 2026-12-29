import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/home/domain/models/home_search_section.dart';
import 'package:meta/meta.dart';

@immutable
class HomeSearchResults {
  final List<Person> persons;
  final List<Area> areas;
  final List<Class> classes;
  final List<Group> groups;
  final List<Family> families;
  final List<Service> services;
  final List<Street> streets;
  final List<Store> stores;

  List<HomeSearchSection> get sections {
    return [
      if (persons.isNotEmpty) HomeSearchSection.ofType(Person, persons),
      if (areas.isNotEmpty) HomeSearchSection.ofType(Area, areas),
      if (classes.isNotEmpty) HomeSearchSection.ofType(Class, classes),
      if (groups.isNotEmpty) HomeSearchSection.ofType(Group, groups),
      if (families.isNotEmpty) HomeSearchSection.ofType(Family, families),
      if (services.isNotEmpty) HomeSearchSection.ofType(Service, services),
      if (streets.isNotEmpty) HomeSearchSection.ofType(Street, streets),
      if (stores.isNotEmpty) HomeSearchSection.ofType(Store, stores),
    ];
  }

  const HomeSearchResults({
    this.persons = const [],
    this.areas = const [],
    this.classes = const [],
    this.groups = const [],
    this.families = const [],
    this.services = const [],
    this.streets = const [],
    this.stores = const [],
  });

  factory HomeSearchResults.fromJson(Map<String, dynamic> json) {
    return HomeSearchResults(
      persons: (json['persons'] as List? ?? [])
          .cast<Json>()
          .map(Person.fromJson)
          .toList(),
      classes: (json['classes'] as List? ?? [])
          .cast<Json>()
          .map(Class.fromJson)
          .toList(),
      groups: (json['groups'] as List? ?? [])
          .cast<Json>()
          .map(Group.fromJson)
          .toList(),
      families: (json['families'] as List? ?? [])
          .cast<Json>()
          .map(Family.fromJson)
          .toList(),
      services: (json['services'] as List? ?? [])
          .cast<Json>()
          .map(Service.fromJson)
          .toList(),
      streets: (json['streets'] as List? ?? [])
          .cast<Json>()
          .map(Street.fromJson)
          .toList(),
      stores: (json['stores'] as List? ?? [])
          .cast<Json>()
          .map(Store.fromJson)
          .toList(),
      areas: (json['areas'] as List? ?? [])
          .cast<Json>()
          .map(Area.fromJson)
          .toList(),
    );
  }
}
