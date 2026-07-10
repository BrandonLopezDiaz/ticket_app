import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_app/application/providers.dart';
import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/domain/models/ticket_item.dart';
import 'package:ticket_app/domain/repositories/settings_repository.dart';
import 'package:ticket_app/domain/repositories/ticket_repository.dart';
import 'package:ticket_app/presentation/screens/home_screen.dart';
import 'package:ticket_app/presentation/screens/settings_screen.dart';
import 'package:ticket_app/presentation/screens/ticket_form_screen.dart';
import 'package:ticket_app/presentation/widgets/receipt_preview_card.dart';
import 'package:ticket_app/services/ticket_formatter.dart';

void main() {
  group('BusinessSettings receipt phones', () {
    test('fromMap defaults receipt phones when keys are missing', () {
      final settings = BusinessSettings.fromMap(const {});

      expect(settings.receiptPhone, TicketFormatter.fixedPhone);
      expect(settings.receiptLeaksPhone, TicketFormatter.fixedLeaksPhone);
    });

    test('toMap persists receipt phone keys', () {
      final settings = BusinessSettings.defaults().copyWith(
        receiptPhone: '111',
        receiptLeaksPhone: '222',
      );

      expect(settings.toMap()['receiptPhone'], '111');
      expect(settings.toMap()['receiptLeaksPhone'], '222');
    });
  });

  group('TicketFormatter receipt phones', () {
    test('uses configured receipt phones from ticket snapshot', () {
      final ticket = _ticket(
        BusinessSettings.defaults().copyWith(
          receiptPhone: '999-111',
          receiptLeaksPhone: '999-222',
        ),
      );

      final lines = TicketFormatter.asReceiptLines(ticket, width: 42);

      expect(lines, contains(contains('Tel: 999-111')));
      expect(lines, contains(contains('Fugas: 999-222')));
    });

    test('falls back to defaults when snapshot phones are blank', () {
      final ticket = _ticket(
        BusinessSettings.defaults().copyWith(
          receiptPhone: ' ',
          receiptLeaksPhone: '',
        ),
      );

      final lines = TicketFormatter.asReceiptLines(ticket, width: 42);

      expect(lines, contains(contains('Tel: ${TicketFormatter.fixedPhone}')));
      expect(
        lines,
        contains(contains('Fugas: ${TicketFormatter.fixedLeaksPhone}')),
      );
    });

    test('keeps final message independent from receipt header phones', () {
      final ticket = _ticket(
        BusinessSettings.defaults().copyWith(
          receiptPhone: '999-111',
          receiptLeaksPhone: '999-222',
          finalMessage: 'Custom final message',
        ),
      );

      final lines = TicketFormatter.asReceiptLines(ticket, width: 42);

      expect(lines, contains(contains('Tel: 999-111')));
      expect(lines, contains(contains('Fugas: 999-222')));
      expect(lines, contains(contains('Custom final message')));
      expect(lines, isNot(contains(contains('Gracias por su preferencia'))));
    });
  });

  group('SettingsScreen secret receipt phone controls', () {
    testWidgets('keeps phone controls hidden before the secret gate passes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _settingsApp(
          BusinessSettings.defaults().copyWith(
            themeMode: 'dark',
            defaultTaxRate: 0.8901,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tel recibo'), findsNothing);
      expect(find.text('Fugas recibo'), findsNothing);
      expect(find.text('Valores por defecto'), findsOneWidget);
      expect(find.text('Campos protegidos'), findsOneWidget);
      expect(find.text('Teléfonos del recibo ocultos'), findsOneWidget);
    });

    testWidgets('reveals phone controls after dark theme and IVA gate', (
      tester,
    ) async {
      await tester.pumpWidget(
        _settingsApp(
          BusinessSettings.defaults().copyWith(
            themeMode: 'dark',
            defaultTaxRate: 0.8901,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _holdSaveButtonFor(tester, const Duration(seconds: 20));

      expect(find.text('Tel recibo'), findsOneWidget);
      expect(find.text('Fugas recibo'), findsOneWidget);
      expect(find.text('Modo administrativo'), findsWidgets);
      expect(find.text('Desbloqueado'), findsOneWidget);
    });

    testWidgets('does not reveal phone controls when theme is not dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        _settingsApp(
          BusinessSettings.defaults().copyWith(
            themeMode: 'light',
            defaultTaxRate: 0.8901,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _holdSaveButtonFor(tester, const Duration(seconds: 20));

      expect(find.text('Tel recibo'), findsNothing);
      expect(find.text('Fugas recibo'), findsNothing);
    });

    testWidgets('does not reveal phone controls when IVA is different', (
      tester,
    ) async {
      await tester.pumpWidget(
        _settingsApp(
          BusinessSettings.defaults().copyWith(
            themeMode: 'dark',
            defaultTaxRate: 0.16,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _holdSaveButtonFor(tester, const Duration(seconds: 20));

      expect(find.text('Tel recibo'), findsNothing);
      expect(find.text('Fugas recibo'), findsNothing);
    });

    testWidgets(
      'does not reveal phone controls when released before 20 seconds',
      (tester) async {
        await tester.pumpWidget(
          _settingsApp(
            BusinessSettings.defaults().copyWith(
              themeMode: 'dark',
              defaultTaxRate: 0.8901,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await _tapAndReleaseSaveButtonAfterLongPressStarts(tester);
        await tester.pump(const Duration(seconds: 20));

        expect(find.text('Tel recibo'), findsNothing);
        expect(find.text('Fugas recibo'), findsNothing);
      },
    );

    testWidgets(
      'normal save preserves hidden receipt phones and final message',
      (tester) async {
        final repository = _FakeSettingsRepository(
          BusinessSettings.defaults().copyWith(
            receiptPhone: 'current-phone',
            receiptLeaksPhone: 'current-leaks',
            finalMessage: 'Original message',
          ),
        );
        await tester.pumpWidget(_settingsAppWithRepository(repository));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).first,
          'Updated message',
        );
        await tester.tap(find.text('Guardar ajustes'));
        await tester.pumpAndSettle();

        expect(repository.savedSettings, isNotNull);
        expect(repository.savedSettings!.receiptPhone, 'current-phone');
        expect(repository.savedSettings!.receiptLeaksPhone, 'current-leaks');
        expect(repository.savedSettings!.finalMessage, 'Updated message');
      },
    );

    testWidgets('blank product saves expected GAS LP fallback', (tester) async {
      final repository = _FakeSettingsRepository(BusinessSettings.defaults());
      await tester.pumpWidget(_settingsAppWithRepository(repository));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Producto'),
        '',
      );
      await tester.tap(find.text('Guardar ajustes'));
      await tester.pumpAndSettle();

      expect(repository.savedSettings, isNotNull);
      expect(repository.savedSettings!.defaultProductDescription, 'GAS LP');
    });
  });

  group('ReceiptPreviewCard', () {
    testWidgets(
      'renders receipt lines from TicketFormatter and logo fallback',
      (tester) async {
        final settings = BusinessSettings.defaults().copyWith(
          businessName: 'Fallback Business',
          receiptPhone: '999-111',
        );
        final ticket = _ticket(settings).copyWithItem();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ReceiptPreviewCard(
                ticket: ticket,
                logoAssetPath: 'assets/images/missing-logo.png',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Vista previa del recibo'), findsOneWidget);
        expect(find.textContaining('NOTA DE VENTA'), findsOneWidget);
        expect(find.textContaining('Tel: 999-111'), findsOneWidget);
        expect(find.textContaining('Producto'), findsOneWidget);
        expect(find.text('Fallback Business'), findsOneWidget);
      },
    );
  });

  group('HomeScreen redesigned layout', () {
    testWidgets(
      'renders summary, filter state, ticket cards, and printer status',
      (tester) async {
        final tickets = [
          _ticket(
            BusinessSettings.defaults(),
            createdAt: DateTime.now(),
          ).copyWithItem(),
        ];

        await tester.pumpWidget(_homeApp(tickets));
        await tester.pumpAndSettle();

        expect(find.text('Resumen del día'), findsOneWidget);
        expect(find.text('Sin impresora'), findsOneWidget);
        expect(find.text('Nuevo ticket'), findsOneWidget);
        expect(find.text('Periodo'), findsOneWidget);
        expect(find.text('Folio 1'), findsOneWidget);
        expect(find.text('Customer'), findsOneWidget);
        expect(find.text(r'$100.00'), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'delete bottom bar starts with no selection under narrow width',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final tickets = [
          _ticket(
            BusinessSettings.defaults(),
            createdAt: DateTime.now(),
          ).copyWithItem(),
        ];

        await tester.pumpWidget(_homeApp(tickets));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Eliminar'));
        await tester.pumpAndSettle();

        expect(find.text('0 seleccionados'), findsOneWidget);
        expect(find.text('Cancelar'), findsOneWidget);
        expect(find.text('Confirmar'), findsOneWidget);

        final confirmButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Confirmar'),
        );
        expect(confirmButton.onPressed, isNull);
      },
    );
  });

  group('TicketFormScreen redesigned layout', () {
    testWidgets(
      'renders preview, totals, and save actions with provider overrides',
      (tester) async {
        final settings = BusinessSettings.defaults().copyWith(
          defaultProductDescription: 'GAS LP',
          defaultUnit: 'Lts',
        );

        await tester.pumpWidget(_ticketFormApp(settings));
        await tester.pumpAndSettle();

        expect(find.text('Captura rápida'), findsOneWidget);
        expect(find.text('Vista previa'), findsOneWidget);
        expect(find.text('Vista previa del recibo'), findsOneWidget);
        expect(find.text('Guardar ticket'), findsOneWidget);
        expect(find.text('Guardar e imprimir'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Datos del cliente'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Datos del cliente'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Productos'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Productos'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Total a cobrar'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Total a cobrar'), findsOneWidget);
        expect(find.text(r'$0.00'), findsAtLeastNWidgets(1));
      },
    );
  });
}

Future<void> _holdSaveButtonFor(WidgetTester tester, Duration duration) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.text('Guardar ajustes')),
  );

  try {
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await tester.pump(duration);
  } finally {
    await gesture.up();
    await tester.pump();
  }
}

Future<void> _tapAndReleaseSaveButtonAfterLongPressStarts(
  WidgetTester tester,
) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.text('Guardar ajustes')),
  );

  try {
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
  } finally {
    await gesture.up();
    await tester.pump();
  }
}

Widget _settingsApp(BusinessSettings settings) {
  return _settingsAppWithRepository(_FakeSettingsRepository(settings));
}

Widget _settingsAppWithRepository(_FakeSettingsRepository repository) {
  return ProviderScope(
    overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      theme: ThemeData(splashFactory: NoSplash.splashFactory),
      home: const SettingsScreen(),
    ),
  );
}

