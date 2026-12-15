import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

/// Exception thrown when sharing, saving, or printing a generated PDF fails.
class ReportExportException implements Exception {
  const ReportExportException(this.message);
  final String message;
}

/// Handles local Share, Save, and Print actions for generated PDF reports.
abstract class ReportExportService {
  Future<void> sharePdf(Uint8List bytes, String fileName);
  Future<String> savePdf(Uint8List bytes, String fileName);
  Future<void> printPdf(Uint8List bytes, String title);
}

/// Device implementation backed by `printing` and `path_provider`.
class DeviceReportExportService implements ReportExportService {
  @override
  Future<void> sharePdf(Uint8List bytes, String fileName) async {
    try {
      await Printing.sharePdf(bytes: bytes, filename: fileName);
    } catch (error) {
      debugPrint('ReportExportService.sharePdf error: $error');
      throw const ReportExportException(
        'Unable to open the system share sheet on this device.',
      );
    }
  }

  @override
  Future<String> savePdf(Uint8List bytes, String fileName) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final sanitized = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final file = File('${dir.path}/$sanitized');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (error) {
      debugPrint('ReportExportService.savePdf error: $error');
      throw const ReportExportException(
        'Could not save the PDF report to local storage.',
      );
    }
  }

  @override
  Future<void> printPdf(Uint8List bytes, String title) async {
    try {
      await Printing.layoutPdf(
        name: title,
        onLayout: (_) async => bytes,
      );
    } catch (error) {
      debugPrint('ReportExportService.printPdf error: $error');
      throw const ReportExportException(
        'Printing is unavailable on this device.',
      );
    }
  }
}
