// Shared in-memory stock store so scanner additions are visible in the Stock screen
class StockStore {
  StockStore._();
  static final StockStore instance = StockStore._();

  final List<Map<String, dynamic>> _items = [
    {
      'name': 'Paracetamol 500mg',
      'batch': 'BT-2201',
      'qty': 120,
      'exp': '12/2025',
      'inStock': true,
      'scanned': false,
    },
    {
      'name': 'Ibuprofen 400mg',
      'batch': 'BT-3304',
      'qty': 111,
      'exp': '6/2027',
      'inStock': true,
      'scanned': false,
    },
    {
      'name': 'Azithromycin 500mg',
      'batch': 'BT-0987',
      'qty': 100,
      'exp': '8/2025',
      'inStock': true,
      'scanned': false,
    },
    {
      'name': 'Cetirizine 10mg',
      'batch': 'BT-5512',
      'qty': 10,
      'exp': '1/2026',
      'inStock': true,
      'scanned': false,
    },
  ];

  List<Map<String, dynamic>> get items => List.unmodifiable(_items);

  /// Add or update a stock item by name (case-insensitive match).
  void addOrUpdate({
    required String name,
    required String batch,
    required String expiry,
    int qty = 1,
  }) {
    final idx = _items.indexWhere(
      (e) => (e['name'] as String).toLowerCase() == name.toLowerCase(),
    );
    if (idx >= 0) {
      _items[idx] = {
        ..._items[idx],
        'batch': batch,
        'exp': expiry,
        'inStock': true,
        'scanned': true,
      };
    } else {
      _items.insert(0, {
        'name': name,
        'batch': batch,
        'qty': qty,
        'exp': expiry,
        'inStock': true,
        'scanned': true,
      });
    }
  }
}
