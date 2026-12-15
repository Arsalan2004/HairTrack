import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../data/models/doctor_visit_model.dart';
import 'photo_picker_service.dart';

/// Abstraction for picking local prescription files (images or PDFs).
abstract class PrescriptionPickerService {
  Future<PrescriptionAttachment?> pickFromCamera();
  Future<PrescriptionAttachment?> pickFromGallery();
  Future<PrescriptionAttachment?> pickDocumentFile();
}

/// Stage 1 local prescription picker using `image_picker` and `file_selector`.
class DevicePrescriptionPickerService implements PrescriptionPickerService {
  DevicePrescriptionPickerService({
    PhotoPickerService? photoPickerService,
  }) : _photoPickerService = photoPickerService ?? DevicePhotoPickerService();

  final PhotoPickerService _photoPickerService;

  static const XTypeGroup _acceptedFiles = XTypeGroup(
    label: 'PDF or Image',
    extensions: ['pdf', 'jpg', 'jpeg', 'png', 'heic', 'webp'],
    uniformTypeIdentifiers: [
      'com.adobe.pdf',
      'public.image',
    ],
  );

  @override
  Future<PrescriptionAttachment?> pickFromCamera() async {
    final path = await _photoPickerService.pickImage(PhotoPickSource.camera);
    if (path == null || path.isEmpty) return null;
    return _buildAttachment(path, forcedType: PrescriptionFileType.image);
  }

  @override
  Future<PrescriptionAttachment?> pickFromGallery() async {
    final path = await _photoPickerService.pickImage(PhotoPickSource.gallery);
    if (path == null || path.isEmpty) return null;
    return _buildAttachment(path, forcedType: PrescriptionFileType.image);
  }

  @override
  Future<PrescriptionAttachment?> pickDocumentFile() async {
    try {
      final XFile? file = await openFile(acceptedTypeGroups: [_acceptedFiles]);
      if (file == null || file.path.isEmpty) return null;
      return _buildAttachment(file.path, explicitName: file.name);
    } on MissingPluginException catch (error) {
      debugPrint('PrescriptionPickerService MissingPluginException: $error');
      throw const PhotoPickerException(
        'Document picker plugin is not initialized in this build. '
        'Stop the app and run a full rebuild (flutter run).',
      );
    } on PlatformException catch (error) {
      debugPrint(
        'PrescriptionPickerService PlatformException(${error.code}): ${error.message}',
      );
      throw PhotoPickerException(
        error.message ?? 'Could not open file picker (${error.code}).',
      );
    } catch (error) {
      debugPrint('PrescriptionPickerService error: $error');
      throw PhotoPickerException('Could not select prescription file: $error');
    }
  }

  PrescriptionAttachment _buildAttachment(
    String path, {
    String? explicitName,
    PrescriptionFileType? forcedType,
  }) {
    final segments = path.split(RegExp(r'[/\\]'));
    final rawName = (explicitName != null && explicitName.trim().isNotEmpty)
        ? explicitName.trim()
        : (segments.isNotEmpty ? segments.last : 'prescription');

    final lower = rawName.toLowerCase();
    final type = forcedType ??
        (lower.endsWith('.pdf')
            ? PrescriptionFileType.pdf
            : PrescriptionFileType.image);

    return PrescriptionAttachment(
      id: 'rx_${DateTime.now().microsecondsSinceEpoch}',
      path: path,
      fileName: rawName,
      type: type,
    );
  }
}