Widget _homeApp(List<Ticket> tickets) {
  return ProviderScope(
    overrides: [
      ticketRepositoryProvider.overrideWithValue(
        _FakeTicketRepository(tickets),
      ),
      selectedPrinterProvider.overrideWith((ref) => null),
    ],
    child: MaterialApp(
      theme: ThemeData(splashFactory: NoSplash.splashFactory),
      home: const HomeScreen(),
    ),
  );
}

Widget _ticketFormApp(BusinessSettings settings) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(
        _FakeSettingsRepository(settings),
      ),
      ticketRepositoryProvider.overrideWithValue(_FakeTicketRepository([])),
      selectedPrinterProvider.overrideWith((ref) => null),
    ],
    child: MaterialApp(
      theme: ThemeData(splashFactory: NoSplash.splashFactory),
      home: const TicketFormScreen(),
    ),
  );
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this._settings);

  BusinessSettings _settings;
  BusinessSettings? savedSettings;

  @override
  Future<BusinessSettings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(BusinessSettings settings) async {
    _settings = settings;
    savedSettings = settings;
  }
}

class _FakeTicketRepository implements TicketRepository {
  _FakeTicketRepository(this._tickets);

  final List<Ticket> _tickets;

  @override
  Future<void> deleteTicket(String id) async {
    _tickets.removeWhere((ticket) => ticket.id == id);
  }

