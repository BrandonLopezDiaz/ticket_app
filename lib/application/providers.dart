import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:ticket_app/application/business_settings_controller.dart';
import 'package:ticket_app/application/ticket_list_controller.dart';
import 'package:ticket_app/data/repositories/hive_settings_repository.dart';
import 'package:ticket_app/data/repositories/hive_ticket_repository.dart';
import 'package:ticket_app/data/storage/hive_storage.dart';
import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/domain/repositories/settings_repository.dart';
import 'package:ticket_app/domain/repositories/ticket_repository.dart';
import 'package:ticket_app/services/pdf_export_service.dart';
import 'package:ticket_app/services/printer_service.dart';
import 'package:ticket_app/services/png_receipt_export_service.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final box = Hive.box<Map>(HiveStorage.ticketsBoxName);
  return HiveTicketRepository(box);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final box = Hive.box<Map>(HiveStorage.settingsBoxName);
  return HiveSettingsRepository(box);
});

final ticketListControllerProvider =
    StateNotifierProvider<TicketListController, AsyncValue<List<Ticket>>>((
      ref,
    ) {
      final repo = ref.watch(ticketRepositoryProvider);
      final controller = TicketListController(repo);
      controller.loadTickets();
      return controller;
    });

final businessSettingsControllerProvider =
    StateNotifierProvider<
      BusinessSettingsController,
      AsyncValue<BusinessSettings>
    >((ref) {
      final repo = ref.watch(settingsRepositoryProvider);
      return BusinessSettingsController(repo);
    });

final printerServiceProvider = Provider<PrinterService>((ref) {
  return PrinterService();
});

final pdfExportServiceProvider = Provider<PdfExportService>((ref) {
  return PdfExportService();
});

final pngReceiptExportServiceProvider = Provider<PngReceiptExportService>((
  ref,
) {
  return PngReceiptExportService();
});

final selectedPrinterProvider = StateProvider<PrinterDevice?>((ref) => null);
