import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/local_db_service.dart';
import 'package:flutter_application_1/screens/patient/booking_complete_screen.dart';

class BookAppointmentScreen extends StatefulWidget {
  final String doctorName;
  final String specialty;
  final String slots;

  const BookAppointmentScreen({
    super.key,
    required this.doctorName,
    required this.specialty,
    required this.slots,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  static const _teal = Color(0xFF3ECFBA);
  static const _tealDark = Color(0xFF1B3A5C);
  static const _bg = Color(0xFFF4F7FA);
  static const _textDark = Color(0xFF1A2E35);
  static const _textGrey = Color(0xFF8A9EAA);

  int _selectedDay = 7;
  String _selectedMonth = 'January';
  int _selectedYear = 2025;
  String? _selectedSlot;
  String _selectedGender = 'Female';

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _problemController = TextEditingController();

  final _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final _years = [2024, 2025, 2026, 2027];
  late final List<String> _timeSlots;
  final _genders = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _timeSlots = widget.slots.contains(',')
        ? widget.slots.split(',').map((s) => s.trim()).toList()
        : [widget.slots];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _problemController.dispose();
    super.dispose();
  }

  // Derive "HH AM – HH PM" label from slots string
  String get _slotLabel {
    if (widget.slots.contains('9:00') || widget.slots.contains('10:00')) {
      return '9 AM - 4 PM';
    }
    if (widget.slots.contains('6:00')) return '6 AM - 11 AM';
    return widget.slots;
  }

  Future<void> _bookNow() async {
    // ── Validation ────────────────────────────────────────
    if (_nameController.text.trim().isEmpty) {
      _showError('Please enter the patient\'s full name.');
      return;
    }
    final ageText = _ageController.text.trim();
    if (ageText.isEmpty) {
      _showError('Please enter the patient\'s age.');
      return;
    }
    final age = int.tryParse(ageText);
    if (age == null || age <= 0 || age > 120) {
      _showError('Please enter a valid age (1–120).');
      return;
    }
    if (_selectedSlot == null) {
      _showError('Please select a time slot.');
      return;
    }
    if (_problemController.text.trim().isEmpty) {
      _showError('Please describe your problem.');
      return;
    }

    // ── Save appointment to local DB ──────────────────────────────
    final dateStr = '$_selectedDay $_selectedMonth $_selectedYear';
    await LocalDbService.saveAppointment(
      AppointmentRecord(
        doctorName: widget.doctorName,
        specialty: widget.specialty,
        date: dateStr,
        timeSlot: _selectedSlot!,
        patientName: _nameController.text.trim(),
        patientAge: _ageController.text.trim(),
        gender: _selectedGender,
        problem: _problemController.text.trim(),
        status: 'Pending',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );

    if (!mounted) return;

    // Show a brief popup notification before navigating
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: _teal.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: _teal,
                  size: 40,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Appointment Booked!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your appointment with ${widget.doctorName} has been received. You will be notified once confirmed.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: _textGrey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, _, _) => const BookingCompleteScreen(),
                        transitionsBuilder: (_, anim, _, child) =>
                            FadeTransition(opacity: anim, child: child),
                        transitionDuration: const Duration(milliseconds: 500),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFE05252),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildHeader(top, context),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSlotBanner(),
                  const SizedBox(height: 22),
                  _buildDatePicker(),
                  const SizedBox(height: 22),
                  _buildSlotSelector(),
                  const SizedBox(height: 22),
                  _buildPatientDetails(),
                  const SizedBox(height: 22),
                  _buildProblemField(),
                  const SizedBox(height: 30),
                  _buildBottomButtons(context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────
  Widget _buildHeader(double topPadding, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(18, topPadding + 12, 18, 18),
      color: Colors.white,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: const Icon(
              Icons.arrow_back_ios_rounded,
              size: 20,
              color: _textDark,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Book Appointment',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
          ),
          _iconBtn(Icons.notifications_outlined),
          const SizedBox(width: 8),
          _profileCircle(),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F8),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFDDE5ED), width: 1),
      ),
      child: Icon(icon, size: 20, color: _textDark),
    );
  }

  Widget _profileCircle() {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(color: _tealDark, shape: BoxShape.circle),
      child: const Icon(Icons.person_rounded, color: Colors.white, size: 21),
    );
  }

  // ── Slot banner ───────────────────────────────────────────────
  Widget _buildSlotBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.alarm_rounded, size: 24, color: _teal),
          const SizedBox(width: 10),
          Text(
            _slotLabel,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  // ── Date picker ───────────────────────────────────────────────
  Widget _buildDatePicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Flexible(
            child: Text(
              'Choose Date',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          // Day dropdown
          SizedBox(
            width: 54,
            child: _dropdownBox<int>(
              value: _selectedDay,
              items: List.generate(31, (i) => i + 1),
              label: (v) => v.toString(),
              onChanged: (v) => setState(() => _selectedDay = v!),
            ),
          ),
          const SizedBox(width: 6),
          // Month dropdown
          SizedBox(
            width: 68,
            child: _dropdownBox<String>(
              value: _selectedMonth,
              items: _months,
              label: (v) => v.substring(0, 3),
              onChanged: (v) => setState(() => _selectedMonth = v!),
            ),
          ),
          const SizedBox(width: 6),
          // Year dropdown
          SizedBox(
            width: 76,
            child: _dropdownBox<int>(
              value: _selectedYear,
              items: _years,
              label: (v) => v.toString(),
              onChanged: (v) => setState(() => _selectedYear = v!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdownBox<T>({
    required T value,
    required List<T> items,
    required String Function(T) label,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDDE5ED), width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: _textGrey,
          ),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
          items: items
              .map((e) => DropdownMenuItem<T>(value: e, child: Text(label(e))))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Slot selector ─────────────────────────────────────────────
  Widget _buildSlotSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Slot',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: _timeSlots.map((slot) {
            final selected = _selectedSlot == slot;
            return GestureDetector(
              onTap: () => setState(() => _selectedSlot = slot),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected ? _teal : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected ? _teal : const Color(0xFFCDE8F0),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: selected
                          ? _teal.withOpacity(0.25)
                          : Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  slot,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : _textDark,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Patient details ───────────────────────────────────────────
  Widget _buildPatientDetails() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Patient Details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 16),
          _label('Full Name'),
          const SizedBox(height: 6),
          _textField(_nameController, 'Nita'),
          const SizedBox(height: 14),
          _label('Age'),
          const SizedBox(height: 6),
          _textField(_ageController, '30', keyboardType: TextInputType.number),
          const SizedBox(height: 14),
          _label('Gender'),
          const SizedBox(height: 10),
          _buildGenderPicker(),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _textDark,
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDDE5ED), width: 1),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 14, color: _textDark),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 13.5, color: _textGrey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildGenderPicker() {
    return Row(
      children: _genders.map((g) {
        final selected = _selectedGender == g;
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: GestureDetector(
            onTap: () => setState(() => _selectedGender = g),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? _teal : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected ? _teal : const Color(0xFFCDE8F0),
                  width: 1.5,
                ),
              ),
              child: Text(
                g,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : _textDark,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Problem description ───────────────────────────────────────
  Widget _buildProblemField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Describe your problem',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDE5ED), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _problemController,
            maxLines: 4,
            style: const TextStyle(fontSize: 13.5, color: _textDark),
            decoration: const InputDecoration(
              hintText: 'Enter Your Problem Here...',
              hintStyle: TextStyle(fontSize: 13, color: _textGrey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14),
            ),
          ),
        ),
      ],
    );
  }

  // ── Action buttons ────────────────────────────────────────────
  Widget _buildBottomButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _teal,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: GestureDetector(
            onTap: _bookNow,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: _tealDark,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _tealDark.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'Book Now',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
