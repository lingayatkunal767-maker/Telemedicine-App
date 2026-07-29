import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_application_1/services/local_db_service.dart';
import 'package:flutter_application_1/services/video_call_service.dart';

import 'package:flutter_application_1/screens/auth/login_screen.dart';
import 'package:flutter_application_1/screens/doctor/doctor_schedule_appointment_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen>
    with SingleTickerProviderStateMixin {
  int _navIndex = 0;
  bool _isOnline = true;
  List<AppointmentRecord> _appointments = [];
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  // ── Doctor profile ────────────────────────────────────────
  String _doctorName = '';
  String _doctorInitials = '';
  String _specialization = 'General Physician';

  // ── Colours ────────────────────────────────────────────────────────────────
  static const _teal = Color(0xFF3ECFBA);
  static const _navy = Color(0xFF1B3A5C);
  static const _bg = Color(0xFFF4F7FA);
  static const _textDark = Color(0xFF1A2E35);
  static const _textGrey = Color(0xFF8A9EAA);
  static const _card = Colors.white;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _loadAppointments();
    _loadDoctorProfile();
  }

  Future<void> _loadDoctorProfile() async {
    if (mounted) {
      setState(() {
        _doctorName = 'Doctor';
        _doctorInitials = 'DR';
        _specialization = 'General Physician';
      });
    }
  }

  Future<void> _loadAppointments() async {
    final list = await LocalDbService.getAppointments();
    if (mounted) setState(() => _appointments = list);
  }

  Future<void> _refreshData() async {
    await _loadAppointments();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: _navy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── Video Consultation ────────────────────────────────────────
  void _startVideoConsultation() async {
    try {
      // For testing: hardcoded meeting ID for patient t@t.com
      const testMeetingId = 'meeting123';
      const testPatientEmail = 't@t.com';
      const testPatientName = 'Test Patient';

      // Show confirmation dialog
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B5FDB).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.video_call_rounded,
                  color: Color(0xFF3B5FDB),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Start Video Call',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Join video consultation with:',
                style: TextStyle(fontSize: 14, color: Color(0xFF1A2E35)),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F7FA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E7EE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.person,
                          size: 18,
                          color: Color(0xFF8A9EAA),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Patient: $testPatientName',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A2E35),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.email,
                          size: 18,
                          color: Color(0xFF8A9EAA),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            testPatientEmail,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF8A9EAA),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.videocam,
                          size: 18,
                          color: Color(0xFF8A9EAA),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Meeting ID: $testMeetingId',
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'monospace',
                              color: Color(0xFF1A2E35),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF8A9EAA)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _startCall(testMeetingId, testPatientEmail, testPatientName);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B5FDB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Join Call',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      _snack('Error: $e');
    }
  }

  void _startCall(
    String callID,
    String patientEmail,
    String patientName,
  ) async {
    try {
      await VideoCallService.startCall(
        context: context,
        callID: callID,
        calleeUserID: patientEmail,
        calleeUserName: patientName,
        isVideoCall: true,
      );
    } catch (e) {
      _snack('Video call error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    return Scaffold(
      backgroundColor: _bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateRecordDialog,
        backgroundColor: _teal,
        icon: const Icon(Icons.note_add_rounded, color: Colors.white),
        label: const Text(
          'Health Record',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: RefreshIndicator(
              color: _teal,
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsRow(),
                    _buildTodaysSchedule(),
                    _buildServicesSection(),
                    _buildNotificationsSection(),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── Dynamic greeting based on time ────────────────────────────────────────
  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning,';
    if (h < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final displayName = _doctorName.isEmpty ? 'Doctor' : _doctorName;
    final initials = _doctorInitials.isEmpty ? 'DR' : _doctorInitials;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5DE8D4), Color(0xFF1EB5A4), Color(0xFF126E66)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        children: [
          // Avatar with initials
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.22),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white60, width: 2),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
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
                  _greeting,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dr. $displayName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _specialization,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, _) => Transform.scale(
                        scale: _isOnline ? _pulse.value : 1.0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _isOnline
                                ? const Color(0xFF82FF82)
                                : Colors.grey.shade400,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    GestureDetector(
                      onTap: () => setState(() => _isOnline = !_isOnline),
                      child: Text(
                        _isOnline
                            ? 'Available · tap to go offline'
                            : 'Offline · tap to go online',
                        style: TextStyle(
                          color: _isOnline
                              ? const Color(0xFFB8FFB8)
                              : Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Notification bell
          GestureDetector(
            onTap: () => _snack('Notifications'),
            child: Stack(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                if (_appointments.isNotEmpty)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF6B6B),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats Row ──────────────────────────────────────────────────────────────
  Widget _buildStatsRow() {
    final todayCount = _appointments.where((a) => a.date == _todayStr()).length;
    final upcomingCount = _appointments
        .where((a) => a.status != 'Completed')
        .length;
    final completedCount = _appointments
        .where((a) => a.status == 'Completed')
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
      child: Row(
        children: [
          _buildStatCard(
            '$todayCount',
            "Today's\nPatients",
            Icons.people_alt_rounded,
            const Color(0xFF3ECFBA),
            const Color(0xFFE8F8F5),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            '$upcomingCount',
            'Upcoming\nAppts.',
            Icons.calendar_month_rounded,
            const Color(0xFF4A90D9),
            const Color(0xFFE8F3FF),
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            '$completedCount',
            'Completed\nSessions',
            Icons.check_circle_outline_rounded,
            const Color(0xFF27AE60),
            const Color(0xFFE8F5E9),
          ),
        ],
      ),
    );
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
  }

  Widget _buildStatCard(
    String value,
    String label,
    IconData icon,
    Color accent,
    Color bg,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accent, size: 18),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: accent,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: _textGrey,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Today's Schedule ───────────────────────────────────────────────────────
  Widget _buildTodaysSchedule() {
    final today = _appointments.where((a) => a.date == _todayStr()).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Schedule",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              if (today.isNotEmpty)
                Text(
                  '${today.length} appt${today.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _teal,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (today.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    size: 36,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No appointments today',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: today
                  .take(3)
                  .map(
                    (apt) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _teal.withOpacity(0.15),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF3ECFBA),
                                    Color(0xFF1B9A8E),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    apt.patientName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                      color: _textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 12,
                                        color: _textGrey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        apt.timeSlot,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: _textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: apt.status == 'Confirmed'
                                    ? const Color(0xFFDDF5E8)
                                    : const Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                apt.status,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: apt.status == 'Confirmed'
                                      ? const Color(0xFF27AE60)
                                      : const Color(0xFFF5A623),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  // ── Our Services ───────────────────────────────────────────────────────────
  Widget _buildServicesSection() {
    final services = [
      _SvcItem(
        Icons.calendar_month_rounded,
        'Schedule\nManagement',
        const Color(0xFFE8F8F5),
        _teal,
        'Manage your schedule and auto-book slots.',
      ),
      _SvcItem(
        Icons.folder_shared_rounded,
        'Patient\nRecords',
        const Color(0xFFE8F3FF),
        const Color(0xFF4A90D9),
        'Access complete patient medical history.',
      ),
      _SvcItem(
        Icons.edit_calendar_rounded,
        'Reschedule\nAppt.',
        const Color(0xFFF3E8FF),
        const Color(0xFF9B59B6),
        'Easily move or cancel appointments.',
      ),
      _SvcItem(
        Icons.note_alt_rounded,
        'Consultation\nNotes',
        const Color(0xFFFFE8F4),
        const Color(0xFFE84393),
        'Record notes for each consultation.',
      ),
      _SvcItem(
        Icons.medication_rounded,
        'New\nPrescription',
        const Color(0xFFE8F5E9),
        const Color(0xFF27AE60),
        'Write and share prescriptions digitally.',
      ),
      _SvcItem(
        Icons.video_call_rounded,
        'Video\nConsultation',
        const Color(0xFFE8F0FF),
        const Color(0xFF3B5FDB),
        'Launch an instant video call with patient.',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Our Services',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemCount: services.length,
            itemBuilder: (_, i) => _buildServiceCard(services[i]),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(_SvcItem item) {
    return GestureDetector(
      onTap: () {
        if (item.label.contains('Video')) {
          _startVideoConsultation();
        } else if (item.label.contains('Schedule')) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DoctorScheduleAppointmentScreen(),
            ),
          );
        } else {
          _snack('${item.label.replaceAll('\n', ' ')} — coming soon');
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: item.iconBg,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(item.icon, size: 24, color: item.iconColor),
            ),
            const SizedBox(height: 8),
            Text(
              item.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: _textDark,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  // ── Notifications Section ──────────────────────────────────────────────────
  Widget _buildNotificationsSection() {
    // Build notifications list: real booked appointments first, then static
    final List<_NotifItem> notifs = [];

    // Inject real booked appointments
    for (final apt in _appointments.take(3)) {
      notifs.add(
        _NotifItem(
          icon: Icons.calendar_today_rounded,
          iconBg: const Color(0xFFE8F8F5),
          iconColor: _teal,
          title: 'New appointment booked',
          subtitle: '${apt.patientName} — ${apt.date} at ${apt.timeSlot}',
          trailing: apt.status,
          trailingColor: apt.status == 'Confirmed'
              ? const Color(0xFF27AE60)
              : const Color(0xFFF5A623),
        ),
      );
    }

    // Static / demo notifications
    notifs.addAll([
      _NotifItem(
        icon: Icons.chat_bubble_outline_rounded,
        iconBg: const Color(0xFFE8F0FF),
        iconColor: const Color(0xFF3B5FDB),
        title: 'Patient message',
        subtitle: 'Ritu Sharma: "Doctor, I have a follow-up question..."',
        trailing: '2m ago',
        trailingColor: _textGrey,
      ),
      _NotifItem(
        icon: Icons.access_time_rounded,
        iconBg: const Color(0xFFFFF3E8),
        iconColor: const Color(0xFFFF9A3C),
        title: 'Availability hours',
        subtitle: 'Your next available slot: Today 4:00 PM – 6:00 PM',
        trailing: 'Today',
        trailingColor: const Color(0xFFFF9A3C),
      ),
    ]);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${notifs.length} new',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _teal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: List.generate(notifs.length, (i) {
                final n = notifs[i];
                return Column(
                  children: [
                    _buildNotifTile(n),
                    if (i < notifs.length - 1)
                      Divider(
                        height: 1,
                        indent: 68,
                        endIndent: 16,
                        color: Colors.grey.withOpacity(0.1),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifTile(_NotifItem n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: n.iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(n.icon, size: 20, color: n.iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  n.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _textGrey,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: n.trailingColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              n.trailing,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: n.trailingColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom navigation ──────────────────────────────────────────────────────
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) {
          setState(() => _navIndex = i);
          if (i == 3) {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                content: const Text('Do you want to sign out?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Color(0xFF8A9EAA)),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          } else if (i != 0) {
            _snack(
              '${['Home', 'Schedule', 'Patients', 'Profile'][i]} — coming soon',
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: _teal,
        unselectedItemColor: _textGrey,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_rounded),
            label: 'Patients',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _showCreateRecordDialog() {
    final patientNameCtrl = TextEditingController();
    final diagnosisCtrl = TextEditingController();
    final prescriptionCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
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
                'Create Health Record',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A2E35),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: patientNameCtrl,
                decoration: InputDecoration(
                  labelText: 'Patient Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: diagnosisCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Diagnosis',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: prescriptionCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Prescription',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (patientNameCtrl.text.isEmpty ||
                        diagnosisCtrl.text.isEmpty) {
                      _snack('Please fill required fields');
                      return;
                    }
                    final record = HealthRecord(
                      doctorName: _doctorName,
                      date: _todayStr(),
                      diagnosis: diagnosisCtrl.text,
                      prescription: prescriptionCtrl.text,
                      patientName: patientNameCtrl.text,
                      createdAt: DateTime.now().toIso8601String(),
                    );
                    await LocalDbService.saveHealthRecord(record);
                    if (mounted) {
                      Navigator.pop(context);
                      _snack('Health record saved successfully');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Record',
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
  }
}

// ── Data models ────────────────────────────────────────────────────────────────
class _SvcItem {
  final IconData icon;
  final String label;
  final Color iconBg;
  final Color iconColor;
  final String tooltip;
  const _SvcItem(
    this.icon,
    this.label,
    this.iconBg,
    this.iconColor,
    this.tooltip,
  );
}

class _NotifItem {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String trailing;
  final Color trailingColor;
  const _NotifItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.trailingColor,
  });
}
