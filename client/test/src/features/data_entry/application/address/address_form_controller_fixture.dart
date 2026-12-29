import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_autofill.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_services.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_place_catalog.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/fake_areas_dao.dart';
import '../../../../fakes/fake_districts_dao.dart';
import '../../../../fakes/fake_geocoder.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/fake_streets_dao.dart';
import '../../../../fakes/recording_analytics_provider.dart';

class AddressFormControllerFixture {
  final FakeGeocoder geocoder = FakeGeocoder();
  final FakeAreasDAO areas = FakeAreasDAO();
  final FakeStreetsDAO streets = FakeStreetsDAO();
  final FakeDistrictsDAO districts = FakeDistrictsDAO();
  final RecordingAnalyticsProvider analytics = RecordingAnalyticsProvider();

  bool required = false;

  AddressFormController controllerFor([Address? initialAddress]) {
    final controller = AddressFormController(
      initialAddress: initialAddress,
      isRequired: () => required,
      services: AddressFormServices(
        autofill: AddressAutofill(
          areas: areas,
          streets: streets,
          districts: districts,
          geocoder: geocoder,
        ),
        places: AddressPlaceCatalog(
          areas: areas,
          streets: streets,
          districts: districts,
        ),
        logging: FakeLoggingService(),
        analytics: AnalyticsService([analytics], FakeLoggingService()),
      ),
    );
    addTearDown(() {
      if (!controller.isDisposed) controller.dispose();
    });

    return controller;
  }
}
