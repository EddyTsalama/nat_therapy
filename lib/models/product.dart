class Product {
  int? id;
  String name;
  String description;
  String category; // 'Médicament', 'Matériel médical', 'Consommable'
  String code;
  String dosage;
  String form; // Comprimé, sirop, injection, etc.
  double price;
  int quantity;
  int minStock;
  int supplierId;
  bool requiresPrescription;
  DateTime expiryDate;
  DateTime createdAt;

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.code,
    required this.dosage,
    required this.form,
    required this.price,
    required this.quantity,
    required this.minStock,
    required this.supplierId,
    required this.requiresPrescription,
    required this.expiryDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'code': code,
      'dosage': dosage,
      'form': form,
      'price': price,
      'quantity': quantity,
      'min_stock': minStock,
      'supplier_id': supplierId,
      'requires_prescription': requiresPrescription ? 1 : 0,
      'expiry_date': expiryDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      category: map['category'],
      code: map['code'],
      dosage: map['dosage'],
      form: map['form'],
      price: map['price'].toDouble(),
      quantity: map['quantity'],
      minStock: map['min_stock'],
      supplierId: map['supplier_id'],
      requiresPrescription: map['requires_prescription'] == 1,
      expiryDate: DateTime.parse(map['expiry_date']),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}