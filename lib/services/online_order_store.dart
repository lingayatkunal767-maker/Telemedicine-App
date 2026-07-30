/// In-memory store for online delivery orders.
/// In a real app these would come from a backend/Firestore stream.
class OnlineOrderStore {
  OnlineOrderStore._();
  static final OnlineOrderStore instance = OnlineOrderStore._();

  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'ORD-001',
      'patientName': 'Ramesh Kumar',
      'patientInitials': 'RK',
      'patientId': '#84920',
      'medicines': [
        {'name': 'Paracetamol 500mg', 'qty': '2 Strips', 'price': 48.0},
        {'name': 'Vitamin C 1000mg', 'qty': '1 Box', 'price': 120.0},
      ],
      'address': 'Rampur Village, Block 3',
      'distance': '2.4 km',
      'total': 168.0,
      'paymentMode': 'Online Paid',
      'time': '10 mins ago',
      'status': 'pending', // pending | accepted | dispatched | delivered | declined
    },
    {
      'id': 'ORD-002',
      'patientName': 'Priya Sharma',
      'patientInitials': 'PS',
      'patientId': '#31045',
      'medicines': [
        {'name': 'Azithromycin 500mg', 'qty': '1 Strip', 'price': 85.0},
      ],
      'address': 'Sector 14, Near Bus Stand',
      'distance': '1.1 km',
      'total': 85.0,
      'paymentMode': 'Cash on Delivery',
      'time': '32 mins ago',
      'status': 'pending',
    },
    {
      'id': 'ORD-003',
      'patientName': 'Suresh Patel',
      'patientInitials': 'SP',
      'patientId': '#56302',
      'medicines': [
        {'name': 'Cetirizine 10mg', 'qty': '1 Strip', 'price': 35.0},
        {'name': 'Ibuprofen 400mg', 'qty': '1 Strip', 'price': 42.0},
      ],
      'address': 'Green Colony, House 8',
      'distance': '3.7 km',
      'total': 77.0,
      'paymentMode': 'Online Paid',
      'time': '1 hr ago',
      'status': 'accepted',
    },
  ];

  List<Map<String, dynamic>> get orders => List.from(_orders);

  List<Map<String, dynamic>> get pendingOrders =>
      _orders.where((o) => o['status'] == 'pending').toList();

  void updateStatus(String orderId, String newStatus) {
    final idx = _orders.indexWhere((o) => o['id'] == orderId);
    if (idx >= 0) _orders[idx] = {..._orders[idx], 'status': newStatus};
  }
}
