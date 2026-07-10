import 'package:flutter/material.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/presentation/app_palette.dart';
import 'package:ticket_app/services/ticket_formatter.dart';

class ReceiptPreviewCard extends StatelessWidget {
  const ReceiptPreviewCard({
    super.key,
    required this.ticket,
    this.compact = false,
    this.logoAssetPath = 'assets/images/turbogas_logo.png',
  });

  final Ticket ticket;
  final bool compact;
  final String logoAssetPath;

  @override
  Widget build(BuildContext context) {
    final lines = TicketFormatter.asReceiptLines(ticket);
    final headerLines = lines.take(2).toList();
    final bodyLines = lines.skip(2).toList();
    final theme = Theme.of(context);
    final width = compact ? 320.0 : 360.0;
    final padding = compact ? 12.0 : 16.0;
    final fontSize = compact ? 11.0 : 12.0;

    return Center(
      child: Card(
        child: Container(
          constraints: BoxConstraints(maxWidth: width),
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppPalette.creamBorder),
            boxShadow: [
              BoxShadow(
                color: AppPalette.charcoal.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Vista previa del recibo',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppPalette.blueAccent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: compact ? 8 : 12),
                SelectableText(
                  headerLines.join('\n'),
                  textAlign: TextAlign.center,
                  style: _receiptTextStyle(
                    fontSize,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: compact ? 8 : 12),
                Image.asset(
                  logoAssetPath,
                  height: compact ? 44 : 54,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Text(
                    ticket.businessSnapshot.businessName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppPalette.charcoal,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 8 : 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppPalette.creamBase,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.creamBorder),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(compact ? 10 : 12),
                    child: SelectableText(
                      bodyLines.join('\n'),
                      style: _receiptTextStyle(fontSize),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TextStyle _receiptTextStyle(double fontSize) {
    return TextStyle(
      fontFamily: 'monospace',
      fontSize: fontSize,
      height: 1.3,
      color: AppPalette.charcoal,
    );
  }
}
