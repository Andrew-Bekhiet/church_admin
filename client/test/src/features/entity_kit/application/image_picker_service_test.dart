import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/entity_kit/application/image_picker_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_cropper_platform_interface/image_cropper_platform_interface.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'image_picker_service_test.mocks.dart';

late ProviderContainer container;

@GenerateNiceMocks([
  MockSpec<PermissionHandlerPlatform>(
    as: #PermissionHandlerPlatform_,
  ),
  MockSpec<ImagePickerPlatform>(
    as: #ImagePickerPlatform_,
  ),
  MockSpec<ImageCropperPlatform>(
    as: #ImageCropperPlatform_,
  ),
])
void main() {
  setUp(_setUp);
  tearDown(resetGlobalProviderContainer);

  group(
    'ImagePickerService => showSourceSheet =>',
    () {
      testWidgets(
        'the sheet offers deleting the photo by default',
        (tester) async {
          final capturedContext = await _captureBuildContext(tester);
          final unit = container.read(imagePickerServiceProvider);

          unawaited(unit.showSourceSheet(context: capturedContext));
          await tester.pumpAndSettle();

          expect(
            find.byKey(ImagePickerSourceSheetKeys.deletePhoto),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'the sheet does not offer deleting when the photo cannot be deleted',
        (tester) async {
          final capturedContext = await _captureBuildContext(tester);
          final unit = container.read(imagePickerServiceProvider);

          unawaited(
            unit.showSourceSheet(context: capturedContext, canDelete: false),
          );
          await tester.pumpAndSettle();

          expect(find.byKey(ImagePickerSourceSheetKeys.camera), findsOneWidget);
          expect(
            find.byKey(ImagePickerSourceSheetKeys.deletePhoto),
            findsNothing,
          );
        },
      );

      testWidgets(
        'From Camera',
        (tester) async {
          final capturedContext = await _captureBuildContext(tester);

          final unit = container.read(imagePickerServiceProvider);

          expect(
            unit.showSourceSheet(context: capturedContext),
            completion(ImageSource.camera),
          );

          await tester.pumpAndSettle();

          await tester.tap(find.byKey(ImagePickerSourceSheetKeys.camera));
        },
      );

      testWidgets(
        'From Gallery',
        (tester) async {
          final capturedContext = await _captureBuildContext(tester);

          final unit = container.read(imagePickerServiceProvider);

          expect(
            unit.showSourceSheet(context: capturedContext),
            completion(ImageSource.gallery),
          );

          await tester.pumpAndSettle();

          await tester.tap(find.byKey(ImagePickerSourceSheetKeys.gallery));
        },
      );

      group(
        'Delete =>',
        () {
          testWidgets(
            'Yes',
            (tester) async {
              final capturedContext = await _captureBuildContext(tester);

              final unit = container.read(
                imagePickerServiceProvider,
              );

              expect(
                unit.showSourceSheet(context: capturedContext),
                completion(ImagePickerService.deleteImage),
              );

              await tester.pumpAndSettle();

              await tester.tap(
                find.byKey(ImagePickerSourceSheetKeys.deletePhoto),
              );
              await tester.pumpAndSettle();

              await tester.tap(
                find.byKey(ImagePickerSourceSheetKeys.confirmDeletePhoto),
              );
            },
          );

          testWidgets(
            'No',
            (tester) async {
              final capturedContext = await _captureBuildContext(tester);

              final unit = container.read(
                imagePickerServiceProvider,
              );

              expect(
                unit.showSourceSheet(context: capturedContext),
                completion(null),
              );

              await tester.pumpAndSettle();

              await tester.tap(
                find.byKey(ImagePickerSourceSheetKeys.deletePhoto),
              );
              await tester.pumpAndSettle();

              await tester.tap(
                find.byKey(ImagePickerSourceSheetKeys.declineDeletePhoto),
              );

              Navigator.of(capturedContext).pop();
            },
          );
        },
      );
    },
  );

  group(
    'ImagePickerService => pickAndCropImage =>',
    () {
      setUp(_setUpPickAndCropImage);

      testWidgets(
        'From Camera',
        (tester) async {
          final capturedContext = await _captureBuildContext(tester);

          final unit = container.read(imagePickerServiceProvider);

          await expectLater(
            unit.pickAndCropImage(
              context: capturedContext,
              source: ImageSource.camera,
              cropStyle: CropStyle.circle,
            ),
            completion(
              predicate<XFile>(
                (f) => f.path == '/path/foo/bar/CroppedFile',
              ),
            ),
          );
        },
      );
    },
  );
}

Future<BuildContext> _captureBuildContext(WidgetTester tester) async {
  late BuildContext capturedContext;

  await tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;

              return const SizedBox();
            },
          ),
        ),
      ),
    ),
  );

  return capturedContext;
}

Future<void> _setUpPickAndCropImage() async {
  await _setUpPermissionHandler();

  await _setUpImagePicker();

  await _setUpImageCropper();
}

Future<void> _setUpImageCropper() async {
  final mockImageCropperPlatform = MockImageCropperPlatform();

  when(
    mockImageCropperPlatform.cropImage(
      sourcePath: '/path/foo/bar/XFile',
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: anyNamed('uiSettings'),
    ),
  ).thenAnswer((_) async => CroppedFile('/path/foo/bar/CroppedFile'));

  ImageCropperPlatform.instance = mockImageCropperPlatform;
}

Future<void> _setUpImagePicker() async {
  final mockImagePickerPlatform = MockImagePickerPlatform();

  when(
    mockImagePickerPlatform.getImageFromSource(
      source: ImageSource.camera,
      options: anyNamed('options'),
    ),
  ).thenAnswer((_) async => XFile('/path/foo/bar/XFile'));

  ImagePickerPlatform.instance = mockImagePickerPlatform;
}

Future<void> _setUpPermissionHandler() async {
  final mockPermissionHandlerPlatform = MockPermissionHandlerPlatform();

  when(
    mockPermissionHandlerPlatform.requestPermissions(any),
  ).thenAnswer(
    (i) async => {i.positionalArguments[0][0]: PermissionStatus.granted},
  );

  PermissionHandlerPlatform.instance = mockPermissionHandlerPlatform;
}

class MockPermissionHandlerPlatform extends PermissionHandlerPlatform_
    with MockPlatformInterfaceMixin {}

class MockImagePickerPlatform extends ImagePickerPlatform_
    with MockPlatformInterfaceMixin {}

class MockImageCropperPlatform extends ImageCropperPlatform_
    with MockPlatformInterfaceMixin {}

void _setUp() {
  final overrides = [
    _registerImagePicker(),
    _registerImageCropper(),
  ];

  container = initGlobalProviderContainer(overrides);
}

Override _registerImageCropper() {
  return imageCropperPluginProvider.overrideWithValue(ImageCropper());
}

Override _registerImagePicker() {
  return imagePickerPluginProvider.overrideWithValue(ImagePicker());
}
