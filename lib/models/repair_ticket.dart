class RepairTicket {
  static const List<String> deviceTypes = [
    'Laptop',
    'Desktop PC',
    'Android',
    'iPhone',
  ];

  static const List<String> serviceTypes = [
    'Hardware Repair',
    'OS / Flashing',
    'Unlock / Bypass',
    'Screen / Battery',
    'Diagnostics',
  ];

  static const List<String> statuses = [
    'Diagnosing',
    'Awaiting Parts',
    'In Repair',
    'Ready',
    'Delivered',
  ];

  final int? id;
  final int customerId;
  final String ticketCode;
  final String deviceType;
  final String deviceModel;
  final String serialOrImei;
  final String issueDescription;
  final String serviceType;
  final String status;
  final double estimatedCost;
  final double amountPaid;
  final String createdAt;
  final String updatedAt;

  // Optional joined fields when queried with customer info
  final String customerName;
  final String customerPhone;

  const RepairTicket({
    this.id,
    required this.customerId,
    required this.ticketCode,
    required this.deviceType,
    required this.deviceModel,
    this.serialOrImei = '',
    required this.issueDescription,
    required this.serviceType,
    required this.status,
    required this.estimatedCost,
    required this.amountPaid,
    required this.createdAt,
    required this.updatedAt,
    this.customerName = '',
    this.customerPhone = '',
  });

  double get balanceDue {
    final diff = estimatedCost - amountPaid;
    return diff > 0 ? diff : 0.0;
  }

  String get paymentStatus {
    if (estimatedCost <= 0 || amountPaid >= estimatedCost) return 'Paid';
    if (amountPaid > 0) return 'Deposit';
    return 'Unpaid';
  }

  bool get isActive => status != 'Delivered';

  RepairTicket copyWith({
    int? id,
    int? customerId,
    String? ticketCode,
    String? deviceType,
    String? deviceModel,
    String? serialOrImei,
    String? issueDescription,
    String? serviceType,
    String? status,
    double? estimatedCost,
    double? amountPaid,
    String? createdAt,
    String? updatedAt,
    String? customerName,
    String? customerPhone,
  }) {
    return RepairTicket(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      ticketCode: ticketCode ?? this.ticketCode,
      deviceType: deviceType ?? this.deviceType,
      deviceModel: deviceModel ?? this.deviceModel,
      serialOrImei: serialOrImei ?? this.serialOrImei,
      issueDescription: issueDescription ?? this.issueDescription,
      serviceType: serviceType ?? this.serviceType,
      status: status ?? this.status,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      amountPaid: amountPaid ?? this.amountPaid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
    );
  }

  factory RepairTicket.fromMap(Map<String, dynamic> map) {
    return RepairTicket(
      id: map['id'] as int?,
      customerId: (map['customer_id'] as num?)?.toInt() ?? 0,
      ticketCode: map['ticket_code']?.toString() ?? '',
      deviceType: map['device_type']?.toString() ?? 'Laptop',
      deviceModel: map['device_model']?.toString() ?? '',
      serialOrImei: map['serial_or_imei']?.toString() ?? '',
      issueDescription: map['issue_description']?.toString() ?? '',
      serviceType: map['service_type']?.toString() ?? 'Hardware Repair',
      status: map['status']?.toString() ?? 'Diagnosing',
      estimatedCost: (map['estimated_cost'] as num?)?.toDouble() ?? 0.0,
      amountPaid: (map['amount_paid'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at']?.toString() ?? '',
      updatedAt: map['updated_at']?.toString() ?? '',
      customerName: map['customer_name']?.toString() ?? '',
      customerPhone: map['customer_phone']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'customer_id': customerId,
      'ticket_code': ticketCode,
      'device_type': deviceType,
      'device_model': deviceModel,
      'serial_or_imei': serialOrImei,
      'issue_description': issueDescription,
      'service_type': serviceType,
      'status': status,
      'estimated_cost': estimatedCost,
      'amount_paid': amountPaid,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}