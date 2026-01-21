class Order {
  int? id;
  String orderNumber;
  int pointOfSaleId;
  int supplierId;
  double totalAmount;
  String status; // 'pending', 'processing', 'shipped', 'delivered', 'cancelled'
  DateTime orderDate;
  DateTime? deliveryDate;
  String deliveryAddress;
  String? notes;
  DateTime createdAt;

  Order({
    this.id,
    required this.orderNumber,
    required this.pointOfSaleId,
    required this.supplierId,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    this.deliveryDate,
    required this.deliveryAddress,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_number': orderNumber,
      'point_of_sale_id': pointOfSaleId,
      'supplier_id': supplierId,
      'total_amount': totalAmount,
      'status': status,
      'order_date': orderDate.toIso8601String(),
      'delivery_date': deliveryDate?.toIso8601String(),
      'delivery_address': deliveryAddress,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      orderNumber: map['order_number'],
      pointOfSaleId: map['point_of_sale_id'],
      supplierId: map['supplier_id'],
      totalAmount: map['total_amount'].toDouble(),
      status: map['status'],
      orderDate: DateTime.parse(map['order_date']),
      deliveryDate: map['delivery_date'] != null 
          ? DateTime.parse(map['delivery_date']) 
          : null,
      deliveryAddress: map['delivery_address'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class OrderItem {
  int? id;
  int orderId;
  int productId;
  int quantity;
  double unitPrice;
  double subtotal;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'subtotal': subtotal,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'],
      orderId: map['order_id'],
      productId: map['product_id'],
      quantity: map['quantity'],
      unitPrice: map['unit_price'].toDouble(),
      subtotal: map['subtotal'].toDouble(),
    );
  }
}