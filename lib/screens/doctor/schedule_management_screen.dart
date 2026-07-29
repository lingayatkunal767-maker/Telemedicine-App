import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/local_db_service.dart';

class ScheduleManagementScreen extends StatefulWidget {
  const ScheduleManagementScreen({super.key});

  @override
  State<ScheduleManagementScreen> createState() => _ScheduleManagementScreenState();
}

class _ScheduleManagementScreenState extends State<ScheduleManagementScreen> {
  static const _teal = Color(0xFF3ECFBA);
  static const _navy = Color(0xFF1B3A5C);
  static const _bg = Color(0xFFF4F7FA);
  static const _textDark = Color(0xFF1A2E35);
  static const _textGrey = Color(0xFF8A9EAA);

  final _nameController = TextEditingController();
  final _clinicController = TextEditingController();

  String _selectedSpecialty = 'General Physician';
  final _specialties = [
    'General Physician',
    'Cardiologist',
    'Dermatologist',
    'Pediatrician',
    'Orthopedics',
    'Gynecologist',
  ];

  String _selectedCity = 'Nagpur';
  final _cities = ['Nagpur', 'Mumbai', 'Pune', 'Delhi', 'Bangalore'];

  String _selectedPatient = 'Ritu Sharma';
  final _patients = ['Ritu Sharma', 'Kunal', 'John Doe', 'Priya Patel'];

  String _selectedDate = 'Today';
  final _dates = ['Today', 'Tomorrow', 'Day after tomorrow'];

  String _selectedSlot = '9:00 - 12:00';
  final _slots = ['9:00 - 12:00', '1:00 - 4:00', '4:00 - 6:00', '6:00 - 9:00'];

  @override
  void dispose() {
    _nameController.dispose();
    _clinicController.dispose();
    super.dispose();
  }

  Future<void> _publishSchedule() async {
    final name = _nameController.text.trim();
    final clinic = _clinicController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter doctor name');
      return;
    }
    if (clinic.isEmpty) {
      _showError('Please enter clinic information');
      return;
    }

    final record = DoctorSchedule(
      doctorName: 'Dr. $name',
      specialty: _selectedSpecialty,
      date: _selectedDate,
      timeSlot: _selectedSlot,
      clinicInfo: clinic,
      city: _selectedCity,
    );

    // Save doctor's availability
    await LocalDbService.saveDoctorSchedule(record);

    // ALSO save an AppointmentRecord so the patient immediately sees it
    final appt = AppointmentRecord(
      doctorName: 'Dr. $name',
      specialty: _selectedSpecialty,
      date: _selectedDate,
      timeSlot: _selectedSlot,
      patientName: _selectedPatient,
      patientAge: '28',
      gender: 'Female',
      problem: 'Routine Checkup',
      status: 'Confirmed',
      createdAt: DateTime.now().toIso8601String(),
    );
    await LocalDbService.saveAppointment(appt);

    if (!mounted) return;

    // Show success dialog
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
                'Schedule Published!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your availability has been added successfully and is now visible to patients.',
                textAlign: TextAlign.center,
                style: TextStyle(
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
                    Navigator.pop(context); // go back to home screen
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
                    'Done',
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
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _textDark),
        title: const Text(
          'Schedule Management',
          style: TextStyle(
            color: _textDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Doctor Details'),
            _buildTextField(
              controller: _nameController,
              label: 'Doctor Name (without Dr.)',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            _buildDropdown(
              label: 'Specialization',
              icon: Icons.medical_services_outlined,
              value: _selectedSpecialty,
              items: _specialties,
              onChanged: (val) => setState(() => _selectedSpecialty = val!),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Patient Details'),
            _buildDropdown(
              label: 'Select Patient',
              icon: Icons.person_add_alt_1_outlined,
              value: _selectedPatient,
              items: _patients,
              onChanged: (val) => setState(() => _selectedPatient = val!),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Availability'),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown(
                    label: 'Date',
                    icon: Icons.calendar_today_outlined,
                    value: _selectedDate,
                    items: _dates,
                    onChanged: (val) => setState(() => _selectedDate = val!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDropdown(
                    label: 'Time Slot',
                    icon: Icons.access_time,
                    value: _selectedSlot,
                    items: _slots,
                    onChanged: (val) => setState(() => _selectedSlot = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Clinic Location'),
            _buildTextField(
              controller: _clinicController,
              label: 'Clinic Name / Hospital Name',
              icon: Icons.local_hospital_outlined,
            ),
            const SizedBox(height: 16),
            _buildDropdown(
              label: 'City',
              icon: Icons.location_city_outlined,
              value: _selectedCity,
              items: _cities,
              onChanged: (val) => setState(() => _selectedCity = val!),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _publishSchedule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Publish Schedule',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: _textDark,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 14, color: _textDark),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: _textGrey, fontSize: 13),
          prefixIcon: Icon(icon, color: _teal, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _textGrey),
          isExpanded: true,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
          onChanged: onChanged,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Row(
                children: [
                  Icon(icon, color: _teal, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
