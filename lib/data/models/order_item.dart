class OrderItem {
  final int? id;
  final int orderId;
  final int productId;
  final int quantity;
  final String? note;
  final double unitPrice;

  OrderItem({
    this.id,
    required this.orderId,
    required this.productId,
    this.quantity = 1,
    this.note,
    required this.unitPrice,
  });

  double get subtotal => quantity * unitPrice;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'note': note,
      'unit_price': unitPrice,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      productId: map['product_id'] as int,
      quantity: map['quantity'] as int,
      note: map['note'] as String?,
      unitPrice: (map['unit_price'] as num).toDouble(),
    );
  }

  OrderItem copyWith({int? quantity, String? note}) {
    return OrderItem(
      id: id,
      orderId: orderId,
      productId: productId,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      unitPrice: unitPrice,
    );
  }
}
