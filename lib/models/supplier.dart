class Supplier {
  int? id;
  String name;
  String address;
  String city;
  String region;
  String phone;
  String email;
  String contactPerson;
  String licenseNumber;
  DateTime licenseExpiry;
  bool isActive;
  DateTime createdAt;

  Supplier({
    this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.region,
    required this.phone,
    required this.email,
    required this.contactPerson,
    required this.licenseNumber,
    required this.licenseExpiry,
    required this.isActive,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'region': region,
      'phone': phone,
      'email': email,
      'contact_person': contactPerson,
      'license_number': licenseNumber,
      'license_expiry': licenseExpiry.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Supplier.fromMap(Map<String, dynamic> map) {
    return Supplier(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      city: map['city'],
      region: map['region'],
      phone: map['phone'],
      email: map['email'],
      contactPerson: map['contact_person'],
      licenseNumber: map['license_number'],
      licenseExpiry: DateTime.parse(map['license_expiry']),
      isActive: map['is_active'] == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class SupplierOrder {
  int? id;
  int fromSupplierId;
  int toSupplierId;
  String orderNumber;
  double totalAmount;
  String status;
  DateTime orderDate;
  DateTime? expectedDelivery;
  DateTime createdAt;

  SupplierOrder({
    this.id,
    required this.fromSupplierId,
    required this.toSupplierId,
    required this.orderNumber,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    this.expectedDelivery,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'from_supplier_id': fromSupplierId,
      'to_supplier_id': toSupplierId,
      'order_number': orderNumber,
      'total_amount': totalAmount,
      'status': status,
      'order_date': orderDate.toIso8601String(),
      'expected_delivery': expectedDelivery?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SupplierOrder.fromMap(Map<String, dynamic> map) {
    return SupplierOrder(
      id: map['id'],
      fromSupplierId: map['from_supplier_id'],
      toSupplierId: map['to_supplier_id'],
      orderNumber: map['order_number'],
      totalAmount: map['total_amount'].toDouble(),
      status: map['status'],
      orderDate: DateTime.parse(map['order_date']),
      expectedDelivery: map['expected_delivery'] != null
          ? DateTime.parse(map['expected_delivery'])
          : null,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}