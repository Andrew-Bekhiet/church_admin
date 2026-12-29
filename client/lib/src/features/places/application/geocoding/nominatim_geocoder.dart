import 'dart:async';

import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/places/application/geocoding/geocoder.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:dio/dio.dart';

class NominatimGeocoder implements Geocoder {
  static const Duration minimumRequestSpacing = Duration(seconds: 1);

  static const String _host = 'nominatim.openstreetmap.org';
  static const String _language = 'ar-EG';

  static final Options _requestOptions = Options(
    headers: {'User-Agent': 'church_admin'},
  );

  final Dio _dio;
  Future<void> _nextRequestSlot = Future.value();

  NominatimGeocoder({required this._dio});

  @override
  Future<Address?> addressAt(Point location) async {
    final Response<dynamic> response;
    try {
      response = await _rateLimited(
        () => _dio.getUri(
          Uri(
            scheme: 'https',
            host: _host,
            path: 'reverse',
            queryParameters: {
              'lat': '${location.latitude}',
              'lon': '${location.longitude}',
              'accept-language': _language,
              'format': 'jsonv2',
              'addressdetails': '1',
            },
          ),
          options: _requestOptions,
        ),
      );
    } on DioException {
      return null;
    }

    return switch (response.data) {
      final Map<String, Object?> data
          when data['address'] is Map<String, Object?> =>
        Address.fromNominatimResponse(data),
      _ => null,
    };
  }

  @override
  Future<Point?> locationFromStreetAddress({
    required String houseCode,
    required Street street,
    required String countryIsoCode,
  }) => _firstSearchResultLocation({
    'street': '$houseCode ${street.name}',
    'countrycodes': countryIsoCode.toLowerCase(),
  });

  @override
  Future<Point?> locationOfPlace(String placeName) =>
      _firstSearchResultLocation({'q': placeName});

  Future<Point?> _firstSearchResultLocation(
    Map<String, String> searchParameters,
  ) async {
    final Response<dynamic> response;
    try {
      response = await _rateLimited(
        () => _dio.getUri(
          Uri(
            scheme: 'https',
            host: _host,
            path: 'search',
            queryParameters: {
              ...searchParameters,
              'accept-language': _language,
              'format': 'jsonv2',
              'limit': '1',
            },
          ),
          options: _requestOptions,
        ),
      );
    } on DioException {
      return null;
    }

    return switch (response.data) {
      [{'lat': final latitude, 'lon': final longitude}, ...] => Point.tryParse(
        latitude,
        longitude,
      ),
      _ => null,
    };
  }

  Future<T> _rateLimited<T>(Future<T> Function() request) async {
    final myTurn = _nextRequestSlot;
    final nextRequestMayStart = Completer<void>();
    _nextRequestSlot = nextRequestMayStart.future;

    await myTurn;
    unawaited(
      Future<void>.delayed(
        minimumRequestSpacing,
      ).then((_) => nextRequestMayStart.complete()),
    );

    return request();
  }
}
