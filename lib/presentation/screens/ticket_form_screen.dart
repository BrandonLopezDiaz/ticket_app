import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ticket_app/application/providers.dart';
import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/domain/models/ticket_item.dart';
import 'package:ticket_app/presentation/app_palette.dart';
import 'package:ticket_app/presentation/widgets/receipt_preview_card.dart';

class TicketFormScreen extends ConsumerStatefulWidget {
  const TicketFormScreen({super.key});

  @override
  ConsumerState<TicketFormScreen> createState() => _TicketFormScreenState();
}

class _TicketFormScreenState extends ConsumerState<TicketFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _folioController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerRfcController = TextEditingController();
  final _customerAddressController = TextEditingController();
  final _unitLabelController = TextEditingController();
  final _accountController = TextEditingController();
  final _placeZipController = TextEditingController();
  final _notesController = TextEditingController();
  final _importeController = TextEditingController();
  final _subtotalController = TextEditingController();
  final _ivaController = TextEditingController();
  final _totalController = TextEditingController();

  String _paymentMethod = 'Efectivo';
  final List<_ItemFormData> _itemRows = [];
  bool _manualImporte = false;
  bool _manualSubtotal = false;
  bool _manualIva = false;
  bool _manualTotal = false;

  @override
  void initState() {
    super.initState();
    _folioController.text = DateFormat('yyyyMMddHHmmss').format(DateTime.now());
    _itemRows.add(_newItem(defaultUnit: _defaultSettings.defaultUnit));
    _customerNameController.text = 'PUBLICO EN GENERAL';
    _customerAddressController.text = 'Conocido.';
    _customerRfcController.text = 'XAXX010101000';
    _unitLabelController.text = 'P-24';
    _accountController.text = '999';
    final placeZip = _defaultSettings.placeOfIssueZip.trim().isEmpty
        ? '77535'
        : _defaultSettings.placeOfIssueZip;
    _placeZipController.text = placeZip;
  }

  BusinessSettings get _defaultSettings {
    return ref.read(businessSettingsControllerProvider).valueOrNull ??
        BusinessSettings.defaults();
  }

  _ItemFormData _newItem({required String defaultUnit}) {
    return _ItemFormData(
      description: TextEditingController(
        text: _defaultSettings.defaultProductDescription,
      ),
      quantity: TextEditingController(text: '1'),
      unit: TextEditingController(text: defaultUnit),
      unitPrice: TextEditingController(text: '0'),
    );
  }

  @override
  void dispose() {
    _folioController.dispose();
    _customerNameController.dispose();
    _customerRfcController.dispose();
    _customerAddressController.dispose();
    _unitLabelController.dispose();
    _accountController.dispose();
    _placeZipController.dispose();
    _notesController.dispose();
    _importeController.dispose();
    _subtotalController.dispose();
    _ivaController.dispose();
    _totalController.dispose();
    for (final row in _itemRows) {
      row.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final computedImporte = _calculateImporte();
    final settings = _defaultSettings;
    _syncTotalsIfNeeded(computedImporte, settings.defaultTaxRate);
    final totals = _resolveTotals(computedImporte, settings.defaultTaxRate);
    final previewTicket = _buildDraftTicket(settings, totals);
    final theme = Theme.of(context);
    final bottomActionsStack = MediaQuery.sizeOf(context).width < 392;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo ticket'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'Captura rápida',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: theme.brightness == Brightness.dark
                ? const [AppPalette.darkBase, AppPalette.darkBackground]
                : const [AppPalette.creamBase, AppPalette.creamSurface],
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Stack(
              children: [
                ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    bottomActionsStack ? 152 : 112,
                  ),
                  children: [
                    _SectionCard(
                      title: 'Vista previa',
                      trailing: const _StatusPill(label: '58 mm'),
                      child: ReceiptPreviewCard(
                        ticket: previewTicket,
                        compact: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Datos del cliente',
                      trailing: const _StatusPill(label: 'Folio automático'),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _folioController,
                            decoration: const InputDecoration(
                              labelText: 'Folio',
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                ? 'Ingresa un folio'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _unitLabelController,
                                  decoration: const InputDecoration(
                                    labelText: 'Unidad (ej: P-24)',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _accountController,
                                  decoration: const InputDecoration(
                                    labelText: 'Cuenta',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _customerNameController,
                            decoration: const InputDecoration(
                              labelText: 'Cliente',
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                ? 'Ingresa el nombre del cliente'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _customerRfcController,
                                  decoration: const InputDecoration(
                                    labelText: 'RFC',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _placeZipController,
                                  decoration: const InputDecoration(
                                    labelText: 'CP expedición',
                                  ),
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _customerAddressController,
                            decoration: const InputDecoration(
                              labelText: 'Domicilio',
                            ),
                            minLines: 2,
                            maxLines: 3,
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Productos',
                      trailing: _StatusPill(
                        label:
                            '${_itemRows.length} partida${_itemRows.length == 1 ? '' : 's'}',
                        success: true,
                      ),
                      child: Column(
                        children: [
                          ...List.generate(_itemRows.length, _buildItemCard),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _itemRows.add(
                                    _newItem(defaultUnit: settings.defaultUnit),
                                  );
                                });
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Agregar producto'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Total a cobrar',
                      subtitle: _currency(totals.total),
                      trailing: _StatusPill(
                        label:
                            'IVA ${(settings.defaultTaxRate * 100).toStringAsFixed(0)}%',
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _importeController,
                                  decoration: const InputDecoration(
                                    labelText: 'Importe',
                                    prefixText: r'$',
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: _onImporteChanged,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _subtotalController,
                                  decoration: const InputDecoration(
                                    labelText: 'Subtotal',
                                    prefixText: r'$',
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: _onSubtotalChanged,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _ivaController,
                                  decoration: const InputDecoration(
                                    labelText: 'IVA',
                                    prefixText: r'$',
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: _onIvaChanged,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _totalController,
                                  decoration: const InputDecoration(
                                    labelText: 'Total',
                                    prefixText: r'$',
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: _onTotalChanged,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _paymentMethod,
                            decoration: const InputDecoration(
                              labelText: 'Forma de pago',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Efectivo',
                                child: Text('Efectivo'),
                              ),
                              DropdownMenuItem(
                                value: 'Tarjeta',
                                child: Text('Tarjeta'),
                              ),
                              DropdownMenuItem(
                                value: 'Transferencia',
                                child: Text('Transferencia'),
                              ),
                              DropdownMenuItem(
                                value: 'Otro',
                                child: Text('Otro'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) {
                                return;
                              }
                              setState(() => _paymentMethod = value);
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _notesController,
                            decoration: const InputDecoration(
                              labelText: 'Notas (opcional)',
                            ),
                            minLines: 2,
                            maxLines: 3,
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _BottomActions(
                    onSave: () => _save(printAfterSave: false),
                    onSaveAndPrint: () => _save(printAfterSave: true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(int index) {
    final row = _itemRows[index];
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkSurface : AppPalette.creamBase,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.border(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: row.description,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    inputFormatters: [LengthLimitingTextInputFormatter(9)],
                    maxLength: 9,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    buildCounter:
                        (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) => null,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                IconButton(
                  onPressed: _itemRows.length <= 1
                      ? null
                      : () {
                          setState(() {
                            _itemRows.removeAt(index).dispose();
                          });
                        },
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Quitar producto',
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: row.quantity,
                    decoration: const InputDecoration(labelText: 'Cantidad'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: row.unit,
                    decoration: const InputDecoration(labelText: 'Unidad'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: row.unitPrice,
                    decoration: const InputDecoration(labelText: 'P. Unitario'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [_ZeroPrefixedPriceFormatter()],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? AppPalette.darkSurfaceStrong : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppPalette.border(context)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Importe'),
                  Text(
                    _currency(_rowTotal(row)),
                    style: TextStyle(
                      color: AppPalette.title(context),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _rowTotal(_ItemFormData row) {
    final qty = _toDouble(row.quantity.text);
    final price = _toDouble(row.unitPrice.text);
    return qty * price;
  }

  double _calculateImporte() {
    return _itemRows.fold<double>(0, (sum, row) => sum + _rowTotal(row));
  }

  void _syncTotalsIfNeeded(double computedImporte, double taxRate) {
    if (!_manualImporte) {
      _setControllerText(_importeController, _fmt(computedImporte));
    }
    final subtotal = computedImporte / (1 + taxRate);
    if (!_manualSubtotal) {
      _setControllerText(_subtotalController, _fmt(subtotal));
    }
    final iva = subtotal * taxRate;
    if (!_manualIva) {
      _setControllerText(_ivaController, _fmt(iva));
    }
    final total = subtotal + iva;
    if (!_manualTotal) {
      _setControllerText(_totalController, _fmt(total));
    }
  }

  _ResolvedTotals _resolveTotals(double computedImporte, double taxRate) {
    final importe = _readOrDefault(_importeController, computedImporte);
    final subtotal = _readOrDefault(
      _subtotalController,
      importe / (1 + taxRate),
    );
    final taxAmount = _readOrDefault(_ivaController, subtotal * taxRate);
    final total = _readOrDefault(_totalController, subtotal + taxAmount);
    return _ResolvedTotals(
      importe: importe,
      subtotal: subtotal,
      taxAmount: taxAmount,
      total: total,
    );
  }

  void _onImporteChanged(String value) {
    _manualImporte = true;
    final importe = _toDouble(value);
    final taxRate = _defaultSettings.defaultTaxRate;
    final subtotal = importe / (1 + taxRate);
    if (!_manualSubtotal) {
      _setControllerText(_subtotalController, _fmt(subtotal));
    }
    final iva = subtotal * taxRate;
    if (!_manualIva) {
      _setControllerText(_ivaController, _fmt(iva));
    }
    final total = subtotal + iva;
    if (!_manualTotal) {
      _setControllerText(_totalController, _fmt(total));
    }
    setState(() {});
  }

  void _onSubtotalChanged(String value) {
    _manualSubtotal = true;
    final subtotal = _toDouble(value);
    final taxRate = _defaultSettings.defaultTaxRate;
    final iva = subtotal * taxRate;
    if (!_manualIva) {
      _setControllerText(_ivaController, _fmt(iva));
    }
    final total = subtotal + iva;
    if (!_manualTotal) {
      _setControllerText(_totalController, _fmt(total));
    }
    setState(() {});
  }

  void _onIvaChanged(String value) {
    _manualIva = true;
    final iva = _toDouble(value);
    final subtotal = _toDouble(_subtotalController.text);
    final total = subtotal + iva;
    if (!_manualTotal) {
      _setControllerText(_totalController, _fmt(total));
    }
    setState(() {});
  }

  void _onTotalChanged(String value) {
    _manualTotal = true;
    setState(() {});
  }

  double _readOrDefault(TextEditingController controller, double fallback) {
    final raw = controller.text.trim();
    if (raw.isEmpty) {
      return fallback;
    }
    return _toDouble(raw);
  }

  String _fmt(double value) => value.toStringAsFixed(2);

  String _currency(double value) => '\$${value.toStringAsFixed(2)}';

  void _setControllerText(TextEditingController controller, String value) {
    if (controller.text == value) {
      return;
    }
    controller.value = controller.value.copyWith(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _save({required bool printAfterSave}) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final settings = _defaultSettings;
    final items = _itemRows
        .map(
          (row) => TicketItem(
            description: row.description.text.trim().isEmpty
                ? settings.defaultProductDescription
                : row.description.text.trim(),
            quantity: _toDouble(row.quantity.text),
            unit: row.unit.text.trim().isEmpty
                ? settings.defaultUnit
                : row.unit.text.trim(),
            unitPrice: _toDouble(row.unitPrice.text),
            lineTotal: _rowTotal(row),
          ),
        )
        .where((item) => item.description.isNotEmpty && item.quantity > 0)
        .toList();

    if (items.isEmpty) {
      _show('Agrega al menos un producto válido.');
      return;
    }

    final now = DateTime.now();
    final folio = _folioController.text.trim();
    final computedImporte = items.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal,
    );
    final taxRate = settings.defaultTaxRate;
    final totals = _resolveTotals(computedImporte, taxRate);

    final ticket = Ticket(
      id: now.microsecondsSinceEpoch.toString(),
      folio: folio,
      createdAt: now,
      businessSnapshot: settings,
      customerName: _customerNameController.text.trim().isEmpty
          ? 'PUBLICO EN GENERAL'
          : _customerNameController.text.trim(),
      customerRfc: _customerRfcController.text.trim().isEmpty
          ? 'XAXX010101000'
          : _customerRfcController.text.trim(),
      customerAddress: _customerAddressController.text.trim().isEmpty
          ? 'Conocido.'
          : _customerAddressController.text.trim(),
      unitLabel: _unitLabelController.text.trim().isEmpty
          ? 'P-24'
          : _unitLabelController.text.trim(),
      account: _accountController.text.trim().isEmpty
          ? '999'
          : _accountController.text.trim(),
      placeOfIssueZip: _placeZipController.text.trim().isEmpty
          ? settings.placeOfIssueZip
          : _placeZipController.text.trim(),
      items: items,
      subtotal: totals.subtotal,
      taxRate: taxRate,
      taxAmount: totals.taxAmount,
      total: totals.total,
      paymentMethod: _paymentMethod,
      notes: _notesController.text.trim(),
    );

    await ref.read(ticketListControllerProvider.notifier).addTicket(ticket);

    if (printAfterSave) {
      final selectedPrinter = ref.read(selectedPrinterProvider);
      if (selectedPrinter == null) {
        _show('Ticket guardado. Selecciona impresora para imprimir.');
      } else {
        try {
          final confirm = await _confirmPrint(folio);
          if (!confirm) {
            _show('Impresion cancelada.');
            return;
          }
          await ref
              .read(printerServiceProvider)
              .printTicket(
                ticket: ticket,
                printerAddress: selectedPrinter.address,
              );
          _show('Ticket guardado e impreso.');
        } catch (error) {
          _show('Ticket guardado, pero falló impresión: $error');
        }
      }
    } else {
      _show('Ticket guardado.');
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  double _toDouble(String value) {
    return double.tryParse(value.replaceAll(',', '.')) ?? 0;
  }

  void _show(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirmPrint(String folio) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmar impresion'),
          content: Text('Deseas imprimir el ticket folio $folio?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Imprimir'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Ticket _buildDraftTicket(BusinessSettings settings, _ResolvedTotals totals) {
    final now = DateTime.now();
    final items = _itemRows
        .map(
          (row) => TicketItem(
            description: row.description.text.trim().isEmpty
                ? settings.defaultProductDescription
                : row.description.text.trim(),
            quantity: _toDouble(row.quantity.text) <= 0
                ? 1
                : _toDouble(row.quantity.text),
            unit: row.unit.text.trim().isEmpty
                ? settings.defaultUnit
                : row.unit.text.trim(),
            unitPrice: _toDouble(row.unitPrice.text),
            lineTotal: _rowTotal(row),
          ),
        )
        .toList();

    return Ticket(
      id: 'preview',
      folio: _folioController.text.trim().isEmpty
          ? DateFormat('yyyyMMddHHmmss').format(now)
          : _folioController.text.trim(),
      createdAt: now,
      businessSnapshot: settings,
      customerName: _customerNameController.text.trim().isEmpty
          ? 'PUBLICO EN GENERAL'
          : _customerNameController.text.trim(),
      customerRfc: _customerRfcController.text.trim().isEmpty
          ? 'XAXX010101000'
          : _customerRfcController.text.trim(),
      customerAddress: _customerAddressController.text.trim().isEmpty
          ? 'Conocido.'
          : _customerAddressController.text.trim(),
      unitLabel: _unitLabelController.text.trim().isEmpty
          ? 'P-24'
          : _unitLabelController.text.trim(),
      account: _accountController.text.trim().isEmpty
          ? '999'
          : _accountController.text.trim(),
      placeOfIssueZip: _placeZipController.text.trim().isEmpty
          ? settings.placeOfIssueZip
          : _placeZipController.text.trim(),
      items: items,
      subtotal: totals.subtotal,
      taxRate: settings.defaultTaxRate,
      taxAmount: totals.taxAmount,
      total: totals.total,
      paymentMethod: _paymentMethod,
      notes: _notesController.text.trim(),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: AppPalette.card(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppPalette.title(context),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: theme.brightness == Brightness.dark
                                ? AppPalette.darkPrimary
                                : AppPalette.blueAccent,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, this.success = false});

  final String label;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = success
        ? (isDark ? AppPalette.darkPrimary : AppPalette.greenDeep)
        : (isDark ? AppPalette.darkBlue : AppPalette.blueAccent);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.onSave, required this.onSaveAndPrint});

  final VoidCallback onSave;
  final VoidCallback onSaveAndPrint;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 16,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppPalette.darkSurfaceStrong
          : AppPalette.creamBase,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final saveButton = OutlinedButton(
                onPressed: onSave,
                child: const Text('Guardar ticket'),
              );
              final saveAndPrintButton = FilledButton.icon(
                onPressed: onSaveAndPrint,
                icon: const Icon(Icons.print),
                label: const Text('Guardar e imprimir'),
              );

              if (constraints.maxWidth < 360) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    saveButton,
                    const SizedBox(height: 8),
                    saveAndPrintButton,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: saveButton),
                  const SizedBox(width: 12),
                  Expanded(child: saveAndPrintButton),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ResolvedTotals {
  const _ResolvedTotals({
    required this.importe,
    required this.subtotal,
    required this.taxAmount,
    required this.total,
  });

  final double importe;
  final double subtotal;
  final double taxAmount;
  final double total;
}

class _ItemFormData {
  _ItemFormData({
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
  });

  final TextEditingController description;
  final TextEditingController quantity;
  final TextEditingController unit;
  final TextEditingController unitPrice;

  void dispose() {
    description.dispose();
    quantity.dispose();
    unit.dispose();
    unitPrice.dispose();
  }
}

class _ZeroPrefixedPriceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (oldValue.text == '0' && newValue.text.length == 2) {
      final secondChar = newValue.text[1];
      if (_isDigit(secondChar)) {
        return TextEditingValue(
          text: secondChar,
          selection: const TextSelection.collapsed(offset: 1),
        );
      }
      if (secondChar == '.') {
        return TextEditingValue(
          text: '0.',
          selection: const TextSelection.collapsed(offset: 2),
        );
      }
    }

    return newValue;
  }

  bool _isDigit(String value) {
    return value.codeUnitAt(0) >= 48 && value.codeUnitAt(0) <= 57;
  }
}
