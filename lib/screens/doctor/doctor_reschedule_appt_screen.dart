import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/local_db_service.dart';

class DoctorRescheduleApptScreen extends StatefulWidget {
  const DoctorRescheduleApptScreen({super.key});

  @override
  State<DoctorRescheduleApptScreen> createState() =>
      _DoctorRescheduleApptScreenState();
}

class _DoctorRescheduleApptScreenState extends State<DoctorRescheduleApptScreen> {
  static const _teal = Color(0xFF3ECFBA);
  static const _bg = Color(0xFFF4F7FA);
  static const _textDark = Color(0xFF1A2E35);
  static const _textGrey = Color(0xFF8A9EAA);

  List<AppointmentRecord> _appointments = [];

  final _dates = ['Today', 'Tomorrow', 'Day after tomorrow'];
  final _slots = ['9:00 - 12:00', '1:00 - 4:00', '4:00 - 6:00', '6:00 - 9:00'];

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    final all = await LocalDbService.getAppointments();
    // For demonstration, assume the logged-in doctor wants to see all,
    // or filter by 'Pending' / 'Confirmed' status.
    final filter = all
        .where((a) =>
            a.status.toLowerCase() != 'cancelled' &&
            a.status.toLowerCase() != 'completed')
        .toList();
    if (mounted) setState(() => _appointments = filter);
  }

  void _showRescheduleSheet(AppointmentRecord appt) {
    String selectedDate = _dates.first;
    String selectedSlot = _slots.first;
    
    // Attempt to pre-select current date/slot if it exists in our options
    if (_dates.contains(appt.date)) selectedDate = appt.date;
    if (_slots.contains(appt.timeSlot)) selectedSlot = appt.timeSlot;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reschedule Appointment',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Patient: ${appt.patientName}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: _textGrey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Date Dropdown
                  const Text(
                    'Select New Date',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _textDark),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedDate,
                        items: _dates
                            .map((d) => DropdownMenuItem(
                                  value: d,
                                  child: Text(d),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setSheetState(() => selectedDate = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Time Dropdown
                  const Text(
                    'Select New Time Slot',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _textDark),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedSlot,
                        items: _slots
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setSheetState(() => selectedSlot = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        final updatedRecord = AppointmentRecord(
                          id: appt.id,
                          doctorName: appt.doctorName,
                          specialty: appt.specialty,
                          date: selectedDate, // New date
                          timeSlot: selectedSlot, // New time
                          patientName: appt.patientName,
                          patientAge: appt.patientAge,
                          gender: appt.gender,
                          problem: appt.problem,
                          status: 'Rescheduled', // Set status to Rescheduled
                          createdAt: appt.createdAt,
                        );

                        await LocalDbService.updateAppointment(updatedRecord);
                        
                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Appointment Rescheduled successfully'),
                              backgroundColor: _teal,
                            ),
                          );
                          _loadAppointments();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _teal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Confirm Reschedule',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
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
          'Reschedule Appointments',
          style: TextStyle(
            color: _textDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: _appointments.isEmpty
          ? const Center(
              child: Text(
                'No upcoming appointments to reschedule.',
                style: TextStyle(color: _textGrey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _appointments.length,
              itemBuilder: (context, index) {
                final appt = _appointments[index];
                final isRescheduled = appt.status == 'Rescheduled';
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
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
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    title: Text(
                      'Patient: ${appt.patientName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: _textDark,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 14, color: _teal),
                              const SizedBox(width: 6),
                              Text('${appt.date} • ${appt.timeSlot}'),
                            ],
                          ),
                          if (isRescheduled)
                             Padding(
                               padding: const EdgeInsets.only(top: 4.0),
                               child: Text(
                                 'Status: Rescheduled',
                                 style: TextStyle(
                                   color: Colors.orange.shade700,
                                   fontWeight: FontWeight.w600,
                                   fontSize: 12
                                 ),
                               ),
                             ),
                        ],
                      ),
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => _showRescheduleSheet(appt),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _teal.withOpacity(0.1),
                        foregroundColor: _teal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Reschedule'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
