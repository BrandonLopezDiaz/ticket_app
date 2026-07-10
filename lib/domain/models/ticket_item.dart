class TicketItem {
  const TicketItem({
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.lineTotal,
  });

  final String description;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double lineTotal;

  factory TicketItem.fromMap(Map<dynamic, dynamic> map) {
    return TicketItem(
      description: (map['description'] ?? '') as String,
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
      unit: (map['unit'] ?? '') as String,
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
      lineTotal: (map['lineTotal'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
      'lineTotal': lineTotal,
    };
  }
}
