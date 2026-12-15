import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

enum PhotoPickSource {
  gallery,
  camera,
}

/// Friendly exception thrown when local image picking fails or is unavailable.
class PhotoPickerException implements Exception {
  const PhotoPickerException(this.message);
  final String message;
}

/// Abstraction over local image selection so tests and Stage 1 UI stay decoupled.
abstract class PhotoPickerService {
  Future<String?> pickImage(PhotoPickSource source);
}

/// Device implementation powered by `image_picker` with no network uploads.
class DevicePhotoPickerService implements PhotoPickerService {
  DevicePhotoPickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pickImage(PhotoPickSource source) async {
    try {
      final imageSource = switch (source) {
        PhotoPickSource.gallery => ImageSource.gallery,
        PhotoPickSource.camera => ImageSource.camera,
      };
      final file = await _picker.pickImage(
        source: imageSource,
        imageQuality: 85,
        maxWidth: 1800,
      );
      return file?.path;
    } on MissingPluginException catch (error) {
      debugPrint('PhotoPickerService MissingPluginException: $error');
      throw const PhotoPickerException(
        'Camera and gallery plugin is not initialized in this build. '
        'Stop the app and run a full rebuild (flutter run).',
      );
    } on PlatformException catch (error) {
      debugPrint(
        'PhotoPickerService PlatformException(${error.code}): ${error.message}',
      );
      if (error.code == 'camera_access_denied' ||
          error.code == 'photo_access_denied') {
        throw PhotoPickerException(
          source == PhotoPickSource.camera
              ? 'Camera permission was denied. Enable camera access in device Settings.'
              : 'Photo library permission was denied. Enable photo access in device Settings.',
        );
      }
      throw PhotoPickerException(
        error.message ??
            (source == PhotoPickSource.camera
                ? 'Could not open camera (${error.code}).'
                : 'Could not open photo gallery (${error.code}).'),
      );
    } on UnimplementedError catch (error) {
      debugPrint('PhotoPickerService UnimplementedError: $error');
      throw PhotoPickerException(
        source == PhotoPickSource.camera
            ? 'Camera capture is not supported on this platform.'
            : 'Gallery selection is not supported on this platform.',
      );
    } catch (error) {
      debugPrint('PhotoPickerService unexpected error: $error');
      throw PhotoPickerException(
        source == PhotoPickSource.camera
            ? 'Camera preview failed: $error'
            : 'Could not open photo gallery: $error',
      );
    }
  }
}
