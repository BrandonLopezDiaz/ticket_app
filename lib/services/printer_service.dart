import 'dart:convert';
import 'dart:io';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/services/ticket_formatter.dart';

class PrinterDevice {
  const PrinterDevice({required this.name, required this.address});

  final String name;
  final String address;
}

class PrinterService {
  Future<void> requestPermissions() async {
    if (!Platform.isAndroid) {
      return;
    }

    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  Future<List<PrinterDevice>> getPairedDevices() async {
    await requestPermissions();
    final devices = await PrintBluetoothThermal.pairedBluetooths;

    return devices.map((device) {
      final name = _readValue(device, ['name', 'deviceName']).trim();
      final address = _readValue(device, ['macAdress', 'macAddress', 'address']).trim();
      return PrinterDevice(
        name: name.isEmpty ? 'Dispositivo sin nombre' : name,
        address: address,
      );
    }).where((device) => device.address.isNotEmpty).toList();
  }

  Future<bool> connect(String address) async {
    await requestPermissions();
    return PrintBluetoothThermal.connect(macPrinterAddress: address);
  }

  Future<void> printTicket({
    required Ticket ticket,
    required String printerAddress,
  }) async {
    await requestPermissions();

    final connected = await PrintBluetoothThermal.connectionStatus;
    if (!connected) {
      final ok = await connect(printerAddress);
      if (!ok) {
        throw Exception('No se pudo conectar a la impresora Bluetooth.');
      }
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile, codec: latin1);
    final bytes = <int>[];
    final textStyle = PosStyles(codeTable: 'CP1252');

    bytes.addAll(generator.reset());
    bytes.addAll(generator.setGlobalCodeTable('CP1252'));
    final lines = TicketFormatter.asReceiptLines(ticket);
    final headerLines = lines.take(2).toList();
    final bodyLines = lines.skip(2).toList();

    for (final line in headerLines) {
      bytes.addAll(
        generator.text(
          _sanitizeText(line.trim()),
          styles: textStyle.copyWith(align: PosAlign.center, bold: true),
        ),
      );
    }

    final logo = await _loadLogo();
    if (logo != null) {
      bytes.addAll(generator.imageRaster(logo, align: PosAlign.center));
    }

    for (final line in bodyLines) {
      bytes.addAll(generator.text(_sanitizeText(line), styles: textStyle));
    }

    bytes.addAll(generator.feed(2));
    final payload = List<int>.from(bytes);
    final written = await PrintBluetoothThermal.writeBytes(payload);
    if (!written) {
      throw Exception('No se pudo enviar el ticket a la impresora Bluetooth.');
    }
  }

  Future<img.Image?> _loadLogo() async {
    try {
      final data = await rootBundle.load('assets/images/turbogas_logo.png');
      final raw = data.buffer.asUint8List();
      final decoded = img.decodeImage(raw);
      if (decoded == null) {
        return null;
      }
      final maxWidth = decoded.width > 384 ? 384 : decoded.width;
      var targetWidth = (maxWidth ~/ 8) * 8;
      if (targetWidth == 0) {
        targetWidth = 296;
      }
      return img.copyResize(decoded, width: targetWidth);
    } catch (_) {
      return null;
    }
  }

  String _sanitizeText(String value) {
    final normalized = value
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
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

  String _readValue(dynamic source, List<String> keys) {
    final mapSource = _asMap(source);

    for (final key in keys) {
      if (mapSource != null) {
        final dynamic value = mapSource[key];
        if (value != null) {
          return value.toString();
        }
      }

      try {
        final dynamic dynamicSource = source;
        if (key == 'name' && dynamicSource.name != null) {
          return dynamicSource.name.toString();
        }
        if (key == 'deviceName' && dynamicSource.deviceName != null) {
          return dynamicSource.deviceName.toString();
        }
        if (key == 'macAdress' && dynamicSource.macAdress != null) {
          return dynamicSource.macAdress.toString();
        }
        if (key == 'macAddress' && dynamicSource.macAddress != null) {
          return dynamicSource.macAddress.toString();
        }
        if (key == 'address' && dynamicSource.address != null) {
          return dynamicSource.address.toString();
        }
      } catch (_) {}
    }

    return '';
  }

  Map<dynamic, dynamic>? _asMap(dynamic source) {
    if (source is Map) {
      return source;
    }

    try {
      final dynamic json = (source as dynamic).toJson();
      if (json is Map) {
        return json;
      }
    } catch (_) {}

    try {
      final dynamic mapped = (source as dynamic).toMap();
      if (mapped is Map) {
        return mapped;
      }
    } catch (_) {}

    return null;
  }
}
