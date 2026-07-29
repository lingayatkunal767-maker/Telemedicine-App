import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PharmacyDashboardScreen extends StatelessWidget {
  const PharmacyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBF0F3),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                _buildSearchAndMap(),
                const SizedBox(height: 10),
                _buildAvailablePharmacies(),
                // Extra space for bottom nav
                const SizedBox(height: 80),
              ],
            ),
            _buildCustomBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFF171717),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Pharmacy',
                  style: GoogleFonts.nunito(
                    color: const Color(0xFF383F47),
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check quickly Medicine availabilty',
                  style: GoogleFonts.nunito(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 1.5),
            ),
            child: const Icon(Icons.notifications_none, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndMap() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          // Search Bar
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(46),
            ),
            child: Row(
              children: [
                const SizedBox(width: 20),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'search by medicine name or upload prescription',
                      hintStyle: GoogleFonts.leagueSpartan(
                        color: const Color(0xFF383F47),
                        fontSize: 13.5,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  child: const Icon(Icons.camera_alt_outlined, color: Color(0xFF023B56)),
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Map Placeholder
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(15.5),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Placeholder map text
                Text(
                  'Map showing nearby district',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
                // Pin 1
                Positioned(
                  top: 40,
                  left: 60,
                  child: _buildMapPin(),
                ),
                // Pin 2
                Positioned(
                  top: 90,
                  right: 40,
                  child: _buildMapPin(),
                ),
                // Pin 3
                Positioned(
                  bottom: 30,
                  left: 140,
                  child: _buildMapPin(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Available At',
            style: GoogleFonts.leagueSpartan(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPin() {
    return Container(
      width: 26,
      height: 34.5,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF33E4DB), Color(0xFF00BBD3)],
        ),
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: CircleAvatar(
          radius: 4,
          backgroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildAvailablePharmacies() {
    return Expanded(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _buildPharmacyCard(
            name: 'Pure Health Pharmacy',
            address: 'New Durga road , Nabha',
            time: 'Opens at : 9am to 7pm',
            phone: '+91 99994567838',
            isAvailable: true,
          ),
          const SizedBox(height: 15),
          _buildPharmacyCard(
            name: 'Care Pharmacy',
            address: 'Madhav pura , Nabha',
            time: 'Opens at : 9am to 7pm',
            phone: '+91 9642567789',
            isAvailable: true,
          ),
          const SizedBox(height: 15),
          // Additional Pharmacy as requested by user
          _buildPharmacyCard(
            name: 'Wellness Pharma',
            address: 'Nearby District Center',
            time: 'Opens at : 8am to 10pm',
            phone: '+91 9876543210',
            isAvailable: true,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPharmacyCard({
    required String name,
    required String address,
    required String time,
    required String phone,
    required bool isAvailable,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: GoogleFonts.nunito(
                    color: const Color(0xFF383F47),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF00A30B), Color(0xFF003D04)],
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Available',
                    style: GoogleFonts.nunito(
                      color: Colors.black,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on, size: 20, color: Color(0xFF1D1B20)),
              const SizedBox(width: 8),
              Text(
                address,
                style: GoogleFonts.leagueSpartan(
                  color: const Color(0xFF383F47),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  time,
                  style: GoogleFonts.nunito(
                    color: const Color(0xFF023B56),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  phone,
                  style: GoogleFonts.nunito(
                    color: const Color(0xFF459AC2),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomBottomNav() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFF023B56),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem('Doctors', isActive: false),
                _buildNavItem('Pharmacy', isActive: true),
                const SizedBox(width: 60), // Space for floating button
                _buildNavItem('record', isActive: false),
                _buildNavItem('More', isActive: false),
              ],
            ),
          ),
          Positioned(
            top: -20,
            child: Transform.rotate(
              angle: 45 * 3.1415927 / 180,
              child: Container(
                width: 54,
                height: 53,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF39E8DB), Color(0xFF05BFD4)],
                  ),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Transform.rotate(
                  angle: -45 * 3.1415927 / 180,
                  child: const Center(
                    child: Icon(
                      Icons.mic,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String title, {required bool isActive}) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isActive
            ? [const Color(0xFF39E8DB), const Color(0xFF05BFD4)]
            : [Colors.white70, Colors.white70],
      ).createShader(bounds),
      child: Text(
        title,
        style: GoogleFonts.leagueSpartan(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
