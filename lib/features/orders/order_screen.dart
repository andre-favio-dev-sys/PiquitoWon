import 'package:flutter/material.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/restaurant_table.dart';
import '../../data/models/order.dart' as model;
import '../../data/models/order_item.dart';
import '../../data/models/product.dart';
import 'product_picker_screen.dart';

class OrderScreen extends StatefulWidget {
  final RestaurantTable table;

  const OrderScreen({super.key, required this.table});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _db = DatabaseHelper.instance;

  model.Order? _order;
  List<OrderItem> _items = [];
  Map<int, Product> _productsById = {};
  List<Product> _allProducts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEverything();
  }

  Future<void> _loadEverything() async {
    setState(() => _loading = true);

    final products = await _db.getProducts();
    final order = await _db.getOpenOrderForTable(widget.table.id!);

    List<OrderItem> items = [];
    if (order != null) {
      items = await _db.getOrderItems(order.id!);
    }

    setState(() {
      _allProducts = products;
      _productsById = {for (final p in products) p.id!: p};
      _order = order;
      _items = items;
      _loading = false;
    });
  }

  double get _total => _items.fold(0, (sum, item) => sum + item.subtotal);

  Future<void> _startOrder() async {
    final newOrder = model.Order(
      tableId: widget.table.id!,
      dateTime: DateTime.now(),
    );
    final id = await _db.insertOrder(newOrder);
    await _db.updateTableStatus(widget.table.id!, TableStatus.activeOrder);
    setState(() {
      _order = model.Order(
        id: id,
        tableId: widget.table.id!,
        dateTime: newOrder.dateTime,
      );
    });
  }

  Future<void> _addProduct() async {
    if (_order == null) return;

    final selection = await Navigator.of(context).push<ProductSelection>(
      MaterialPageRoute(
        builder: (_) => ProductPickerScreen(products: _allProducts),
      ),
    );

    if (selection == null) return;

    final item = OrderItem(
      orderId: _order!.id!,
      productId: selection.product.id!,
      quantity: selection.quantity,
      note: selection.note,
      unitPrice: selection.product.price,
    );

    await _db.insertOrderItem(item);
    await _db.recalculateOrderTotal(_order!.id!);

    final refreshedItems = await _db.getOrderItems(_order!.id!);
    setState(() => _items = refreshedItems);
  }

  Future<void> _removeItem(OrderItem item) async {
    await _db.deleteOrderItem(item.id!);
    await _db.recalculateOrderTotal(_order!.id!);
    final refreshedItems = await _db.getOrderItems(_order!.id!);
    setState(() => _items = refreshedItems);
  }

  Future<void> _finalizeOrder() async {
    if (_order == null || _items.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar pedido'),
        content: Text(
          'Total: S/ ${_total.toStringAsFixed(2)}\n¿Confirmas que el pedido está completo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await _db.closeOrder(_order!.id!, _total);
    await _db.updateTableStatus(widget.table.id!, TableStatus.free);

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mesa ${widget.table.number} - Piso ${widget.table.floor}'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
          ? _buildNoOrderYet()
          : _buildOrderInProgress(),
      bottomNavigationBar: _order == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total: S/ ${_total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _items.isEmpty ? null : _finalizeOrder,
                      icon: const Icon(Icons.check),
                      label: const Text('Finalizar pedido'),
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: _order == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _addProduct,
              icon: const Icon(Icons.add),
              label: const Text('Agregar producto'),
            ),
    );
  }

  Widget _buildNoOrderYet() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Esta mesa no tiene un pedido abierto.'),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _startOrder,
            icon: const Icon(Icons.add),
            label: const Text('Iniciar pedido'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInProgress() {
    if (_items.isEmpty) {
      return const Center(
        child: Text('Pedido iniciado. Toca "Agregar producto" para empezar.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = _items[index];
        final product = _productsById[item.productId];
        return ListTile(
          title: Text('${item.quantity}x ${product?.name ?? 'Producto'}'),
          subtitle: item.note != null && item.note!.isNotEmpty
              ? Text(
                  'Nota: ${item.note}',
                  style: const TextStyle(fontStyle: FontStyle.italic),
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('S/ ${item.subtotal.toStringAsFixed(2)}'),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _removeItem(item),
              ),
            ],
          ),
        );
      },
    );
  }
}
