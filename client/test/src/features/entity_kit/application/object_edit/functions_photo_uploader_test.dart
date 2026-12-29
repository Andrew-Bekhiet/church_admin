import 'dart:typed_data';

import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/mock_functions_service.dart';

void main() {
  final person = Person(id: 'p1', name: 'مينا');
  final imageInfo = person.imageInfo;

  late MockFunctionsService functions;
  late FunctionsPhotoUploader uploader;

  setUpAll(() => registerFallbackValue(const Stream<List<int>>.empty()));

  setUp(() {
    functions = MockFunctionsService();
    uploader = FunctionsPhotoUploader(functions);
  });

  test('deleting a photo deletes the one of that person', () async {
    when(
      () => functions.deletePhoto(imageInfo.table, imageInfo.id),
    ).thenAnswer((_) async {});

    await uploader.deletePhotoOf(person);

    verify(() => functions.deletePhoto(imageInfo.table, imageInfo.id));
  });

  test('a new photo goes to the address the server gives for it', () async {
    const uploadUrl = 'https://example.com/upload';
    when(
      () => functions.getUploadUrl(
        imageInfo.table,
        imageInfo.id,
        contentType: 'image/png',
      ),
    ).thenAnswer((_) async => uploadUrl);
    when(
      () => functions.uploadPhoto(
        url: any(named: 'url'),
        fileStream: any(named: 'fileStream'),
        contentType: any(named: 'contentType'),
        fileLength: any(named: 'fileLength'),
        onSendProgress: any(named: 'onSendProgress'),
      ),
    ).thenAnswer((_) async => Response(requestOptions: RequestOptions()));
    final photo = XFile.fromData(Uint8List(3), path: 'photo.png', length: 3);

    await uploader.uploadPhotoOf(person, photo, onProgress: (_) {});

    verify(
      () => functions.uploadPhoto(
        url: uploadUrl,
        fileStream: any(named: 'fileStream'),
        contentType: 'image/png',
        fileLength: 3,
        onSendProgress: any(named: 'onSendProgress'),
      ),
    );
  });
}
