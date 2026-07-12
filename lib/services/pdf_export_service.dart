import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/services/ticket_formatter.dart';

typedef PdfShareCallback =
    Future<void> Function({required Uint8List bytes, required String filename});

class PdfExportResult {
  PdfExportResult({required this.file, required this.bytes});

  final File file;
  final Uint8List bytes;
}

class PdfExportService {
  PdfExportService({PdfShareCallback? sharePdf})
    : _sharePdf = sharePdf ?? Printing.sharePdf;

  final PdfShareCallback _sharePdf;

  Future<PdfExportResult> exportAllTickets(List<Ticket> tickets) async {
    final sorted = [...tickets]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final doc = pw.Document();
    final mono = await PdfGoogleFonts.robotoMonoRegular();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return sorted
              .map((ticket) => _ticketBlock(ticket, mono))
              .expand((widgets) => widgets)
              .toList();
        },
      ),
    );

    final bytes = await doc.save();
    final outputDir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${outputDir.path}/exports');
    if (!exportDir.existsSync()) {
      await exportDir.create(recursive: true);
    }

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${exportDir.path}/tickets_$timestamp.pdf');
    await file.writeAsBytes(bytes, flush: true);

    return PdfExportResult(file: file, bytes: bytes);
  }

  Future<PdfExportResult> exportSingleTicket(Ticket ticket) async {
    final doc = pw.Document();
    final mono = await PdfGoogleFonts.robotoMonoRegular();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => _ticketBlock(ticket, mono),
      ),
    );

    final bytes = await doc.save();
    final outputDir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${outputDir.path}/exports');
    if (!exportDir.existsSync()) {
      await exportDir.create(recursive: true);
    }

    final file = File('${exportDir.path}/ticket_${ticket.folio}.pdf');
    await file.writeAsBytes(bytes, flush: true);

    return PdfExportResult(file: file, bytes: bytes);
  }

  Future<PdfExportResult> exportAndShare(Ticket ticket) async {
    final result = await exportSingleTicket(ticket);
    await _sharePdf(
      bytes: result.bytes,
      filename: result.file.uri.pathSegments.last,
    );
    return result;
  }

  List<pw.Widget> _ticketBlock(Ticket ticket, pw.Font mono) {
    final lines = TicketFormatter.asReceiptLines(ticket, width: 42);

    return [
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey700, width: 0.7),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: lines
              .map(
                (line) =>
                    pw.Text(line, style: pw.TextStyle(font: mono, fontSize: 9)),
              )
              .toList(),
        ),
      ),
      pw.SizedBox(height: 12),
    ];
  }
}
