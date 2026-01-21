class User {
  int? id;
  String username;
  String password;
  String role; // 'supplier', 'pos_manager', 'seller'
  String fullName;
  String email;
  String phone;
  int? franchiseId; // Pour vendeurs et points de vente
  int? supplierId; // Pour fournisseurs
  DateTime createdAt;

  User({
    this.id,
    required this.username,
    required this.password,
    required this.role,
    required this.fullName,
    required this.email,
    required this.phone,
    this.franchiseId,
    this.supplierId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'role': role,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'franchise_id': franchiseId,
      'supplier_id': supplierId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      role: map['role'],
      fullName: map['full_name'],
      email: map['email'],
      phone: map['phone'],
      franchiseId: map['franchise_id'],
      supplierId: map['supplier_id'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}