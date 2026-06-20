class Product {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final String category;
  final bool active;

  Product({
    this.id,
    required this.name,
    this.description,
    required this.price,
    required this.category,
    this.active = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'active': active ? 1 : 0,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      price: (map['price'] as num).toDouble(),
      category: map['category'] as String,
      active: (map['active'] as int) == 1,
    );
  }

  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? category,
    bool? active,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      active: active ?? this.active,
    );
  }
}
