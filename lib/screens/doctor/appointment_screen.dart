import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/patient/book_appointment_screen.dart';
import 'package:flutter_application_1/screens/patient/patient_profile_screen.dart';
import 'package:flutter_application_1/screens/patient/patient_home_screen.dart';
import 'package:flutter_application_1/screens/patient/ai_symptom_checker_screen.dart';
import 'package:flutter_application_1/services/local_db_service.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  static const _teal = Color(0xFF3ECFBA);
  static const _tealDark = Color(0xFF1B9A8E);
  static const _bg = Color(0xFFF4F7FA);
  static const _textDark = Color(0xFF1A2E35);
  static const _textGrey = Color(0xFF8A9EAA);
  static const _navy = Color(0xFF1B3A5C);

  int _navIndex = 3; // "Consult" tab active
  String _selectedCategory = 'General';
  final _searchController = TextEditingController();

  final _categories = [
    'Orthopedics',
    'General',
    'Gynecologist',
    'Pediatrician',
    'Cardiologist',
    'Dermatology',
  ];

  List<Map<String, dynamic>> _doctors = [];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    final dynamicSchedules = await LocalDbService.getDoctorSchedules();
    
    final mappedSchedules = dynamicSchedules.map((s) {
      return {
        'name': s.doctorName,
        'specialty': s.specialty,
        'slots': '${s.date} ${s.timeSlot}',
        'status': s.patientName != null ? 'Busy' : 'Available',
        'available': s.patientName == null,
        'hospital': '${s.clinicInfo}, ${s.city}',
      };
    }).toList();

    final staticDocs = [
      {
        'name': 'Dr. R. D. Sharma',
        'specialty': 'General Physician',
        'slots': 'Today 10:05 – 11:00',
        'status': 'Available',
        'available': true,
        'hospital': 'Apollo Hospital, Nagpur',
      },
      {
        'name': 'Dr. R. D. Sharma',
        'specialty': 'General Physician',
        'slots': 'Today 9:00 – 11:00',
        'status': 'Available',
        'available': true,
        'hospital': 'Civil Hospital, Nagpur',
      },
      {
        'name': 'Dr. N. F. Dinkar',
        'specialty': 'General Physician',
        'slots': 'Today 6:05 – 11:00',
        'status': 'Available',
        'available': true,
        'hospital': 'NeoNHF Hospital, Nagpur',
      },
      {
        'name': 'Dr. S. F. Chaudhari',
        'specialty': 'General Physician',
        'slots': 'Tomorrow 9:00 – 5:00',
        'status': 'Busy',
        'available': false,
        'hospital': 'Civil Hospital, Nagpur',
      },
    ];

    if (mounted) {
      setState(() {
        _doctors = [...mappedSchedules, ...staticDocs];
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                  const SizedBox(height: 14),
                  _buildCategoryChips(),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      'Available Doctors',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._doctors.map((d) => _buildDoctorCard(d)),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context),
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
      decoration: const BoxDecoration(color: _navy, shape: BoxShape.circle),
      child: const Icon(Icons.person_rounded, color: Colors.white, size: 21),
    );
  }

  // ── Search bar ────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Icon(Icons.search_rounded, color: _textGrey, size: 20),
            ),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: const TextStyle(fontSize: 13.5, color: _textDark),
                decoration: const InputDecoration(
                  hintText: 'Search...',
                  hintStyle: TextStyle(fontSize: 13.5, color: _textGrey),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Category chips ────────────────────────────────────────────
  Widget _buildCategoryChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final active = cat == _selectedCategory;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? _teal : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: active
                        ? _teal.withOpacity(0.3)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: active ? 8 : 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                cat,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : _textDark,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Doctor card ────────────────────────────────────────────────
  Widget _buildDoctorCard(Map<String, dynamic> doc) {
    final available = doc['available'] as bool;
    final statusColor = available
        ? const Color(0xFF27AE60)
        : const Color(0xFFE74C3C);

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4F3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _teal.withOpacity(0.25), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Icon(Icons.person_rounded, size: 36, color: _tealDark),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        doc['name'],
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          doc['status'],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  doc['specialty'],
                  style: const TextStyle(
                    fontSize: 12,
                    color: _textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Slots: ${doc['slots']}',
                  style: const TextStyle(fontSize: 11.5, color: _textGrey),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 13,
                      color: _teal,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        doc['hospital'],
                        style: const TextStyle(fontSize: 11, color: _textGrey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookAppointmentScreen(
                            doctorName: doc['name'],
                            specialty: doc['specialty'],
                            slots: doc['slots'],
                          ),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _teal,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: _teal.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Book',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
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
    );
  }

  // ── Bottom Nav ────────────────────────────────────────────────
  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _navItem(0, Icons.home_rounded, 'Home', context),
              _navItem(1, Icons.psychology_outlined, 'AICheck', context),
              // Centre mic button
              Expanded(
                child: Center(
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4ED8C6), Color(0xFF1B9A8E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _teal.withOpacity(0.4),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
              _navItem(3, Icons.calendar_today_rounded, 'Consult', context),
              _navItem(4, Icons.more_horiz_rounded, 'More', context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData icon,
    String label,
    BuildContext context,
  ) {
    final active = _navIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PatientProfileScreen()),
            );
          } else if (index == 0) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const PatientHomeScreen()),
              (route) => false,
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AiSymptomCheckerScreen()),
            );
          } else {
            setState(() => _navIndex = index);
          }
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: active ? _teal : const Color(0xFFBCC8D0),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? _teal : const Color(0xFFBCC8D0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
