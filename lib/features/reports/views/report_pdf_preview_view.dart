import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/app_bar.dart';

/// Interactive PDF preview screen with Share, Save, and Print actions.
class ReportPdfPreviewView extends StatelessWidget {
  const ReportPdfPreviewView({
    super.key,
    required this.title,
    required this.fileName,
    required this.pdfBytes,
    required this.onShare,
    required this.onSave,
    required this.onPrint,
  });

  final String title;
  final String fileName;
  final Uint8List pdfBytes;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HairTrackAppBar(
        title: 'PDF Preview',
        subtitle: fileName,
        actions: [
          IconButton(
            tooltip: 'Save PDF',
            icon: const Icon(Icons.save_alt_rounded),
            onPressed: onSave,
          ),
          IconButton(
            tooltip: 'Share PDF',
            icon: const Icon(Icons.share_outlined),
            onPressed: onShare,
          ),
          IconButton(
            tooltip: 'Print PDF',
            icon: const Icon(Icons.print_outlined),
            onPressed: onPrint,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: PdfPreview(
        build: (_) async => pdfBytes,
        pdfFileName: fileName,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        allowPrinting: true,
        allowSharing: true,
        previewPageMargin: const EdgeInsets.all(AppSpacing.md),
        loadingWidget: Center(
          child: CircularProgressIndicator(color: context.palette.primary),
        ),
      ),
    );
  }
}
