import 'database_helper.dart';
import '../models/product.dart';
import '../models/restaurant_table.dart';

/// Carga inicial de datos: carta de productos y mesas.
/// Se ejecuta una sola vez, solo si las tablas están vacías.
/// Precios marcados como "verificar" en el documento de requerimientos
/// están cargados con el valor visible en la foto; ajústalos desde la
/// pantalla de administrador cuando confirmes los reales.
Future<void> seedInitialDataIfNeeded() async {
  final db = DatabaseHelper.instance;

  final existingProducts = await db.getProducts(onlyActive: false);
  if (existingProducts.isEmpty) {
    for (final p in _initialProducts) {
      await db.insertProduct(p);
    }
  }

  final existingTables = await db.getTables();
  if (existingTables.isEmpty) {
    for (final t in _initialTables) {
      await db.insertTable(t);
    }
  }
}

final List<Product> _initialProducts = [
  // Parrillitas regulares
  Product(
    name: 'Filete de Pollo',
    category: 'Parrillitas Regulares',
    price: 22.00,
    description: '1/2 chorizo, papas nativas, choclo y ensalada',
  ),
  Product(
    name: 'Lomo de Cerdo',
    category: 'Parrillitas Regulares',
    price: 22.00,
    description: '1/2 chorizo, papas nativas, choclo y ensalada',
  ),
  Product(
    name: 'Bife Regular',
    category: 'Parrillitas Regulares',
    price: 25.00,
    description: '1/2 chorizo, papas nativas, choclo y ensalada',
  ),

  // Platos especiales
  Product(name: 'Lomo Saltado', category: 'Platos Especiales', price: 17.00),
  Product(name: 'Caldo de Gallina', category: 'Platos Especiales', price: 8.00),
  Product(
    name: 'Aguadito Especial',
    category: 'Platos Especiales',
    price: 20.00,
  ),
  Product(
    name: 'Anticuchos',
    category: 'Platos Especiales',
    price: 24.00,
    description: '+ papas + choclo',
  ),

  // Pollo a la brasa
  Product(
    name: '1/8 Pollo a la Brasa',
    category: 'Pollo a la Brasa',
    price: 10.00,
    description: 'papas + ensalada',
  ),
  Product(
    name: '1/4 Pollo a la Brasa',
    category: 'Pollo a la Brasa',
    price: 17.00,
    description: 'aguadito + papas + ensalada',
  ),
  Product(
    name: '1/2 Pollo a la Brasa',
    category: 'Pollo a la Brasa',
    price: 32.00,
    description: 'aguadito + papas + ensalada',
  ),
  Product(
    name: 'Pollo Entero a la Brasa',
    category: 'Pollo a la Brasa',
    price: 60.00,
    description: 'ensalada + aguadito + papas',
  ),

  // Broaster
  Product(
    name: '2 Piezas Broaster',
    category: 'Broaster',
    price: 17.00,
    description: 'papas + cremas',
  ),
  Product(
    name: '4 Piezas Broaster',
    category: 'Broaster',
    price: 32.00,
    description: 'papas + cremas',
  ),
  Product(
    name: '8 Piezas Broaster',
    category: 'Broaster',
    price: 60.00,
    description: 'papas + cremas',
  ),

  // Alitas
  Product(
    name: '7 Alitas',
    category: 'Alitas',
    price: 17.00,
    description: 'papas + cremas',
  ),
  Product(
    name: '12 Alitas',
    category: 'Alitas',
    price: 32.00,
    description: 'papas + cremas',
  ),
  Product(
    name: '26 Alitas',
    category: 'Alitas',
    price: 60.00,
    description: 'papas + cremas',
  ),

  // Salchipapas
  Product(
    name: 'Salchiwón',
    category: 'Salchipapas',
    price: 16.00,
    description:
        'salchicha ahumada, salchicha de pollo, pollo desmenuzado, queso edam, papas nativas, full cremas',
  ),
  Product(
    name: 'Salchi-Broaster',
    category: 'Salchipapas',
    price: 16.00,
    description:
        'salchicha ahumada, pollo broaster, pieza de broaster, full cremas',
  ),
  Product(
    name: 'La Golosa',
    category: 'Salchipapas',
    price: 20.00,
    description:
        'huevo frito, salchichas, pollo a la brasa desmenuzado, queso edam, papas nativas, full cremas',
  ),

  // Mostritos
  Product(name: 'Porción de Chaufa', category: 'Mostritos', price: 8.00),
  Product(name: 'Mostrito de Octavo', category: 'Mostritos', price: 12.00),
  Product(name: 'Mostrito de Cuarto', category: 'Mostritos', price: 19.00),

  // Cortes Won
  Product(
    name: 'Tomahawk',
    category: 'Cortes Won',
    price: 65.00,
    description: '480gr, 1 chorizo, papas nativas, choclo y ensalada',
  ),
  Product(
    name: 'Asado de Tira',
    category: 'Cortes Won',
    price: 24.00,
    description: '450gr, 1 chorizo, papas nativas, choclo y ensalada',
  ),
  Product(
    name: 'Bife de Chorizo',
    category: 'Cortes Won',
    price: 39.00,
    description: '380gr, 1 chorizo, papas nativas, choclo y ensalada',
  ),
  Product(
    name: 'Bife Especial',
    category: 'Cortes Won',
    price: 35.00,
    description: '450gr, 1 chorizo, papas nativas, choclo y ensalada',
  ),
  Product(
    name: 'Picaña',
    category: 'Cortes Won',
    price: 70.00,
    description: '300gr, 1 chorizo, papas nativas, choclo y ensalada',
  ),

  // Combos parrilleros
  Product(
    name: 'Megaparrilla (5 personas)',
    category: 'Combos Parrilleros',
    price: 125.00,
    description:
        'Asado de tira, bife regular, lomo de cerdo, 2 chorizos, 2 anticuchos, papas, choclos, ensalada',
  ),
  Product(
    name: 'Pico Parrilla (4 personas)',
    category: 'Combos Parrilleros',
    price: 70.00,
    description:
        'Bife regular, lomo de cerdo, filete de pollo, 2 anticuchos, 2 chorizos, choclos, papas, ensalada',
  ),
  Product(
    name: 'Triple Won (3 personas)',
    category: 'Combos Parrilleros',
    price: 85.00,
    description:
        'Bife regular, lomo a la brasa, 2 anticuchos, 2 chorizos, choclo, papas, ensalada',
  ),
  Product(
    name: 'Pariwon (4 personas)',
    category: 'Combos Parrilleros',
    price: 65.00,
    description:
        'Bife regular, lomo de cerdo, 2 anticuchos, 2 chorizos, choclos, papas, ensalada',
  ),
  Product(
    name: 'Doble 1',
    category: 'Combos Parrilleros',
    price: 45.00,
    description: 'Bife regular, lomo de cerdo, papas nativas, ensalada',
  ),
  Product(
    name: 'Doble 2',
    category: 'Combos Parrilleros',
    price: 45.00,
    description: 'Lomo de cerdo, 1 chorizo, papas nativas, choclos, ensalada',
  ),
  Product(
    name: 'Doble 3',
    category: 'Combos Parrilleros',
    price: 44.00,
    description:
        'Bife regular, 1/4 pollo a la brasa, 1 chorizo, papas nativas, choclos, ensalada',
  ),

  // Pizzas (precio = tamaño mediana por defecto; familiar/personal se manejan como variantes a futuro)
  Product(
    name: 'Pico Pizza (Mediana)',
    category: 'Pizzas',
    price: 33.00,
    description:
        'Mozzarella, andino, parmesano, pepperoni, tocino, pollo a la brasa, salsa bbq/búfalo',
  ),
  Product(
    name: 'Pico Barbacoa (Mediana)',
    category: 'Pizzas',
    price: 25.00,
    description:
        'Mozzarella, andino, parmesano, salchicha arequipeña, pepperoni, chorizo, pollo a la brasa, salsa bbq',
  ),
  Product(
    name: 'Pepperoni (Mediana)',
    category: 'Pizzas',
    price: 25.00,
    description: 'Mozzarella, mantecoso, parmesano, pepperoni',
  ),
  Product(
    name: 'Americana (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description: 'Mozzarella, andino, parmesano, jamón y/o aceituna',
  ),
  Product(
    name: 'Hawaiana (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description: 'Mozzarella, edán, jamón, piña o durazno',
  ),
  Product(
    name: 'Argentina (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description: 'Mozzarella, andino, parmesano, salchicha arequipeña',
  ),
  Product(
    name: 'Characata (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description: 'Mozzarella, edán, parmesano, chorizo',
  ),
  Product(
    name: '4 Estaciones (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description: 'Americana, pepperoni, hawaiana y 3 quesos',
  ),
  Product(
    name: 'Vegetariana (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description:
        'Mozzarella, pimientos, tomate cherry, aceituna, maíz, brócoli',
  ),
  Product(
    name: 'Lomo Saltado Pizza (Mediana)',
    category: 'Pizzas',
    price: 33.00,
    description: '3 quesos, lomo, papas, cebolla y tostada',
  ),
  Product(
    name: 'Jamonada (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description: 'Mozzarella, andino, parmesano, tocino crocante, jamonada',
  ),
  Product(
    name: 'Rocoto Relleno (Mediana)',
    category: 'Pizzas',
    price: 33.00,
    description: '3 quesos, aderezo, rocoto',
  ),
  Product(
    name: 'Anticuchera (Mediana)',
    category: 'Pizzas',
    price: 33.00,
    description:
        'Mozzarella, andino, parmesano, anticuchos, papas fritas, tocino crocante',
  ),
  Product(
    name: 'Tocineta (Mediana)',
    category: 'Pizzas',
    price: 28.00,
    description: 'Mozzarella, andino, parmesano, tocino',
  ),

  // Drinks - vinos
  Product(name: 'Borgoña', category: 'Vinos', price: 40.00),
  Product(name: 'Rose', category: 'Vinos', price: 43.00),
  Product(name: 'Copa de Vino', category: 'Vinos', price: 13.00),
  Product(name: 'Cabernet Sauvignon', category: 'Vinos', price: 70.00),
  Product(name: 'Merlot', category: 'Vinos', price: 70.00),
  Product(name: 'Malbec', category: 'Vinos', price: 70.00),

  // Cócteles
  Product(name: 'Pisco Sour Maracuyá', category: 'Cócteles', price: 18.00),
  Product(name: 'Pisco Sour Clásico', category: 'Cócteles', price: 16.00),

  // Tragos largos
  Product(name: 'Mojito de Fresa', category: 'Tragos Largos', price: 15.00),
  Product(name: 'Mojito Clásico', category: 'Tragos Largos', price: 15.00),
  Product(name: 'Chilcano Clásico', category: 'Tragos Largos', price: 15.00),
  Product(name: 'Perú Libre', category: 'Tragos Largos', price: 15.00),
  Product(name: 'Piña Colada', category: 'Tragos Largos', price: 15.00),
  Product(name: 'Laguna Azul', category: 'Tragos Largos', price: 15.00),
  Product(name: 'Mojito de Maracuyá', category: 'Tragos Largos', price: 15.00),
  Product(
    name: 'Chilcano de Maracuyá',
    category: 'Tragos Largos',
    price: 15.00,
  ),
  Product(name: 'Cuba Libre', category: 'Tragos Largos', price: 15.00),
  Product(name: 'Hawaiano Azul', category: 'Tragos Largos', price: 15.00),

  // Frappes
  Product(name: 'Frappe Chocolate', category: 'Frappes', price: 10.00),
  Product(name: 'Frappe Café', category: 'Frappes', price: 10.00),
  Product(name: 'Frappe Sublime', category: 'Frappes', price: 12.00),
  Product(name: 'Frappe Oreo', category: 'Frappes', price: 10.00),
  Product(name: 'Frappe Fresa', category: 'Frappes', price: 10.00),
  Product(name: 'Frappe Doña Pepa', category: 'Frappes', price: 10.00),

  // Bebidas calientes
  Product(name: 'Ponche de Cacao', category: 'Bebidas Calientes', price: 12.00),
  Product(name: 'Vaso de Ponche', category: 'Bebidas Calientes', price: 4.00),

  // Bebidas frías
  Product(
    name: 'Chicha Morada (jarra)',
    category: 'Bebidas Frías',
    price: 10.00,
  ),
  Product(name: 'Vaso de Chicha', category: 'Bebidas Frías', price: 4.00),
  Product(name: 'Maracuyá (jarra)', category: 'Bebidas Frías', price: 14.00),
  Product(name: 'Piña (jarra)', category: 'Bebidas Frías', price: 14.00),
  Product(name: 'Coca Cola 2lt', category: 'Bebidas Frías', price: 15.00),
  Product(name: 'Inca Kola 2lt', category: 'Bebidas Frías', price: 15.00),
  Product(name: 'Kola Escocesa 1lt', category: 'Bebidas Frías', price: 14.00),
  Product(name: 'Coca Cola 1/2', category: 'Bebidas Frías', price: 5.00),
  Product(name: 'Inca Kola 1/2', category: 'Bebidas Frías', price: 5.00),

  // Cerveza
  Product(name: 'Corona Personal', category: 'Cerveza', price: 12.00),
  Product(name: 'Cusqueña Trigo', category: 'Cerveza', price: 8.00),

  // Postres
  Product(
    name: 'Waffles',
    category: 'Postres',
    price: 18.00,
    description: 'fresa, banana, helado, chantilly',
  ),
  Product(name: 'Banana Split', category: 'Postres', price: 14.00),
];

final List<RestaurantTable> _initialTables = [
  // 1er piso (mesa 6 no se incluye: aparece marcada como fuera de servicio)
  RestaurantTable(number: 1, floor: 1),
  RestaurantTable(number: 2, floor: 1),
  RestaurantTable(number: 3, floor: 1),
  RestaurantTable(number: 4, floor: 1),
  RestaurantTable(number: 5, floor: 1),

  // 2do piso
  RestaurantTable(number: 1, floor: 2),
  RestaurantTable(number: 2, floor: 2),
  RestaurantTable(number: 3, floor: 2),
  RestaurantTable(number: 4, floor: 2),
  RestaurantTable(number: 5, floor: 2),
  RestaurantTable(number: 6, floor: 2),
  RestaurantTable(number: 7, floor: 2),
  RestaurantTable(number: 8, floor: 2),
  RestaurantTable(number: 9, floor: 2),
  RestaurantTable(number: 10, floor: 2),
];
