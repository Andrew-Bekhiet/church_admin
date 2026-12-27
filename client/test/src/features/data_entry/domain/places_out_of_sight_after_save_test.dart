import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const primarySchool = Service(id: 'primary', name: 'ابتدائي');
  const kindergarten = Service(id: 'kg', name: 'حضانة');
  final firstGrade = StudyYear(order: 1, name: 'الأولى');
  final secondGrade = StudyYear(order: 2, name: 'الثانية');
  const shubra = Area(id: 'shubra', name: 'شبرا');
  const maadi = Area(id: 'maadi', name: 'المعادي');

  User userWith({
    List<AdminOnData>? adminOn,
    Set<UserPermission> permissions = const {},
    Person? person,
  }) => User(
    uid: 'me',
    name: 'خادم',
    adminOn: adminOn,
    permissions: PermissionsSet.fromSet(permissions),
    person: person,
  );

  AdminOnData serviceAdmin(
    Service service, {
    StudyYear? studyYear,
    Gender gender = Gender.any,
  }) => AdminOnData(
    permissionId: 'p-${service.id}',
    service: service,
    serviceStudyYearData: studyYear,
    serviceGender: gender,
  );

  bool hides(User user, ViewableWithID before, ViewableWithID after) =>
      OutOfSightAfterSave(user).isMovedOutOfSight(before, after);

  group('family =>', () {
    test('an area admin moving a family to another area loses it', () {
      const family = Family(
        id: 'family',
        name: 'عائلة',
        address: Address(area: shubra),
      );
      final user = userWith(
        adminOn: [const AdminOnData(permissionId: 'a', area: shubra)],
      );

      expect(
        hides(
          user,
          family,
          family.copyWith(address: const Address(area: maadi)),
        ),
        isTrue,
      );
    });

    test('an area admin keeps a family renamed within the area', () {
      const family = Family(
        id: 'family',
        name: 'عائلة',
        address: Address(area: shubra),
      );
      final user = userWith(
        adminOn: [const AdminOnData(permissionId: 'a', area: shubra)],
      );

      expect(hides(user, family, family.copyWith(name: 'اسم جديد')), isFalse);
    });

    test('a user keeps their own family when its area changes', () {
      const family = Family(
        id: 'family',
        name: 'عائلة',
        address: Address(area: shubra),
      );
      final user = userWith(
        adminOn: [const AdminOnData(permissionId: 'a', area: shubra)],
        person: Person(id: 'me-person', name: 'أنا', family: family),
      );

      expect(
        hides(
          user,
          family,
          family.copyWith(address: const Address(area: maadi)),
        ),
        isFalse,
      );
    });

    test('a user with write-all-data never loses a family', () {
      const family = Family(
        id: 'family',
        name: 'عائلة',
        address: Address(area: shubra),
      );
      final user = userWith(
        adminOn: [const AdminOnData(permissionId: 'a', area: shubra)],
        permissions: {UserPermission.writeAllData},
      );

      expect(
        hides(
          user,
          family,
          family.copyWith(address: const Address(area: maadi)),
        ),
        isFalse,
      );
    });
  });

  group('store =>', () {
    const store = Store(
      id: 'store',
      name: 'متجر',
      address: Address(area: shubra),
    );

    test('an area admin moving a store to another area loses it', () {
      final user = userWith(
        adminOn: [const AdminOnData(permissionId: 'a', area: shubra)],
      );

      expect(
        hides(user, store, store.copyWith(address: const Address(area: maadi))),
        isTrue,
      );
    });

    test('an area admin keeps a store renamed within the area', () {
      final user = userWith(
        adminOn: [const AdminOnData(permissionId: 'a', area: shubra)],
      );

      expect(hides(user, store, store.copyWith(name: 'اسم جديد')), isFalse);
    });

    test('an area admin of both areas keeps a store moved between them', () {
      final user = userWith(
        adminOn: [
          const AdminOnData(permissionId: 'a', area: shubra),
          const AdminOnData(permissionId: 'b', area: maadi),
        ],
      );

      expect(
        hides(user, store, store.copyWith(address: const Address(area: maadi))),
        isFalse,
      );
    });

    test('a user with read-all-data never loses a store', () {
      final user = userWith(permissions: {UserPermission.readAllData});

      expect(
        hides(user, store, store.copyWith(address: const Address(area: maadi))),
        isFalse,
      );
    });
  });
}
