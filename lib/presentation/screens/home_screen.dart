import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ticket_app/application/providers.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/presentation/app_palette.dart';
import 'package:ticket_app/presentation/screens/settings_screen.dart';
import 'package:ticket_app/presentation/screens/ticket_form_screen.dart';
import 'package:ticket_app/presentation/widgets/receipt_preview_card.dart';
import 'package:ticket_app/services/printer_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  final DateFormat _dayFormat = DateFormat('dd/MM/yyyy');
  final NumberFormat _money = NumberFormat.currency(
    symbol: r'$',
    decimalDigits: 2,
  );
  late DateTimeRange _dateRange;
  bool _deleteMode = false;
  final Set<String> _selectedIds = {};
  String? _sharingTicketId;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateRange = DateTimeRange(
      start: DateTime(now.year, now.month, now.day),
      end: DateTime(now.year, now.month, now.day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticketsAsync = ref.watch(ticketListControllerProvider);
    final selectedPrinter = ref.watch(selectedPrinterProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tickets'),
        actions: [
          IconButton(
            onPressed: _deleteMode ? null : _showFilters,
            icon: const Icon(Icons.tune),
            tooltip: 'Filtros',
          ),
          IconButton(
            onPressed: _selectPrinter,
            icon: const Icon(Icons.print_outlined),
            color: selectedPrinter == null ? null : theme.colorScheme.primary,
            tooltip: selectedPrinter == null
                ? 'Seleccionar impresora'
                : 'Impresora: ${selectedPrinter.name}',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ajustes',
          ),
        ],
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
          child: ticketsAsync.when(
            data: (tickets) => _buildHomeContent(tickets, selectedPrinter),
            loading: _buildLoadingState,
            error: (error, stackTrace) => _buildErrorState(error),
          ),
        ),
      ),
      bottomNavigationBar: _deleteMode ? _buildDeleteActions() : null,
    );
  }

  Widget _buildHomeContent(
    List<Ticket> tickets,
    PrinterDevice? selectedPrinter,
  ) {
    final filtered = _applyFilters(tickets);
    final total = filtered.fold<double>(0, (sum, ticket) => sum + ticket.total);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _SummaryCard(
              ticketCount: filtered.length,
              total: _money.format(total),
              range: _rangeText,
              printerName: selectedPrinter?.name,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverToBoxAdapter(child: _buildPrimaryActions()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverToBoxAdapter(
            child: _buildInlineFilterCard(filtered.length),
          ),
        ),
        if (_deleteMode && filtered.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverToBoxAdapter(child: _buildSelectAllRow(filtered)),
          ),
        if (tickets.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No hay tickets guardados todavía.',
              message: 'Crea tu primer ticket para ver el resumen del día.',
            ),
          )
        else if (filtered.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyState(
              icon: Icons.filter_alt_off_outlined,
              title: 'No hay resultados para los filtros seleccionados.',
              message: 'Cambia el rango de fechas o vuelve a la vista de hoy.',
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, _deleteMode ? 96 : 24),
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final ticket = filtered[index];
                final selected = _selectedIds.contains(ticket.id);
                return _TicketCard(
                  ticket: ticket,
                  date: _dateFormat.format(ticket.createdAt),
                  total: _money.format(ticket.total),
                  selected: selected,
                  deleteMode: _deleteMode,
                  onSelected: (value) =>
                      _toggleTicketSelection(ticket.id, value),
                  onShare: () => _shareTicket(ticket),
                  sharing: _sharingTicketId == ticket.id,
                  onPrint: () => _printTicket(ticket),
                  onOpen: () => _showTicketDetail(ticket),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPrimaryActions() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [AppPalette.greenDeep, AppPalette.darkPrimary]
                    : const [AppPalette.greenDeep, Color(0xFF0F4B2C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.charcoal.withValues(alpha: 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const TicketFormScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Nuevo ticket'),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _toggleDeleteMode,
            icon: Icon(_deleteMode ? Icons.close : Icons.delete_outline),
            label: Text(
              _deleteMode ? 'Cancelar (${_selectedIds.length})' : 'Eliminar',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInlineFilterCard(int resultCount) {
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: isDark ? AppPalette.creamElevated : const Color(0xFFFFF8E6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark
                    ? AppPalette.greenSoft
                    : AppPalette.orangeAccent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.calendar_month_outlined,
                color: isDark ? AppPalette.greenDeep : AppPalette.orangeAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Periodo',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppPalette.greenDeep,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$_rangeText • $resultCount tickets',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppPalette.muted
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: _deleteMode ? null : _showFilters,
              style: TextButton.styleFrom(
                foregroundColor: isDark
                    ? AppPalette.greenDeep
                    : AppPalette.blueAccent,
              ),
              child: const Text('Cambiar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final theme = Theme.of(context);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filtros', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Ajusta el periodo de tickets que quieres revisar.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rango actual', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Text(_rangeText, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickRange,
                              icon: const Icon(Icons.date_range),
                              label: const Text('Elegir fechas'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed: _setTodayRange,
                            child: const Text('Hoy'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Aplicar filtros'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _buildFilters(),
    );
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 1),
      initialDateRange: _dateRange,
      helpText: 'Selecciona rango de fechas',
      locale: const Locale('es', 'MX'),
    );

    if (range == null) {
      return;
    }

    setState(() {
      _dateRange = range;
      _selectedIds.clear();
    });
  }

  void _setTodayRange() {
    final now = DateTime.now();
    setState(() {
      _dateRange = DateTimeRange(
        start: DateTime(now.year, now.month, now.day),
        end: DateTime(now.year, now.month, now.day),
      );
      _selectedIds.clear();
    });
  }

  List<Ticket> _applyFilters(List<Ticket> tickets) {
    final rangeStart = DateTime(
      _dateRange.start.year,
      _dateRange.start.month,
      _dateRange.start.day,
    );
    final rangeEnd = DateTime(
      _dateRange.end.year,
      _dateRange.end.month,
      _dateRange.end.day,
      23,
      59,
      59,
      999,
    );

    return tickets.where((ticket) {
      return !ticket.createdAt.isBefore(rangeStart) &&
          !ticket.createdAt.isAfter(rangeEnd);
    }).toList();
  }

  Future<void> _selectPrinter() async {
    final printerService = ref.read(printerServiceProvider);

    try {
      final devices = await printerService.getPairedDevices();
      if (!mounted) {
        return;
      }

      if (devices.isEmpty) {
        _showMessage('No hay impresoras Bluetooth emparejadas.');
        return;
      }

      final selected = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (context) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seleccionar impresora',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Elige una impresora Bluetooth emparejada para los tickets.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: devices.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final device = devices[index];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.print_outlined),
                            ),
                            title: Text(device.name),
                            subtitle: Text(device.address),
                            trailing: const _StatusPill(
                              label: 'Emparejada',
                              icon: Icons.bluetooth,
                            ),
                            onTap: () =>
                                Navigator.of(context).pop(device.address),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (selected == null) {
        return;
      }

      final device = devices.firstWhere(
        (element) => element.address == selected,
      );
      final connected = await printerService.connect(device.address);
      if (connected) {
        ref.read(selectedPrinterProvider.notifier).state = device;
        _showMessage('Conectado a ${device.name}.');
      } else {
        _showMessage('No se pudo conectar a la impresora.');
      }
    } catch (error) {
      _showMessage('Error al seleccionar impresora: $error');
    }
  }

  void _toggleDeleteMode() {
    setState(() {
      _deleteMode = !_deleteMode;
      _selectedIds.clear();
    });
  }

  Widget _buildSelectAllRow(List<Ticket> tickets) {
    final allSelected =
        _selectedIds.length == tickets.length && tickets.isNotEmpty;

    return Card(
      child: CheckboxListTile(
        value: allSelected,
        onChanged: (value) {
          final checked = value ?? false;
          setState(() {
            if (checked) {
              _selectedIds
                ..clear()
                ..addAll(tickets.map((ticket) => ticket.id));
            } else {
              _selectedIds.clear();
            }
          });
        },
        title: const Text('Seleccionar todos'),
        subtitle: Text('${tickets.length} tickets en el periodo'),
      ),
    );
  }

  void _toggleTicketSelection(String ticketId, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(ticketId);
      } else {
        _selectedIds.remove(ticketId);
      }
    });
  }

  Widget _buildDeleteActions() {
    final theme = Theme.of(context);

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        decoration: BoxDecoration(
          color: theme.brightness == Brightness.dark
              ? AppPalette.darkSurfaceStrong
              : AppPalette.creamBase,
          boxShadow: [
            BoxShadow(
              color: AppPalette.charcoal.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${_selectedIds.length} seleccionados',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.brightness == Brightness.dark
                    ? AppPalette.darkText
                    : AppPalette.charcoal,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _toggleDeleteMode,
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _selectedIds.isEmpty
                        ? null
                        : _confirmDeleteSelected,
                    child: const Text('Confirmar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteSelected() async {
    final count = _selectedIds.length;
    if (count == 0) {
      return;
    }

    for (final id in _selectedIds) {
      await ref.read(ticketListControllerProvider.notifier).deleteTicket(id);
    }

    if (!mounted) {
      return;
    }

    _showMessage('Se eliminaron $count tickets.');
    setState(() {
      _selectedIds.clear();
      _deleteMode = false;
    });
  }

  Future<void> _printTicket(Ticket ticket) async {
    final selectedPrinter = ref.read(selectedPrinterProvider);
    if (selectedPrinter == null) {
      _showMessage('Selecciona una impresora primero.');
      return;
    }

    final confirm = await _confirmPrint(ticket.folio);
    if (!confirm) {
      return;
    }

    try {
      await ref
          .read(printerServiceProvider)
          .printTicket(ticket: ticket, printerAddress: selectedPrinter.address);
      _showMessage('Ticket enviado a impresión.');
    } catch (error) {
      _showMessage('Error al imprimir: $error');
    }
  }

  Future<void> _shareTicket(Ticket ticket) async {
    if (_sharingTicketId != null) {
      return;
    }

    setState(() {
      _sharingTicketId = ticket.id;
    });

    try {
      await ref.read(pngReceiptExportServiceProvider).exportAndShare(ticket);
      if (!mounted) {
        return;
      }
      _showMessage('Imagen del ticket compartida.');
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage('Error al compartir: $error');
    } finally {
      if (mounted) {
        setState(() {
          _sharingTicketId = null;
        });
      }
    }
  }

  Future<bool> _confirmPrint(String folio) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(Icons.print_outlined),
          title: const Text('Confirmar impresión'),
          content: Text('¿Deseas imprimir el ticket folio $folio?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              icon: const Icon(Icons.print),
              label: const Text('Imprimir'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  void _showTicketDetail(Ticket ticket) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Folio ${ticket.folio}'),
          contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DetailMetricRow(
                    customerName: ticket.customerName,
                    date: _dateFormat.format(ticket.createdAt),
                    total: _money.format(ticket.total),
                  ),
                  const SizedBox(height: 12),
                  ReceiptPreviewCard(ticket: ticket, compact: true),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
            FilledButton.icon(
              onPressed: () async {
                Navigator.of(context).pop();
                await _printTicket(ticket);
              },
              icon: const Icon(Icons.print),
              label: const Text('Reimprimir'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Cargando tickets...'),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return _buildEmptyState(
      icon: Icons.error_outline,
      title: 'No se pudieron cargar los tickets.',
      message: '$error',
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String get _rangeText {
    final start = _dayFormat.format(_dateRange.start);
    final end = _dayFormat.format(_dateRange.end);
    return start == end ? start : '$start - $end';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.ticketCount,
    required this.total,
    required this.range,
    required this.printerName,
  });

  final int ticketCount;
  final String total;
  final String range;
  final String? printerName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theme.brightness == Brightness.dark
              ? const [AppPalette.greenDeep, AppPalette.darkPrimary]
              : const [AppPalette.greenDeep, AppPalette.greenPrimary],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: AppPalette.charcoal.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Resumen del día',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _StatusPill(
                  label: printerName == null ? 'Sin impresora' : 'Lista',
                  icon: printerName == null
                      ? Icons.print_disabled_outlined
                      : Icons.print_outlined,
                  inverse: true,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              range,
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            Text(
              total,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$ticketCount tickets en el periodo',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
            ),
            if (printerName != null) ...[
              const SizedBox(height: 12),
              Text(
                'Impresora: $printerName',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.date,
    required this.total,
    required this.selected,
    required this.deleteMode,
    required this.onSelected,
    required this.onShare,
    required this.sharing,
    required this.onPrint,
    required this.onOpen,
  });

  final Ticket ticket;
  final String date;
  final String total;
  final bool selected;
  final bool deleteMode;
  final ValueChanged<bool> onSelected;
  final VoidCallback onShare;
  final bool sharing;
  final VoidCallback onPrint;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: AppPalette.card(context),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: deleteMode ? null : onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (deleteMode) ...[
                Checkbox(
                  value: selected,
                  onChanged: (value) => onSelected(value ?? false),
                ),
                const SizedBox(width: 4),
              ] else ...[
                IconButton.filledTonal(
                  onPressed: sharing ? null : onShare,
                  icon: sharing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_outlined),
                  tooltip: 'Compartir ticket como imagen',
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: _StatusPill(
                            label: 'Folio ${ticket.folio}',
                            icon: Icons.confirmation_number_outlined,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              total,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.brightness == Brightness.dark
                                    ? AppPalette.darkPrimary
                                    : AppPalette.greenDeep,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ticket.customerName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppPalette.mutedText(context),
                      ),
                    ),
                    if (ticket.items.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        ticket.items.first.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (!deleteMode) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: onPrint,
                  icon: const Icon(Icons.print_outlined),
                  tooltip: 'Reimprimir',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailMetricRow extends StatelessWidget {
  const _DetailMetricRow({
    required this.customerName,
    required this.date,
    required this.total,
  });

  final String customerName;
  final String date;
  final String total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: AppPalette.card(context),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(customerName, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              date,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              total,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.icon,
    this.inverse = false,
  });

  final String label;
  final IconData icon;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final foreground = inverse
        ? Colors.white
        : isDark
        ? AppPalette.darkPrimary
        : AppPalette.greenDeep;
    final background = inverse
        ? Colors.white.withValues(alpha: 0.16)
        : foreground.withValues(alpha: isDark ? 0.16 : 0.10);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: foreground.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
