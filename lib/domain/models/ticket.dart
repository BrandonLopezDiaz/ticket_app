import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/domain/models/ticket_item.dart';

class Ticket {
  const Ticket({
    required this.id,
    required this.folio,
    required this.createdAt,
    required this.businessSnapshot,
    required this.customerName,
    required this.customerRfc,
    required this.customerAddress,
    required this.unitLabel,
    required this.account,
    required this.placeOfIssueZip,
    required this.items,
    required this.subtotal,
    required this.taxRate,
    required this.taxAmount,
    required this.total,
    required this.paymentMethod,
    required this.notes,
  });

  final String id;
  final String folio;
  final DateTime createdAt;
  final BusinessSettings businessSnapshot;
  final String customerName;
  final String customerRfc;
  final String customerAddress;
  final String unitLabel;
  final String account;
  final String placeOfIssueZip;
  final List<TicketItem> items;
  final double subtotal;
  final double taxRate;
  final double taxAmount;
  final double total;
  final String paymentMethod;
  final String notes;

  factory Ticket.fromMap(Map<dynamic, dynamic> map) {
    final rawItems = (map['items'] as List?) ?? const [];

    return Ticket(
      id: (map['id'] ?? '') as String,
      folio: (map['folio'] ?? '') as String,
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      businessSnapshot: BusinessSettings.fromMap(
        (map['businessSnapshot'] as Map?)?.cast<dynamic, dynamic>() ?? const {},
      ),
      customerName: (map['customerName'] ?? '') as String,
      customerRfc: (map['customerRfc'] ?? '') as String,
      customerAddress: (map['customerAddress'] ?? '') as String,
      unitLabel: (map['unitLabel'] ?? '') as String,
      account: (map['account'] ?? '') as String,
      placeOfIssueZip: (map['placeOfIssueZip'] ?? '') as String,
      items: rawItems
          .map(
            (item) =>
                TicketItem.fromMap((item as Map).cast<dynamic, dynamic>()),
          )
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      taxRate: (map['taxRate'] as num?)?.toDouble() ?? 0.16,
      taxAmount: (map['taxAmount'] as num?)?.toDouble() ?? 0,
      total: (map['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: (map['paymentMethod'] ?? 'Efectivo') as String,
      notes: (map['notes'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'folio': folio,
      'createdAt': createdAt.toIso8601String(),
      'businessSnapshot': businessSnapshot.toMap(),
      'customerName': customerName,
      'customerRfc': customerRfc,
      'customerAddress': customerAddress,
      'unitLabel': unitLabel,
      'account': account,
      'placeOfIssueZip': placeOfIssueZip,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'taxRate': taxRate,
      'taxAmount': taxAmount,
      'total': total,
      'paymentMethod': paymentMethod,
      'notes': notes,
    };
  }
}
