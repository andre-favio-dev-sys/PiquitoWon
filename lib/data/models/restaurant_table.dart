/// Estados posibles de una mesa.
class TableStatus {
  static const free = 'libre';
  static const occupied = 'ocupada';
  static const activeOrder = 'con_pedido';
}

class RestaurantTable {
  final int? id;
  final int number;
  final int floor; // 1 o 2
  final String status;

  RestaurantTable({
    this.id,
    required this.number,
    required this.floor,
    this.status = TableStatus.free,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'number': number, 'floor': floor, 'status': status};
  }

  factory RestaurantTable.fromMap(Map<String, dynamic> map) {
    return RestaurantTable(
      id: map['id'] as int?,
      number: map['number'] as int,
      floor: map['floor'] as int,
      status: map['status'] as String,
    );
  }

  RestaurantTable copyWith({String? status}) {
    return RestaurantTable(
      id: id,
      number: number,
      floor: floor,
      status: status ?? this.status,
    );
  }
}
