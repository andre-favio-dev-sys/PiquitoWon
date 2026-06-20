/// Estados posibles de un pedido.
class OrderStatus {
  static const open = 'abierto';
  static const closed = 'finalizado';
}

class Order {
  final int? id;
  final int tableId;
  final DateTime dateTime;
  final String status;
  final double total;
  final bool synced;

  Order({
    this.id,
    required this.tableId,
    required this.dateTime,
    this.status = OrderStatus.open,
    this.total = 0,
    this.synced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'table_id': tableId,
      'date_time': dateTime.toIso8601String(),
      'status': status,
      'total': total,
      'synced': synced ? 1 : 0,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as int?,
      tableId: map['table_id'] as int,
      dateTime: DateTime.parse(map['date_time'] as String),
      status: map['status'] as String,
      total: (map['total'] as num).toDouble(),
      synced: (map['synced'] as int) == 1,
    );
  }

  Order copyWith({String? status, double? total, bool? synced}) {
    return Order(
      id: id,
      tableId: tableId,
      dateTime: dateTime,
      status: status ?? this.status,
      total: total ?? this.total,
      synced: synced ?? this.synced,
    );
  }
}
