import 'package:flutter/material.dart';
import '../../data/models/product.dart';

/// Resultado que devuelve esta pantalla al elegir un producto.
class ProductSelection {
  final Product product;
  final int quantity;
  final String? note;

  ProductSelection({required this.product, required this.quantity, this.note});
}

class ProductPickerScreen extends StatefulWidget {
  final List<Product> products;

  const ProductPickerScreen({super.key, required this.products});

  @override
  State<ProductPickerScreen> createState() => _ProductPickerScreenState();
}

class _ProductPickerScreenState extends State<ProductPickerScreen> {
  String _search = '';

  Map<String, List<Product>> get _grouped {
    final filtered = widget.products.where(
      (p) => p.name.toLowerCase().contains(_search.toLowerCase()),
    );
    final map = <String, List<Product>>{};
    for (final p in filtered) {
      map.putIfAbsent(p.category, () => []).add(p);
    }
    return map;
  }

  Future<void> _openQuantityDialog(Product product) async {
    int quantity = 1;
    final noteController = TextEditingController();

    final result = await showDialog<ProductSelection>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(product.name),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.description != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        product.description!,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                  Text('S/ ${product.price.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: quantity > 1
                            ? () => setStateDialog(() => quantity--)
                            : null,
                      ),
                      Text('$quantity', style: const TextStyle(fontSize: 18)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => setStateDialog(() => quantity++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Nota (opcional)',
                      hintText: 'Ej: partido en octavos, sin cebolla...',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(
                    ProductSelection(
                      product: product,
                      quantity: quantity,
                      note: noteController.text.trim().isEmpty
                          ? null
                          : noteController.text.trim(),
                    ),
                  ),
                  child: const Text('Agregar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null && mounted) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _grouped;
    final categories = grouped.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Elegir producto'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar producto...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
        ),
      ),
      body: ListView(
        children: categories.map((category) {
          final items = grouped[category]!;
          return ExpansionTile(
            title: Text(
              category,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            initiallyExpanded: categories.length == 1,
            children: items.map((product) {
              return ListTile(
                title: Text(product.name),
                subtitle: product.description != null
                    ? Text(
                        product.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : null,
                trailing: Text('S/ ${product.price.toStringAsFixed(2)}'),
                onTap: () => _openQuantityDialog(product),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}
