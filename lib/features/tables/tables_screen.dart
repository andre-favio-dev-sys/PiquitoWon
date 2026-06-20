import 'package:flutter/material.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/restaurant_table.dart';
import '../orders/order_screen.dart';

class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<RestaurantTable>> _tablesFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTables();
  }

  void _loadTables() {
    _tablesFuture = DatabaseHelper.instance.getTables();
  }

  Future<void> _refresh() async {
    setState(_loadTables);
    await _tablesFuture;
  }

  Color _colorForStatus(String status) {
    switch (status) {
      case TableStatus.occupied:
        return Colors.orange;
      case TableStatus.activeOrder:
        return Colors.redAccent;
      case TableStatus.free:
      default:
        return Colors.green;
    }
  }

  String _labelForStatus(String status) {
    switch (status) {
      case TableStatus.occupied:
        return 'Ocupada';
      case TableStatus.activeOrder:
        return 'Con pedido';
      case TableStatus.free:
      default:
        return 'Libre';
    }
  }

  Future<void> _onTableTap(RestaurantTable table) async {
    // Al volver de la pantalla de pedido, refrescamos por si cambió el estado.
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => OrderScreen(table: table)));
    if (mounted) _refresh();
  }

  Widget _buildGrid(List<RestaurantTable> tables, int floor) {
    final filtered = tables.where((t) => t.floor == floor).toList()
      ..sort((a, b) => a.number.compareTo(b.number));

    if (filtered.isEmpty) {
      return const Center(
        child: Text('No hay mesas registradas en este piso.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final table = filtered[index];
          final color = _colorForStatus(table.status);
          return InkWell(
            onTap: () => _onTableTap(table),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                border: Border.all(color: color, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Mesa ${table.number}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _labelForStatus(table.status),
                    style: TextStyle(color: color, fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PiquitoWon - Mesas'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Piso 1'),
            Tab(text: 'Piso 2'),
          ],
        ),
      ),
      body: FutureBuilder<List<RestaurantTable>>(
        future: _tablesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar mesas: ${snapshot.error}'),
            );
          }
          final tables = snapshot.data ?? [];
          return TabBarView(
            controller: _tabController,
            children: [_buildGrid(tables, 1), _buildGrid(tables, 2)],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
