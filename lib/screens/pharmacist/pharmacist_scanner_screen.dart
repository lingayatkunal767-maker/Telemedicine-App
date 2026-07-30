import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_application_1/services/stock_store.dart';

class PharmacistScannerScreen extends StatefulWidget {
  const PharmacistScannerScreen({super.key});

  @override
  State<PharmacistScannerScreen> createState() =>
      _PharmacistScannerScreenState();
}

class _PharmacistScannerScreenState extends State<PharmacistScannerScreen>
    with SingleTickerProviderStateMixin {
  // ── colours ─────────────────────────────────────────────────────
  static const _teal = Color(0xFF38C9AC);
  static const _darkBlue = Color(0xFF023B56);
  static const _bg = Color(0xFFEBF0F3);

  // ── scanner state ────────────────────────────────────────────────
  final MobileScannerController _cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
  );
  bool _isScannerActive = false;
  bool _isProcessing = false;
  String? _lastScannedRaw;

  // ── form ─────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _batchCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();

  // ── animation ────────────────────────────────────────────────────
  late AnimationController _scanLineCtrl;
  late Animation<double> _scanLineAnim;

  @override
  void initState() {
    super.initState();
    _scanLineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanLineAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scanLineCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scanLineCtrl.dispose();
    _cameraController.dispose();
    _nameCtrl.dispose();
    _batchCtrl.dispose();
    _expiryCtrl.dispose();
    super.dispose();
  }

  // ── QR / barcode parse ────────────────────────────────────────────
  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;
    final raw = barcode.rawValue!;
    if (raw == _lastScannedRaw) return;

    setState(() {
      _isProcessing = true;
      _lastScannedRaw = raw;
    });

    // Try to parse JSON like: {"name":"Med","batch":"BT001","expiry":"12/2026"}
    String name = '';
    String batch = '';
    String expiry = '';
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      name = (json['name'] ?? json['Name'] ?? '').toString();
      batch = (json['batch'] ?? json['Batch'] ?? '').toString();
      expiry = (json['expiry'] ?? json['Expiry'] ?? json['exp'] ?? '').toString();
    } catch (_) {
      // Plain text – treat the whole raw value as the name
      name = raw;
    }

    _nameCtrl.text = name;
    _batchCtrl.text = batch;
    _expiryCtrl.text = expiry;

    setState(() {
      _isScannerActive = false;
      _isProcessing = false;
    });
    _cameraController.stop();
    _showScannedSheet();
  }

  // ── bottom sheet: review & save ───────────────────────────────────
  void _showScannedSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScannedItemSheet(
        formKey: _formKey,
        nameCtrl: _nameCtrl,
        batchCtrl: _batchCtrl,
        expiryCtrl: _expiryCtrl,
        onSave: _saveStock,
        onRescan: _startScanner,
      ),
    ).whenComplete(() {
      // If they dismissed without saving, allow rescan
      if (mounted && !_isScannerActive) {
        setState(() => _isScannerActive = false);
      }
    });
  }

  void _startScanner() {
    Navigator.of(context).maybePop(); // close sheet if open
    _nameCtrl.clear();
    _batchCtrl.clear();
    _expiryCtrl.clear();
    _lastScannedRaw = null;
    setState(() => _isScannerActive = true);
    _cameraController.start();
  }

  void _stopScanner() {
    setState(() => _isScannerActive = false);
    _cameraController.stop();
  }

  void _saveStock() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    StockStore.instance.addOrUpdate(
      name: _nameCtrl.text.trim(),
      batch: _batchCtrl.text.trim(),
      expiry: _expiryCtrl.text.trim(),
    );
    Navigator.of(context).maybePop(); // close sheet
    _showSuccess();
    _nameCtrl.clear();
    _batchCtrl.clear();
    _expiryCtrl.clear();
    _lastScannedRaw = null;
    setState(() => _isScannerActive = false);
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text('Stock updated successfully!',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        backgroundColor: _teal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── manual form ───────────────────────────────────────────────────
  void _openManualEntry() {
    _nameCtrl.clear();
    _batchCtrl.clear();
    _expiryCtrl.clear();
    _showScannedSheet();
  }

  // ── build ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildScannerCard(),
                    const SizedBox(height: 24),
                    _buildManualCard(),
                    const SizedBox(height: 24),
                    _buildRecentSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Update Stocks',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: _darkBlue,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Scan or enter details manually',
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
            child: const Icon(Icons.person_outline, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ── Scanner card ──────────────────────────────────────────────────
  Widget _buildScannerCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _teal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.qr_code_scanner_rounded,
                      color: _teal, size: 22),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Scanner',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: _darkBlue,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Use camera to scan pack.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.auto_fix_high_rounded,
                    color: _teal, size: 14),
                const SizedBox(width: 6),
                Text(
                  'Auto-fills Name, Batch, Expiry',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Camera viewport
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _isScannerActive
                  ? _buildActiveCamera()
                  : _buildInactivePreview(),
            ),
          ),
          const SizedBox(height: 16),
          // Toggle button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: _isScannerActive
                ? OutlinedButton.icon(
                    onPressed: _stopScanner,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('Stop Scanner'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red, width: 1.5),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: _startScanner,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: const Text('Start Scanning'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _darkBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 4,
                      shadowColor: _darkBlue.withOpacity(0.35),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCamera() {
    return SizedBox(
      height: 260,
      child: Stack(
        children: [
          MobileScanner(
            controller: _cameraController,
            onDetect: _onDetect,
          ),
          // Corner brackets overlay
          _CameraOverlay(),
          // Animated scan line
          AnimatedBuilder(
            animation: _scanLineAnim,
            builder: (_, child) {
              return Positioned(
                top: 20 + _scanLineAnim.value * 200,
                left: 30,
                right: 30,
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        _teal.withOpacity(0.9),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            },
          ),
          // Hint text
          Positioned(
            bottom: 14,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Point camera at QR code or barcode',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInactivePreview() {
    return Container(
      height: 220,
      color: const Color(0xFFD9D9D9),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt_outlined,
                  size: 48, color: Colors.white70),
            ),
            const SizedBox(height: 12),
            const Text(
              'Camera off',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Manual entry card ─────────────────────────────────────────────
  Widget _buildManualCard() {
    return GestureDetector(
      onTap: _openManualEntry,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_darkBlue, const Color(0xFF0A5C7A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _darkBlue.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.edit_note_rounded,
                  color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manual Entry',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Enter medicine details without scanning',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white54, size: 16),
          ],
        ),
      ),
    );
  }

  // ── Recently scanned section ──────────────────────────────────────
  Widget _buildRecentSection() {
    final scanned = StockStore.instance.items
        .where((e) => e['scanned'] == true)
        .take(5)
        .toList();
    if (scanned.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recently Added',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: _darkBlue,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 12),
        ...scanned.map((item) => _buildRecentItem(item)),
      ],
    );
  }

  Widget _buildRecentItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _teal.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.medication_rounded,
                color: _teal, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] as String,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _darkBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Batch: ${item['batch'] ?? '—'}  •  Exp: ${item['exp']}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _teal.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Added',
              style: TextStyle(
                color: _teal,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Camera overlay ────────────────────────────────────────────────────
class _CameraOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _CornerPainter()),
    );
  }
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const color = Color(0xFF38C9AC);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const len = 28.0;
    const r = 10.0;

    // Top-left
    canvas.drawLine(Offset(r, 0), const Offset(r + len, 0), paint);
    canvas.drawLine(const Offset(0, r), Offset(0, r + len), paint);
    canvas.drawArc(const Rect.fromLTWH(0, 0, r * 2, r * 2),
        3.14, 0.5 * 3.14, false, paint);

    // Top-right
    canvas.drawLine(Offset(size.width - r - len, 0),
        Offset(size.width - r, 0), paint);
    canvas.drawLine(Offset(size.width, r), Offset(size.width, r + len), paint);
    canvas.drawArc(
        Rect.fromLTWH(size.width - r * 2, 0, r * 2, r * 2),
        -0.5 * 3.14,
        0.5 * 3.14,
        false,
        paint);

    // Bottom-left
    canvas.drawLine(Offset(r, size.height),
        Offset(r + len, size.height), paint);
    canvas.drawLine(Offset(0, size.height - r),
        Offset(0, size.height - r - len), paint);
    canvas.drawArc(
        Rect.fromLTWH(0, size.height - r * 2, r * 2, r * 2),
        0.5 * 3.14,
        0.5 * 3.14,
        false,
        paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - r - len, size.height),
        Offset(size.width - r, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - r),
        Offset(size.width, size.height - r - len), paint);
    canvas.drawArc(
        Rect.fromLTWH(size.width - r * 2, size.height - r * 2, r * 2, r * 2),
        0,
        0.5 * 3.14,
        false,
        paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Scanned / Manual entry bottom sheet ───────────────────────────────
class _ScannedItemSheet extends StatefulWidget {
  const _ScannedItemSheet({
    required this.formKey,
    required this.nameCtrl,
    required this.batchCtrl,
    required this.expiryCtrl,
    required this.onSave,
    required this.onRescan,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl;
  final TextEditingController batchCtrl;
  final TextEditingController expiryCtrl;
  final VoidCallback onSave;
  final VoidCallback onRescan;

  @override
  State<_ScannedItemSheet> createState() => _ScannedItemSheetState();
}

class _ScannedItemSheetState extends State<_ScannedItemSheet> {
  static const _teal = Color(0xFF38C9AC);
  static const _darkBlue = Color(0xFF023B56);

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
        prefixIcon: Icon(icon, color: _teal, size: 20),
        filled: true,
        fillColor: const Color(0xFFF4F7FA),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _teal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottom),
      child: Form(
        key: widget.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 42,
                height: 5,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _teal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.medication_rounded,
                      color: _teal, size: 22),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stock Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: _darkBlue,
                      ),
                    ),
                    Text(
                      'Review and save to stock',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Name
            TextFormField(
              controller: widget.nameCtrl,
              decoration: _inputDeco('Medicine Name', Icons.medication_outlined),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            // Batch
            TextFormField(
              controller: widget.batchCtrl,
              decoration: _inputDeco('Batch Number', Icons.numbers_rounded),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Batch is required' : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            // Expiry
            TextFormField(
              controller: widget.expiryCtrl,
              decoration:
                  _inputDeco('Expiry Date (MM/YYYY)', Icons.event_rounded),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              keyboardType: TextInputType.datetime,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Expiry is required'
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 28),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onRescan,
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                    label: const Text('Re-scan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _darkBlue,
                      side: BorderSide(
                          color: _darkBlue.withOpacity(0.4), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: widget.onSave,
                    icon: const Icon(Icons.save_rounded, size: 18),
                    label: const Text(
                      'Save to Stock',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 4,
                      shadowColor: _teal.withOpacity(0.4),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
