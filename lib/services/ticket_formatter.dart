import 'package:intl/intl.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

class TicketFormatter {
  static const String fixedBusinessName = 'TIRI GAS';
  static const String fixedBusinessRfc = 'TGA170929AH7';
  static const String fixedBusinessAddress =
      'Autopista km 324 + 600, Lazaro Cardenas, El Tintal, Quintana Roo CP:77366';
  static const String fixedPhone = '+52 9981808227';
  static const String fixedLeaksPhone = '+52 9981808227';
  static const String fixedPermit = 'LP/22141/DIST/AUT/2019';

  static List<String> asReceiptLines(Ticket ticket, {int width = 32}) {
    final dateText = DateFormat(
      'dd MMM yyyy HH:mm:ss',
    ).format(ticket.createdAt);
    final stars = '*' * width;
    final receiptPhone = ticket.businessSnapshot.receiptPhone.trim().isEmpty
        ? fixedPhone
        : ticket.businessSnapshot.receiptPhone.trim();
    final receiptLeaksPhone =
        ticket.businessSnapshot.receiptLeaksPhone.trim().isEmpty
        ? fixedLeaksPhone
        : ticket.businessSnapshot.receiptLeaksPhone.trim();

    final lines = <String>[
      _center('NOTA DE VENTA', width),
      _center('CLIENTE', width),
      _center(fixedBusinessName, width),
      _center('RFC: $fixedBusinessRfc', width),
      ..._wrapText(
        fixedBusinessAddress,
        width,
      ).map((line) => _center(line, width)),
      _center('Tel: $receiptPhone', width),
      _center('Fugas: $receiptLeaksPhone', width),
      _center(fixedPermit, width),
      _center('Ticket: ${ticket.folio}', width),
      stars,
      _fit('Unidad: ${ticket.unitLabel}', width),
      _fit('Lugar de Expedición: ${ticket.placeOfIssueZip}', width),
      _fit('Fecha: $dateText', width),
      _fit('Cuenta: ${ticket.account}', width),
      _fit('Cliente: ${ticket.customerName}', width),
      _fit('Domicilio: ${ticket.customerAddress}', width),
      _fit('RFC: ${ticket.customerRfc}', width),
      stars,
      _row('Producto', 'Cantidad', 'U.M', 'Precio', width),
    ];

    for (final item in ticket.items) {
      lines.add(
        _row(
          item.description,
          item.quantity.toStringAsFixed(1),
          item.unit,
          _money(item.unitPrice),
          width,
        ),
      );
    }

    lines.addAll([
      _right('Importe: ${_money(ticket.total)}', width),
      _right('Subtotal: ${_money(ticket.subtotal)}', width),
      _right(
        'IVA ${(ticket.taxRate * 100).toStringAsFixed(0)}%: ${_money(ticket.taxAmount)}',
        width,
      ),
      _right('Total: ${_money(ticket.total)}', width),
      _center('Forma de Pago', width),
      _center(ticket.paymentMethod.toUpperCase(), width),
      if (ticket.notes.isNotEmpty) _fit('NOTAS: ${ticket.notes}', width),
      _center(
        ticket.businessSnapshot.finalMessage.isEmpty
            ? 'Gracias por su preferencia'
            : ticket.businessSnapshot.finalMessage,
        width,
      ),
    ]);

    return lines.map(_sanitizeText).toList();
  }

  static String _money(double value) {
    return NumberFormat.currency(symbol: r'$', decimalDigits: 2).format(value);
  }

  static String _row(
    String product,
    String qty,
    String unit,
    String price,
    int width,
  ) {
    const productWidth = 9;
    const qtyWidth = 8;
    const gapWidth = 1;
    const unitWidth = 4;
    const priceWidth = 10;
    final row =
        _fit(product, productWidth).padRight(productWidth) +
        _fit(qty, qtyWidth).padLeft(qtyWidth) +
        (' ' * gapWidth) +
        _fit(unit, unitWidth).padRight(unitWidth) +
        _fit(price, priceWidth).padLeft(priceWidth);
    return _fit(row, width);
  }

  static String _center(String text, int width) {
    final safe = _fit(text, width);
    final spaces = ((width - safe.length) / 2).floor();
    return (' ' * spaces) + safe;
  }

  static String _right(String text, int width) {
    final safe = _fit(text, width);
    return safe.padLeft(width);
  }

  static String _fit(String text, int width) {
    final safe = text.replaceAll('\n', ' ').trim();
    if (safe.length <= width) {
      return safe;
    }
    return safe.substring(0, width);
  }

  static String _sanitizeText(String value) {
    final normalized = value
        .replaceAll('á', 'a')
        .replaceAll('Á', 'A')
        .replaceAll('é', 'e')
        .replaceAll('É', 'E')
        .replaceAll('í', 'i')
        .replaceAll('Í', 'I')
        .replaceAll('ó', 'o')
        .replaceAll('Ó', 'O')
        .replaceAll('ú', 'u')
        .replaceAll('Ú', 'U')
        .replaceAll('ñ', 'n')
        .replaceAll('Ñ', 'N')
        .replaceAll('ü', 'u')
        .replaceAll('Ü', 'U');

    final buffer = StringBuffer();
    for (final codeUnit in normalized.codeUnits) {
      if (codeUnit >= 32 && codeUnit <= 126) {
        buffer.writeCharCode(codeUnit);
      } else {
        buffer.write(' ');
      }
    }
    return buffer.toString();
  }

  static List<String> _wrapText(String text, int width) {
    final trimmed = text.replaceAll('\n', ' ').trim();
    if (trimmed.isEmpty) {
      return const [];
    }

    final words = trimmed.split(RegExp(r'\s+'));
    final lines = <String>[];
    var current = StringBuffer();

    for (final word in words) {
      if (current.isEmpty) {
        current.write(word);
        continue;
      }

      final candidateLength = current.length + 1 + word.length;
      if (candidateLength <= width) {
        current.write(' ');
        current.write(word);
      } else {
        lines.add(current.toString());
        current = StringBuffer(word);
      }
    }

    if (current.isNotEmpty) {
      lines.add(current.toString());
    }

    return lines;
  }

  static final PosStyles textStyle = PosStyles(codeTable: 'CP1252');
}
