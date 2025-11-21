class Payment {
  final String id;
  final int serviceId;
  final double amount;
  final String status;
  final String paymentMethod;
  final String? qrCode;
  final String? pixCode;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.serviceId,
    required this.amount,
    required this.status,
    required this.paymentMethod,
    this.qrCode,
    this.pixCode,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['payment_id'] ?? json['id'],
      serviceId: json['service_id'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
      paymentMethod: json['payment_method'] ?? '',
      qrCode: json['qr_code'],
      pixCode: json['pix_code'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class PaymentMethod {
  final int id;
  final String type;
  final String? lastDigits;
  final String? brand;
  final String? pixKey;
  final String? pixType;

  PaymentMethod({
    required this.id,
    required this.type,
    this.lastDigits,
    this.brand,
    this.pixKey,
    this.pixType,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      type: json['type'],
      lastDigits: json['last_digits'],
      brand: json['brand'],
      pixKey: json['pix_key'],
      pixType: json['pix_type'],
    );
  }

  String get displayName {
    if (type == 'credit_card') {
      return '$brand •••• $lastDigits';
    } else if (type == 'pix') {
      return 'PIX: $pixKey';
    }
    return type;
  }
}
