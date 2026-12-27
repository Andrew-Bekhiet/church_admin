import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address_autofill_source.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const area = Area(id: 'area-1', name: 'شبرا');
  const street = Street(id: 'street-1', name: 'النيل');
  const district = District(id: 'district-1', name: 'حي');

  final contracts = <({AnalyticsEvent event, String name, Json properties})>[
    (
      event: AddressAreaFill(
        autofillSource: AddressAutofillSource.singleAreaStreet,
        street: street,
        area: area,
      ),
      name: 'address:area_fill',
      properties: {
        'autofill_source': 'singleAreaStreet',
        'street_id': street.id,
        'area_id': area.id,
      },
    ),
    (
      event: AddressAreaFill(
        autofillSource: AddressAutofillSource.geocodedHouseNumber,
        street: street,
        area: area,
      ),
      name: 'address:area_fill',
      properties: {
        'autofill_source': 'geocodedHouseNumber',
        'street_id': street.id,
        'area_id': area.id,
      },
    ),
    (
      event: AddressLocationFill(
        autofillSource: AddressAutofillSource.geocodedHouseNumber,
        street: street,
      ),
      name: 'address:location_fill',
      properties: {
        'autofill_source': 'geocodedHouseNumber',
        'street_id': street.id,
      },
    ),
    (
      event: AddressSuggestionShow(
        const Address(area: area, street: street, district: district),
      ),
      name: 'address:suggestion_show',
      properties: {
        'suggested_address_parts': ['area', 'district', 'street'],
      },
    ),
    (
      event: AddressSuggestionShow(const Address()),
      name: 'address:suggestion_show',
      properties: {'suggested_address_parts': <String>[]},
    ),
    (
      event: AddressSuggestionAccept(const Address(street: street)),
      name: 'address:suggestion_accept',
      properties: {
        'suggested_address_parts': ['street'],
      },
    ),
    (
      event: const StaleLocationReminderShow(),
      name: 'address:stale_location_reminder_show',
      properties: {},
    ),
    (
      event: const StaleLocationReminderAccept(),
      name: 'address:stale_location_reminder_accept',
      properties: {},
    ),
    (
      event: const StaleLocationReminderDismiss(),
      name: 'address:stale_location_reminder_dismiss',
      properties: {},
    ),
    (
      event: PersonAddressFromFamilyFill(
        const Family(id: 'family-1', name: 'عائلة'),
      ),
      name: 'address:person_address_from_family_fill',
      properties: {'family_id': 'family-1'},
    ),
  ];

  for (final (:event, :name, :properties) in contracts) {
    test('$name sends ${properties.isEmpty ? 'nothing' : properties}', () {
      expect(event.name, name);
      expect(event.properties, properties);
    });
  }
}
