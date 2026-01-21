class Franchise {
  int? id;
  String name;
  String region;
  String address;
  String city;
  String phone;
  String email;
  String managerName;
  DateTime contractStart;
  DateTime contractEnd;
  bool isActive;
  DateTime createdAt;

  Franchise({
    this.id,
    required this.name,
    required this.region,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    required this.managerName,
    required this.contractStart,
    required this.contractEnd,
    required this.isActive,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'address': address,
      'city': city,
      'phone': phone,
      'email': email,
      'manager_name': managerName,
      'contract_start': contractStart.toIso8601String(),
      'contract_end': contractEnd.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Franchise.fromMap(Map<String, dynamic> map) {
    return Franchise(
      id: map['id'],
      name: map['name'],
      region: map['region'],
      address: map['address'],
      city: map['city'],
      phone: map['phone'],
      email: map['email'],
      managerName: map['manager_name'],
      contractStart: DateTime.parse(map['contract_start']),
      contractEnd: DateTime.parse(map['contract_end']),
      isActive: map['is_active'] == 1,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}