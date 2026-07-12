import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/services/ticket_formatter.dart';

typedef PngShareCallback = Future<void> Function(File file);
typedef DirectoryProvider = Future<Directory> Function();

class PngReceiptExportResult {
  PngReceiptExportResult({required this.file, required this.bytes});

  final File file;
  final Uint8List bytes;
}

class PngReceiptExportService {
  PngReceiptExportService({
    PngShareCallback? sharePng,
    AssetBundle? assetBundle,
    DirectoryProvider? documentsDirectoryProvider,
    this.logoAssetPath = 'assets/images/turbogas_logo.png',
  }) : _sharePng = sharePng ?? _defaultSharePng,
       _assetBundle = assetBundle ?? rootBundle,
       _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory;

  static const int _receiptWidth = 576;
  static const int _horizontalPadding = 24;
  static const int _verticalPadding = 24;
  static const int _charWidth = 12;
  static const int _lineHeight = 20;
  static const int _maxLogoWidth = 384;

  final PngShareCallback _sharePng;
  final AssetBundle _assetBundle;
  final DirectoryProvider _documentsDirectoryProvider;
  final String logoAssetPath;

  Future<PngReceiptExportResult> exportSingleTicket(Ticket ticket) async {
    final lines = TicketFormatter.asReceiptLines(ticket, width: 42);
    final logo = await _loadLogo();
    final bytes = _renderReceipt(lines, logo: logo);
    final outputDir = await _documentsDirectoryProvider();
    final exportDir = Directory('${outputDir.path}/exports');
    if (!exportDir.existsSync()) {
      await exportDir.create(recursive: true);
    }

    final file = File('${exportDir.path}/ticket_${ticket.folio}.png');
    await file.writeAsBytes(bytes, flush: true);

    return PngReceiptExportResult(file: file, bytes: bytes);
  }

  Future<PngReceiptExportResult> exportAndShare(Ticket ticket) async {
    final result = await exportSingleTicket(ticket);
    await _sharePng(result.file);
    return result;
  }

  static Future<void> _defaultSharePng(File file) {
    return Share.shareXFiles([XFile(file.path, mimeType: 'image/png')]);
  }

  Future<img.Image?> _loadLogo() async {
    if (logoAssetPath.trim().isEmpty) {
      return null;
    }

    try {
      final data = await _assetBundle.load(logoAssetPath);
      final decoded = img.decodeImage(data.buffer.asUint8List());
      if (decoded == null || decoded.width <= 0 || decoded.height <= 0) {
        return null;
      }

      var targetWidth = decoded.width > _maxLogoWidth
          ? _maxLogoWidth
          : decoded.width;
      targetWidth = (targetWidth ~/ 8) * 8;
      if (targetWidth <= 0 || targetWidth == decoded.width) {
        return decoded;
      }

      return img.copyResize(decoded, width: targetWidth);
    } catch (_) {
      return null;
    }
  }

  Uint8List _renderReceipt(List<String> lines, {img.Image? logo}) {
    final logoGap = logo == null ? 0 : 18;
    final logoHeight = logo == null ? 0 : logo.height + logoGap;
    final height =
        (_verticalPadding * 2) + logoHeight + (lines.length * _lineHeight);
    final receipt = img.Image(width: _receiptWidth, height: height);
    final white = img.ColorRgb8(255, 255, 255);
    final black = img.ColorRgb8(0, 0, 0);
    final border = img.ColorRgb8(215, 215, 215);

    img.fill(receipt, color: white);
    img.drawRect(
      receipt,
      x1: 0,
      y1: 0,
      x2: receipt.width - 1,
      y2: receipt.height - 1,
      color: border,
    );

    var y = _verticalPadding;
    if (logo != null) {
      final logoX = (receipt.width - logo.width) ~/ 2;
      img.compositeImage(receipt, logo, dstX: logoX, dstY: y);
      y += logo.height + logoGap;
    }

    for (final line in lines) {
      _drawMonospaceLine(
        receipt,
        line,
        x: _horizontalPadding,
        y: y,
        color: black,
      );
      y += _lineHeight;
    }

    return Uint8List.fromList(img.encodePng(receipt));
  }

  void _drawMonospaceLine(
    img.Image target,
    String line, {
    required int x,
    required int y,
    required img.Color color,
  }) {
    for (var index = 0; index < line.length; index += 1) {
      final char = line[index];
      if (char.trim().isEmpty) {
        continue;
      }
      img.drawString(
        target,
        char,
        font: img.arial14,
        x: x + (index * _charWidth),
        y: y,
        color: color,
      );
    }
  }
}
