import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/online_order_store.dart';

class PharmacistOnlineOrdersScreen extends StatefulWidget {
  const PharmacistOnlineOrdersScreen({super.key});

  @override
  State<PharmacistOnlineOrdersScreen> createState() =>
      _PharmacistOnlineOrdersScreenState();
}

class _PharmacistOnlineOrdersScreenState
    extends State<PharmacistOnlineOrdersScreen>
    with SingleTickerProviderStateMixin {
  // ── colours ──────────────────────────────────────────────────────
  static const _teal = Color(0xFF38C9AC);
  static const _darkBlue = Color(0xFF023B56);
  static const _bg = Color(0xFFF4F7FA);

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filtered(List<String> statuses) =>
      OnlineOrderStore.instance.orders
          .where((o) => statuses.contains(o['status']))
          .toList();

  void _updateStatus(String orderId, String status) {
    OnlineOrderStore.instance.updateStatus(orderId, status);
    setState(() {});
    _showSnack(status == 'accepted'
        ? '✅ Order accepted!'
        : status == 'declined'
            ? '❌ Order declined'
            : status == 'dispatched'
                ? '🚚 Order dispatched!'
                : '📦 Order delivered!');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: _darkBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStats(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOrderList(_filtered(['pending'])),
                  _buildOrderList(_filtered(['accepted', 'dispatched'])),
                  _buildOrderList(_filtered(['delivered', 'declined'])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Online Orders',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: _darkBlue,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'Manage delivery requests',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _darkBlue,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _darkBlue.withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.delivery_dining_rounded,
                color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  // ── Stats strip ───────────────────────────────────────────────────
  Widget _buildStats() {
    final all = OnlineOrderStore.instance.orders;
    final pending = all.where((o) => o['status'] == 'pending').length;
    final active = all
        .where((o) =>
            o['status'] == 'accepted' || o['status'] == 'dispatched')
        .length;
    final done =
        all.where((o) => o['status'] == 'delivered').length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          _statChip(Icons.pending_actions_rounded, '$pending', 'New',
              const Color(0xFFFF9800), const Color(0xFFFFF4E5)),
          const SizedBox(width: 12),
          _statChip(Icons.local_shipping_rounded, '$active', 'Active',
              const Color(0xFF2D8CFF), const Color(0xFFE8F6FF)),
          const SizedBox(width: 12),
          _statChip(Icons.check_circle_rounded, '$done', 'Delivered',
              const Color(0xFF34C759), const Color(0xFFE8FFEF)),
        ],
      ),
    );
  }

  Widget _statChip(
      IconData icon, String value, String label, Color color, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration:
                  BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: _darkBlue,
                    )),
                Text(label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab bar ───────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: _darkBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey.shade500,
          labelStyle: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w800),
          unselectedLabelStyle: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600),
          padding: const EdgeInsets.all(4),
          tabs: const [
            Tab(text: 'New'),
            Tab(text: 'Active'),
            Tab(text: 'Done'),
          ],
        ),
      ),
    );
  }

  // ── Order list ────────────────────────────────────────────────────
  Widget _buildOrderList(List<Map<String, dynamic>> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(Icons.shopping_bag_outlined,
                  size: 48, color: Colors.grey.shade300),
            ),
            const SizedBox(height: 16),
            Text('No orders here',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade400,
                )),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      physics: const BouncingScrollPhysics(),
      itemCount: orders.length,
      itemBuilder: (_, i) => _buildOrderCard(orders[i]),
    );
  }

  // ── Order card ────────────────────────────────────────────────────
  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = order['status'] as String;
    final meds = order['medicines'] as List<dynamic>;

    final statusConfig = _statusConfig(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: statusConfig['borderColor'] as Color, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─ Top row: patient + status + time ─
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_teal.withOpacity(0.7), _teal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      order['patientInitials'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order['patientName'] as String,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: _darkBlue,
                        ),
                      ),
                      Text(
                        'Patient ${order['patientId']}  •  ${order['time']}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(status, statusConfig),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Divider(color: Colors.grey.shade100, height: 1),

          // ─ Medicines list ─
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: meds.map((m) {
                final med = m as Map<String, dynamic>;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _teal,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${med['name']}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2E35),
                          ),
                        ),
                      ),
                      Text(
                        med['qty'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          // ─ Address + payment ─
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on_rounded,
                      color: _teal, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${order['address']}  (${order['distance']})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: order['paymentMode'] == 'Online Paid'
                          ? const Color(0xFFE8FFEF)
                          : const Color(0xFFFFF4E5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order['paymentMode'] as String,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: order['paymentMode'] == 'Online Paid'
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─ Total + action buttons ─
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                Text(
                  '₹${(order['total'] as double).toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: _darkBlue,
                  ),
                ),
                Text(
                  '  total',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade500,
                  ),
                ),
                const Spacer(),
                ..._buildActions(order, status),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions(Map<String, dynamic> order, String status) {
    final id = order['id'] as String;
    switch (status) {
      case 'pending':
        return [
          _actionBtn(
            label: 'Decline',
            color: const Color(0xFFE74C3C),
            bg: const Color(0xFFFFE8E8),
            onTap: () => _confirmDecline(id),
          ),
          const SizedBox(width: 10),
          _actionBtn(
            label: 'Accept',
            color: Colors.white,
            bg: _teal,
            filled: true,
            onTap: () => _updateStatus(id, 'accepted'),
          ),
        ];
      case 'accepted':
        return [
          _actionBtn(
            label: 'Dispatch',
            color: Colors.white,
            bg: const Color(0xFF2D8CFF),
            filled: true,
            icon: Icons.local_shipping_rounded,
            onTap: () => _updateStatus(id, 'dispatched'),
          ),
        ];
      case 'dispatched':
        return [
          _actionBtn(
            label: 'Delivered',
            color: Colors.white,
            bg: const Color(0xFF34C759),
            filled: true,
            icon: Icons.check_circle_rounded,
            onTap: () => _updateStatus(id, 'delivered'),
          ),
        ];
      default:
        return [];
    }
  }

  Widget _actionBtn({
    required String label,
    required Color color,
    required Color bg,
    required VoidCallback onTap,
    bool filled = false,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: bg.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 5),
            ],
            Text(label,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                )),
          ],
        ),
      ),
    );
  }

  void _confirmDecline(String orderId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 5,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const Icon(Icons.cancel_rounded,
                color: Color(0xFFE74C3C), size: 48),
            const SizedBox(height: 12),
            const Text('Decline Order?',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1A2E35))),
            const SizedBox(height: 8),
            Text('This action will notify the patient.',
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: Colors.grey.shade300, width: 1.5),
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A2E35))),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _updateStatus(orderId, 'declined');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE74C3C),
                      foregroundColor: Colors.white,
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 3,
                    ),
                    child: const Text('Decline',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String status, Map<String, dynamic> cfg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: cfg['badgeBg'] as Color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        cfg['label'] as String,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: cfg['badgeColor'] as Color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Map<String, dynamic> _statusConfig(String status) {
    switch (status) {
      case 'pending':
        return {
          'label': 'New Order',
          'badgeBg': const Color(0xFFFFF4E5),
          'badgeColor': const Color(0xFFFF9800),
          'borderColor': const Color(0xFFFFE0B2),
        };
      case 'accepted':
        return {
          'label': 'Accepted',
          'badgeBg': const Color(0xFFE8F6FF),
          'badgeColor': const Color(0xFF2D8CFF),
          'borderColor': const Color(0xFFBBDEFB),
        };
      case 'dispatched':
        return {
          'label': 'Dispatched',
          'badgeBg': const Color(0xFFE8F0FF),
          'badgeColor': const Color(0xFF5C6BC0),
          'borderColor': const Color(0xFFC5CAE9),
        };
      case 'delivered':
        return {
          'label': 'Delivered',
          'badgeBg': const Color(0xFFE8FFEF),
          'badgeColor': const Color(0xFF34C759),
          'borderColor': const Color(0xFFC8E6C9),
        };
      default: // declined
        return {
          'label': 'Declined',
          'badgeBg': const Color(0xFFFFE8E8),
          'badgeColor': const Color(0xFFE74C3C),
          'borderColor': const Color(0xFFFFCDD2),
        };
    }
  }
}
