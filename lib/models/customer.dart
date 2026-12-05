class Customer {
  final int? id;
  final String fullName;
  final String phone;
  final String notes;
  final String createdAt;

  const Customer({
    this.id,
    required this.fullName,
    required this.phone,
    this.notes = '',
    required this.createdAt,
  });

  Customer copyWith({
    int? id,
    String? fullName,
    String? phone,
    String? notes,
    String? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as int?,
      fullName: map['full_name']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      createdAt: map['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'full_name': fullName,
      'phone': phone,
      'notes': notes,
      'created_at': createdAt,
    };
  }
}