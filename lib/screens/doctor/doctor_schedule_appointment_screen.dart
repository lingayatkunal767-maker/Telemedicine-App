import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/local_db_service.dart';
import 'package:google_fonts/google_fonts.dart';

class DoctorScheduleAppointmentScreen extends StatefulWidget {
  const DoctorScheduleAppointmentScreen({super.key});

  @override
  State<DoctorScheduleAppointmentScreen> createState() =>
      _DoctorScheduleAppointmentScreenState();
}

class _DoctorScheduleAppointmentScreenState
    extends State<DoctorScheduleAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _doctorNameCtrl = TextEditingController();
  final _timeSlotCtrl = TextEditingController();
  final _patientNameCtrl = TextEditingController();
  final _clinicInfoCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  DateTime? _selectedDate;
  String _specialty = 'General Physician';
  bool _isSaving = false;

  final List<String> _specialties = [
    'General Physician',
    'Orthopedics',
    'Gynecologist',
    'Pediatrician',
    'Cardiologist',
    'Dermatology',
    'Neurologist',
    'Psychiatrist',
  ];

  static const _teal = Color(0xFF3ECFBA);
  static const _navy = Color(0xFF1B3A5C);
  static const _bg = Color(0xFFF4F7FA);

  @override
  void dispose() {
    _doctorNameCtrl.dispose();
    _timeSlotCtrl.dispose();
    _patientNameCtrl.dispose();
    _clinicInfoCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: _teal,
            colorScheme: const ColorScheme.light(primary: _teal),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a date'),
          backgroundColor: Colors.red.shade400,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final dateStr =
        '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}';
        
    // Wait for the UI to show saving indicator
    await Future.delayed(const Duration(milliseconds: 600));

    final record = DoctorSchedule(
      doctorName: _doctorNameCtrl.text.trim(),
      date: dateStr,
      timeSlot: _timeSlotCtrl.text.trim(),
      specialty: _specialty,
      patientName: _patientNameCtrl.text.trim().isEmpty ? null : _patientNameCtrl.text.trim(),
      clinicInfo: _clinicInfoCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    await LocalDbService.saveDoctorSchedule(record);

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Schedule created successfully!'),
          backgroundColor: _teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: _navy, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Schedule Management',
          style: GoogleFonts.nunito(
            color: _navy,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: _isSaving
          ? const Center(
              child: CircularProgressIndicator(color: _teal),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create New Slot',
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Provide details for the appointment schedule. If you leave the patient name blank, it will be visible to all patients.',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInputLabel('Doctor Name'),
                    _buildTextField(_doctorNameCtrl, 'e.g. Dr. R. D. Sharma', Icons.person_rounded),
                    const SizedBox(height: 16),
                    _buildInputLabel('Specialization'),
                    _buildDropdown(),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputLabel('Date'),
                              GestureDetector(
                                onTap: _pickDate,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.calendar_today_rounded, color: _teal, size: 20),
                                      const SizedBox(width: 12),
                                      Text(
                                        _selectedDate == null
                                            ? 'Select Date'
                                            : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          color: _selectedDate == null ? Colors.grey.shade400 : _navy,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputLabel('Time Slot'),
                              _buildTextField(_timeSlotCtrl, 'e.g. 10:00 - 11:00', Icons.access_time_rounded),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInputLabel('Patient Name (Optional)'),
                    _buildTextField(_patientNameCtrl, 'Leave blank for open slot', Icons.people_alt_rounded, isRequired: false),
                    const SizedBox(height: 16),
                    _buildInputLabel('Clinic / Hospital Information'),
                    _buildTextField(_clinicInfoCtrl, 'e.g. Apollo Hospital', Icons.local_hospital_rounded),
                    const SizedBox(height: 16),
                    _buildInputLabel('City'),
                    _buildTextField(_cityCtrl, 'e.g. Nagpur', Icons.location_city_rounded),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _saveSchedule,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _teal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Save Schedule',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.nunito(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: _navy,
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, {bool isRequired = true}) {
    return TextFormField(
      controller: ctrl,
      validator: isRequired ? (v) => v == null || v.isEmpty ? 'Required' : null : null,
      style: GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: _navy,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.nunito(
          fontSize: 14,
          color: Colors.grey.shade400,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(icon, color: _teal, size: 22),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _teal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.red.shade300),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _specialty,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _teal),
          style: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _navy,
          ),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() => _specialty = newValue);
            }
          },
          items: _specialties.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        ),
      ),
    );
  }
}
