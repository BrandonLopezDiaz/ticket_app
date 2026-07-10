import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticket_app/application/providers.dart';
import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/presentation/app_palette.dart';

const _receiptPhonesAdminGateTaxPercent = 89.01;
const _receiptPhonesAdminGateTolerance = 0.001;
const _receiptPhonesAdminGateLongPressDuration = Duration(seconds: 20);

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _finalMessage = TextEditingController();
  final _taxRate = TextEditingController();
  final _unit = TextEditingController();
  final _defaultProduct = TextEditingController();
  final _phoneController = TextEditingController();
  final _leaksPhoneController = TextEditingController();
  String _themeMode = 'system';

  bool _loaded = false;
  bool _secretPhonesVisible = false;
  Timer? _secretTimer;

  @override
  void dispose() {
    _finalMessage.dispose();
    _taxRate.dispose();
    _unit.dispose();
    _defaultProduct.dispose();
    _phoneController.dispose();
    _leaksPhoneController.dispose();
    _secretTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(businessSettingsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes del negocio'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                _secretPhonesVisible ? 'Modo administrativo' : 'Configuración',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: _secretPhonesVisible
                      ? Theme.of(context).colorScheme.tertiary
                      : Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
      body: settingsAsync.when(
        data: (settings) {
          if (!_loaded) {
            _finalMessage.text = settings.finalMessage;
            _taxRate.text = (settings.defaultTaxRate * 100).toStringAsFixed(2);
            _unit.text = settings.defaultUnit;
            _defaultProduct.text = settings.defaultProductDescription;
            _phoneController.text = settings.receiptPhone;
            _leaksPhoneController.text = settings.receiptLeaksPhone;
            _themeMode = settings.themeMode;
            _loaded = true;
          }

          final theme = Theme.of(context);

          return DecoratedBox(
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
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
                      children: [
                        _SettingsCard(
                          title: 'Valores por defecto',
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _finalMessage,
                                decoration: const InputDecoration(
                                  labelText: 'Mensaje final',
                                ),
                                minLines: 2,
                                maxLines: 3,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _taxRate,
                                      decoration: const InputDecoration(
                                        labelText: 'IVA (%)',
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _themeMode,
                                      decoration: const InputDecoration(
                                        labelText: 'Modo de color',
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'system',
                                          child: Text('Según sistema'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'light',
                                          child: Text('Claro'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'dark',
                                          child: Text('Oscuro'),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value == null) {
                                          return;
                                        }
                                        _cancelSecretTimer();
                                        setState(() => _themeMode = value);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _unit,
                                      decoration: const InputDecoration(
                                        labelText: 'Unidad',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _defaultProduct,
                                      decoration: const InputDecoration(
                                        labelText: 'Producto',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_secretPhonesVisible)
                          _SettingsCard(
                            title: 'Teléfonos del recibo',
                            eyebrow: 'Modo administrativo',
                            secret: true,
                            trailing: const _SettingsPill(
                              label: 'Desbloqueado',
                              warning: true,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Campos visibles después de mantener presionado Guardar ajustes con la compuerta correcta.',
                                  style: TextStyle(color: AppPalette.muted),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _phoneController,
                                  decoration: const InputDecoration(
                                    labelText: 'Tel recibo',
                                    fillColor: AppPalette.creamCard,
                                    labelStyle: TextStyle(
                                      color: AppPalette.muted,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    color: AppPalette.charcoal,
                                  ),
                                  keyboardType: TextInputType.phone,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _leaksPhoneController,
                                  decoration: const InputDecoration(
                                    labelText: 'Fugas recibo',
                                    fillColor: AppPalette.creamCard,
                                    labelStyle: TextStyle(
                                      color: AppPalette.muted,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    color: AppPalette.charcoal,
                                  ),
                                  keyboardType: TextInputType.phone,
                                ),
                              ],
                            ),
                          )
                        else
                          _SettingsCard(
                            title: 'Teléfonos del recibo ocultos',
                            eyebrow: 'Campos protegidos',
                            child: Text(
                              'El estado normal mantiene la pantalla simple para operadores. Los teléfonos sólo aparecen con la compuerta administrativa.',
                              style: TextStyle(
                                color: AppPalette.mutedText(context),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: _SaveSettingsBar(
                        onSave: _save,
                        onLongPressStart: _startSecretTimer,
                        onLongPressEnd: _cancelSecretTimer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    var taxPercent = double.tryParse(_taxRate.text.replaceAll(',', '.')) ?? 16;
    if (taxPercent < 0) {
      taxPercent = 0;
    }
    final taxRateValue = taxPercent / 100;

    final current =
        ref.read(businessSettingsControllerProvider).valueOrNull ??
        BusinessSettings.defaults();

    final settings = BusinessSettings(
      businessName: current.businessName,
      rfc: current.rfc,
      address: current.address,
      phones: current.phones,
      receiptPhone: _secretPhonesVisible
          ? _phoneController.text.trim()
          : current.receiptPhone,
      receiptLeaksPhone: _secretPhonesVisible
          ? _leaksPhoneController.text.trim()
          : current.receiptLeaksPhone,
      placeOfIssueZip: current.placeOfIssueZip,
      finalMessage: _finalMessage.text.trim().isEmpty
          ? 'Gracias por su preferencia'
          : _finalMessage.text.trim(),
      defaultTaxRate: taxRateValue,
      defaultUnit: _unit.text.trim().isEmpty ? 'Lts' : _unit.text.trim(),
      defaultProductDescription: _defaultProduct.text.trim().isEmpty
          ? 'GAS LP'
          : _defaultProduct.text.trim(),
      themeMode: _themeMode,
    );

    await ref
        .read(businessSettingsControllerProvider.notifier)
        .saveSettings(settings);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Ajustes guardados.')));
    Navigator.of(context).pop();
  }

  void _startSecretTimer() {
    _cancelSecretTimer();

    if (!_secretGateIsValid()) {
      return;
    }

    _secretTimer = Timer(_receiptPhonesAdminGateLongPressDuration, () {
      if (!mounted || !_secretGateIsValid()) {
        return;
      }

      setState(() => _secretPhonesVisible = true);
    });
  }

  void _cancelSecretTimer() {
    _secretTimer?.cancel();
    _secretTimer = null;
  }

  bool _secretGateIsValid() {
    final taxPercent = double.tryParse(_taxRate.text.replaceAll(',', '.'));
    return _themeMode == 'dark' &&
        taxPercent != null &&
        (taxPercent - _receiptPhonesAdminGateTaxPercent).abs() <
            _receiptPhonesAdminGateTolerance;
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.child,
    this.eyebrow,
    this.trailing,
    this.secret = false,
  });

  final String title;
  final String? eyebrow;
  final Widget? trailing;
  final Widget child;
  final bool secret;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: secret
          ? (isDark ? const Color(0xFFFFD9BD) : const Color(0xFFFFF4E8))
          : AppPalette.card(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: secret
              ? (isDark ? AppPalette.darkOrange : const Color(0xFFFFC9A8))
              : AppPalette.border(context),
        ),
      ),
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
                      if (eyebrow != null) ...[
                        Text(
                          eyebrow!,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: secret
                                ? const Color(0xFF7C2D12)
                                : theme.colorScheme.secondary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: secret
                              ? AppPalette.charcoal
                              : AppPalette.title(context),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

class _SettingsPill extends StatelessWidget {
  const _SettingsPill({required this.label, this.warning = false});

  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = warning
        ? (isDark ? AppPalette.darkOrange : AppPalette.orangeAccent)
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

class _SaveSettingsBar extends StatelessWidget {
  const _SaveSettingsBar({
    required this.onSave,
    required this.onLongPressStart,
    required this.onLongPressEnd,
  });

  final VoidCallback onSave;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 16,
      color: Theme.of(context).brightness == Brightness.dark
          ? AppPalette.creamElevated
          : AppPalette.creamBase,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: GestureDetector(
            onLongPressStart: (_) => onLongPressStart(),
            onLongPressEnd: (_) => onLongPressEnd(),
            onLongPressCancel: onLongPressEnd,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onSave,
                child: const Text('Guardar ajustes'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
