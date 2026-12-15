import 'dart:io';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/date_formatter.dart';
import '../../../data/models/photo_category.dart';
import '../models/report_models.dart';

/// Builds a multi-section HairTrack PDF document from local Stage 1 data.
class ReportPdfGenerator {
  static const PdfColor _primary = PdfColor.fromInt(0xFF1F7A6B);
  static const PdfColor _primaryLight = PdfColor.fromInt(0xFFE3F2EE);
  static const PdfColor _textPrimary = PdfColor.fromInt(0xFF16201E);
  static const PdfColor _textSecondary = PdfColor.fromInt(0xFF566562);
  static const PdfColor _border = PdfColor.fromInt(0xFFE0E7E4);
  static const PdfColor _bgMuted = PdfColor.fromInt(0xFFF6F8F7);

  /// Generates PDF bytes for [bundle].
  Future<Uint8List> generate(ReportDataBundle bundle) async {
    final doc = pw.Document(
      title: bundle.config.title,
      author: bundle.profile.name,
    );

    final imageCache = <String, pw.MemoryImage>{};
    if (bundle.config.includePhotos || bundle.config.includeComparisons) {
      for (final session in bundle.sessions) {
        for (final path in session.photos.values) {
          if (!imageCache.containsKey(path)) {
            final loaded = await _loadImage(path);
            if (loaded != null) {
              imageCache[path] = loaded;
            }
          }
        }
      }
      for (final pair in bundle.comparisons) {
        for (final session in [pair.beforeSession, pair.afterSession]) {
          final path = session.photos[pair.category];
          if (path != null && !imageCache.containsKey(path)) {
            final loaded = await _loadImage(path);
            if (loaded != null) {
              imageCache[path] = loaded;
            }
          }
        }
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => _buildPageHeader(bundle, context.pageNumber),
        footer: (context) => _buildPageFooter(context),
        build: (context) {
          final widgets = <pw.Widget>[
            _buildSummaryBlock(bundle),
          ];

          if (bundle.config.includeTreatments) {
            widgets.addAll(_buildTreatmentSection(bundle));
          }
          if (bundle.config.includePhotos) {
            widgets.addAll(_buildPhotoSessionsSection(bundle, imageCache));
          }
          if (bundle.config.includeComparisons) {
            widgets.addAll(_buildComparisonsSection(bundle, imageCache));
          }
          if (bundle.config.includeMedications) {
            widgets.addAll(_buildMedicationSection(bundle));
          }
          if (bundle.config.includeDoctorVisits) {
            widgets.addAll(_buildDoctorVisitsSection(bundle));
          }

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  Future<pw.MemoryImage?> _loadImage(String path) async {
    try {
      if (path.startsWith('assets/')) {
        final data = await rootBundle.load(path);
        return pw.MemoryImage(data.buffer.asUint8List());
      }
      final file = File(path);
      if (await file.exists()) {
        return pw.MemoryImage(await file.readAsBytes());
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  pw.Widget _buildPageHeader(ReportDataBundle bundle, int pageNumber) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _border)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                bundle.config.title,
                style: pw.TextStyle(
                  fontSize: pageNumber == 1 ? 18 : 12,
                  fontWeight: pw.FontWeight.bold,
                  color: _primary,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                'Patient: ${bundle.profile.name}  |  '
                '${DateFormatter.formatMedium(bundle.config.startDate)} - '
                '${DateFormatter.formatMedium(bundle.config.endDate)}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: _textSecondary,
                ),
              ),
            ],
          ),
          pw.Text(
            'HairTrack',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPageFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _border)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Generated locally on ${DateFormatter.formatMedium(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 8.5, color: _textSecondary),
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8.5, color: _textSecondary),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryBlock(ReportDataBundle bundle) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _primaryLight,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _summaryMetric('Tracking Duration', bundle.trackingDurationLabel),
          _summaryMetric('Days Active', '${bundle.elapsedDays} days'),
          _summaryMetric('Photo Sessions', '${bundle.sessions.length}'),
          _summaryMetric('Total Photos', '${bundle.totalPhotos}'),
        ],
      ),
    );
  }

  pw.Widget _summaryMetric(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 8.5, color: _textSecondary),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: _textPrimary,
          ),
        ),
      ],
    );
  }

  pw.Widget _sectionHeading(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 8),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: _primary,
        ),
      ),
    );
  }

  List<pw.Widget> _buildTreatmentSection(ReportDataBundle bundle) {
    final items = bundle.treatments;
    return [
      _sectionHeading('Treatment History (${items.length})'),
      if (items.isEmpty)
        pw.Text(
          'No treatments in the selected date range.',
          style: const pw.TextStyle(fontSize: 10, color: _textSecondary),
        )
      else
        ...items.map(
          (t) => pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: _bgMuted,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      t.name,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: _textPrimary,
                      ),
                    ),
                    pw.Text(
                      t.isActiveAt() ? 'Active' : 'Completed',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: _primary,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  '${t.dosage} | ${t.frequency} | Started ${DateFormatter.formatMedium(t.startDate)}'
                  '${t.endDate != null ? ' - Ended ${DateFormatter.formatMedium(t.endDate!)}' : ' (Ongoing)'}',
                  style: const pw.TextStyle(
                    fontSize: 9.5,
                    color: _textSecondary,
                  ),
                ),
                if (t.doctorInstructions.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Instructions: ${t.doctorInstructions}',
                    style: const pw.TextStyle(
                      fontSize: 9.5,
                      color: _textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
    ];
  }

  List<pw.Widget> _buildPhotoSessionsSection(
    ReportDataBundle bundle,
    Map<String, pw.MemoryImage> imageCache,
  ) {
    final sessions = bundle.sessions;
    return [
      _sectionHeading('Photographs Grouped by Date (${sessions.length} Sessions)'),
      if (sessions.isEmpty)
        pw.Text(
          'No photo sessions in the selected date range.',
          style: const pw.TextStyle(fontSize: 10, color: _textSecondary),
        )
      else
        ...sessions.map((session) {
          final cats = session.availableCategories;
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Week ${session.weekNumber} | ${DateFormatter.formatMedium(session.date)} '
                  '(${cats.map((c) => c.label).join(', ')})',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _textPrimary,
                  ),
                ),
                if (session.notes.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Notes: ${session.notes}',
                    style: const pw.TextStyle(
                      fontSize: 9.5,
                      color: _textSecondary,
                    ),
                  ),
                ],
                if (cats.isNotEmpty) ...[
                  pw.SizedBox(height: 8),
                  pw.Row(
                    children: PhotoCategory.values.map((category) {
                      final path = session.photos[category];
                      final mem = path == null ? null : imageCache[path];
                      return pw.Expanded(
                        child: pw.Padding(
                          padding: const pw.EdgeInsets.only(right: 6),
                          child: pw.Column(
                            children: [
                              pw.Container(
                                height: 90,
                                decoration: pw.BoxDecoration(
                                  color: _bgMuted,
                                  border: pw.Border.all(color: _border),
                                  borderRadius: pw.BorderRadius.circular(4),
                                ),
                                child: mem != null
                                    ? pw.Image(mem, fit: pw.BoxFit.contain)
                                    : pw.Center(
                                        child: pw.Text(
                                          '-',
                                          style: const pw.TextStyle(
                                            fontSize: 9,
                                            color: _textSecondary,
                                          ),
                                        ),
                                      ),
                              ),
                              pw.SizedBox(height: 3),
                              pw.Text(
                                category.label,
                                style: const pw.TextStyle(
                                  fontSize: 8.5,
                                  color: _textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          );
        }),
    ];
  }

  List<pw.Widget> _buildComparisonsSection(
    ReportDataBundle bundle,
    Map<String, pw.MemoryImage> imageCache,
  ) {
    final pairs = bundle.comparisons;
    return [
      _sectionHeading('Before-and-After Comparisons (${pairs.length})'),
      if (pairs.isEmpty)
        pw.Text(
          'At least 2 sessions in the same category are required for comparisons.',
          style: const pw.TextStyle(fontSize: 10, color: _textSecondary),
        )
      else
        ...pairs.map((pair) {
          final beforePath = pair.beforeSession.photos[pair.category];
          final afterPath = pair.afterSession.photos[pair.category];
          final beforeImg = beforePath == null ? null : imageCache[beforePath];
          final afterImg = afterPath == null ? null : imageCache[afterPath];

          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${pair.category.label} Comparison',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _textPrimary,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: _comparisonPhotoCell(
                        'Before | Week ${pair.beforeSession.weekNumber} '
                        '(${DateFormatter.formatMedium(pair.beforeSession.date)})',
                        beforeImg,
                      ),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: _comparisonPhotoCell(
                        'After | Week ${pair.afterSession.weekNumber} '
                        '(${DateFormatter.formatMedium(pair.afterSession.date)})',
                        afterImg,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
    ];
  }

  pw.Widget _comparisonPhotoCell(String caption, pw.MemoryImage? image) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          caption,
          style: const pw.TextStyle(fontSize: 8.5, color: _textSecondary),
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          height: 120,
          width: double.infinity,
          decoration: pw.BoxDecoration(
            color: _bgMuted,
            borderRadius: pw.BorderRadius.circular(4),
            border: pw.Border.all(color: _border),
          ),
          child: image != null
              ? pw.Image(image, fit: pw.BoxFit.contain)
              : pw.Center(
                  child: pw.Text(
                    'Image unavailable',
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: _textSecondary,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  List<pw.Widget> _buildMedicationSection(ReportDataBundle bundle) {
    final logs = bundle.medicationLogs;
    return [
      _sectionHeading(
        'Medication History (${bundle.takenMedicationsCount} taken, '
        '${bundle.missedMedicationsCount} missed)',
      ),
      if (logs.isEmpty)
        pw.Text(
          'No medication logs in the selected date range.',
          style: const pw.TextStyle(fontSize: 10, color: _textSecondary),
        )
      else
        pw.Table(
          border: pw.TableBorder.all(color: _border),
          columnWidths: const {
            0: pw.FlexColumnWidth(1.4),
            1: pw.FlexColumnWidth(2.2),
            2: pw.FlexColumnWidth(1.0),
            3: pw.FlexColumnWidth(2.6),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _bgMuted),
              children: [
                _tableHeader('Date'),
                _tableHeader('Medication'),
                _tableHeader('Status'),
                _tableHeader('Notes'),
              ],
            ),
            ...logs.map(
              (log) => pw.TableRow(
                children: [
                  _tableCell(DateFormatter.formatMedium(log.date)),
                  _tableCell(log.medicationName),
                  _tableCell(log.status.label),
                  _tableCell(log.notes.isEmpty ? '-' : log.notes),
                ],
              ),
            ),
          ],
        ),
    ];
  }

  List<pw.Widget> _buildDoctorVisitsSection(ReportDataBundle bundle) {
    final visits = bundle.doctorVisits;
    return [
      _sectionHeading('Doctor Visit History (${visits.length})'),
      if (visits.isEmpty)
        pw.Text(
          'No doctor visits recorded in the selected date range.',
          style: const pw.TextStyle(fontSize: 10, color: _textSecondary),
        )
      else
        ...visits.map(
          (visit) => pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: _bgMuted,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _border),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${visit.doctorName} | ${DateFormatter.formatMedium(visit.appointmentDate)}',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _textPrimary,
                  ),
                ),
                if (visit.observations.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Observations: ${visit.observations}',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                ],
                if (visit.doctorInstructions.trim().isNotEmpty) ...[
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Instructions: ${visit.doctorInstructions}',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                ],
                if (visit.nextAppointmentDate != null) ...[
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Next appointment: ${DateFormatter.formatMedium(visit.nextAppointmentDate!)}',
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: _primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
    ];
  }

  pw.Widget _tableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9.5,
          fontWeight: pw.FontWeight.bold,
          color: _textPrimary,
        ),
      ),
    );
  }

  pw.Widget _tableCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 9, color: _textPrimary),
      ),
    );
  }
}
