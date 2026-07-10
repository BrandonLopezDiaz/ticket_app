class BusinessSettings {
  const BusinessSettings({
    required this.businessName,
    required this.rfc,
    required this.address,
    required this.phones,
    required this.receiptPhone,
    required this.receiptLeaksPhone,
    required this.placeOfIssueZip,
    required this.finalMessage,
    required this.defaultTaxRate,
    required this.defaultUnit,
    required this.defaultProductDescription,
    required this.themeMode,
  });

  final String businessName;
  final String rfc;
  final String address;
  final String phones;
  final String receiptPhone;
  final String receiptLeaksPhone;
  final String placeOfIssueZip;
  final String finalMessage;
  final double defaultTaxRate;
  final String defaultUnit;
  final String defaultProductDescription;
  final String themeMode;

  factory BusinessSettings.defaults() {
    return const BusinessSettings(
      businessName: 'TIRI GAS',
      rfc: '',
      address: '',
      phones: '',
      receiptPhone: '+52 9981808227',
      receiptLeaksPhone: '+52 9981808227',
      placeOfIssueZip: '77535',
      finalMessage: 'Gracias por su preferencia',
      defaultTaxRate: 0.16,
      defaultUnit: 'Lts',
      defaultProductDescription: 'GAS LP',
      themeMode: 'system',
    );
  }

  BusinessSettings copyWith({
    String? businessName,
    String? rfc,
    String? address,
    String? phones,
    String? receiptPhone,
    String? receiptLeaksPhone,
    String? placeOfIssueZip,
    String? finalMessage,
    double? defaultTaxRate,
    String? defaultUnit,
    String? defaultProductDescription,
    String? themeMode,
  }) {
    return BusinessSettings(
      businessName: businessName ?? this.businessName,
      rfc: rfc ?? this.rfc,
      address: address ?? this.address,
      phones: phones ?? this.phones,
      receiptPhone: receiptPhone ?? this.receiptPhone,
      receiptLeaksPhone: receiptLeaksPhone ?? this.receiptLeaksPhone,
      placeOfIssueZip: placeOfIssueZip ?? this.placeOfIssueZip,
      finalMessage: finalMessage ?? this.finalMessage,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      defaultProductDescription:
          defaultProductDescription ?? this.defaultProductDescription,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'businessName': businessName,
      'rfc': rfc,
      'address': address,
      'phones': phones,
      'receiptPhone': receiptPhone,
      'receiptLeaksPhone': receiptLeaksPhone,
      'placeOfIssueZip': placeOfIssueZip,
      'finalMessage': finalMessage,
      'defaultTaxRate': defaultTaxRate,
      'defaultUnit': defaultUnit,
      'defaultProductDescription': defaultProductDescription,
      'themeMode': themeMode,
    };
  }

  factory BusinessSettings.fromMap(Map<dynamic, dynamic> map) {
    return BusinessSettings(
      businessName: (map['businessName'] ?? '') as String,
      rfc: (map['rfc'] ?? '') as String,
      address: (map['address'] ?? '') as String,
      phones: (map['phones'] ?? '') as String,
      receiptPhone: (map['receiptPhone'] ?? '+52 9981808227') as String,
      receiptLeaksPhone:
          (map['receiptLeaksPhone'] ?? '+52 9981808227') as String,
      placeOfIssueZip: (map['placeOfIssueZip'] ?? '') as String,
      finalMessage:
          (map['finalMessage'] ?? 'Gracias por su preferencia') as String,
      defaultTaxRate: (map['defaultTaxRate'] as num?)?.toDouble() ?? 0.16,
      defaultUnit: (map['defaultUnit'] ?? 'Lts') as String,
      defaultProductDescription:
          (map['defaultProductDescription'] ?? 'GAS LP') as String,
      themeMode: (map['themeMode'] ?? 'system') as String,
    );
  }
}