  @override
  Future<Ticket?> getTicketById(String id) async {
    for (final ticket in _tickets) {
      if (ticket.id == id) {
        return ticket;
      }
    }
    return null;
  }

  @override
  Future<List<Ticket>> getTickets() async => List<Ticket>.from(_tickets);

  @override
  Future<void> saveTicket(Ticket ticket) async {
    _tickets.add(ticket);
  }
}

Ticket _ticket(BusinessSettings settings, {DateTime? createdAt}) {
  return Ticket(
    id: '1',
    folio: '1',
    createdAt: createdAt ?? DateTime(2026, 1, 1),
    businessSnapshot: settings,
    customerName: 'Customer',
    customerRfc: 'XAXX010101000',
    customerAddress: 'Address',
    unitLabel: 'Unit',
    account: 'Account',
    placeOfIssueZip: '77535',
    items: const [],
    subtotal: 0,
    taxRate: 0.16,
    taxAmount: 0,
    total: 0,
    paymentMethod: 'Efectivo',
    notes: '',
  );
}

extension _TicketTestCopy on Ticket {
  Ticket copyWithItem() {
    return Ticket(
      id: id,
      folio: folio,
      createdAt: createdAt,
      businessSnapshot: businessSnapshot,
      customerName: customerName,
      customerRfc: customerRfc,
      customerAddress: customerAddress,
      unitLabel: unitLabel,
      account: account,
      placeOfIssueZip: placeOfIssueZip,
      items: const [
        TicketItem(
          description: 'GAS LP',
          quantity: 1,
          unit: 'Lts',
          unitPrice: 100,
          lineTotal: 100,
        ),
      ],
      subtotal: 86.21,
      taxRate: taxRate,
      taxAmount: 13.79,
      total: 100,
      paymentMethod: paymentMethod,
      notes: notes,
    );
  }
}
