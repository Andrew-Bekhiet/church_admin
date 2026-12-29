import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/places/application/address/address_autofill.dart';
import 'package:church_admin/src/features/places/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/places/application/address/address_place_catalog.dart';
import 'package:church_admin/src/features/places/application/geocoding/geocoder.dart';

class AddressFormServices {
  final AddressAutofill autofill;
  final AddressPlaceCatalog places;
  final LoggingService logging;
  final AnalyticsService analytics;

  const AddressFormServices({
    required this.autofill,
    required this.places,
    required this.logging,
    required this.analytics,
  });

  factory AddressFormServices.backedBy(
    DatabaseService database, {
    required Geocoder geocoder,
    required LoggingService logging,
    required AnalyticsService analytics,
  }) => AddressFormServices(
    autofill: AddressAutofill(
      areas: database.areas,
      streets: database.streets,
      districts: database.metadata.districts,
      geocoder: geocoder,
    ),
    places: AddressPlaceCatalog(
      areas: database.areas,
      streets: database.streets,
      districts: database.metadata.districts,
    ),
    logging: logging,
    analytics: analytics,
  );

  Future<T?> logFailureOf<T>(
    String eventName,
    Future<T> Function() lookup,
  ) async {
    try {
      return await lookup();
    } on Object catch (error, stackTrace) {
      unawaited(
        logging.exception(
          LogRecord(
            moduleName: '$AddressFormController',
            eventName: eventName,
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );

      return null;
    }
  }
}
