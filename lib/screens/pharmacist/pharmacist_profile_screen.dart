import 'package:flutter/material.dart';

class PharmacistProfileScreen extends StatefulWidget {
  const PharmacistProfileScreen({super.key});

  @override
  State<PharmacistProfileScreen> createState() => _PharmacistProfileScreenState();
}

class _PharmacistProfileScreenState extends State<PharmacistProfileScreen> {
  static const _teal = Color(0xFF38C9AC);
  static const _bg = Color(0xFFF4F7FA);
  static const _textDark = Color(0xFF1A2E35);
  static const _navy = Color(0xFF023B56);

  // Controllers
  final _ownerController = TextEditingController(text: 'Ramesh Kumar');
  final _pharmacyController = TextEditingController(text: 'City Care Pharmacy');
  final _licenseController = TextEditingController(text: 'DL-8472948-AB');
  final _locationController = TextEditingController(text: '12 Health Ave, Block B');
  final _mobileController = TextEditingController(text: '+91 98765 43210');

  // Toggles
  bool _onlineDelivery = true;
  bool _open247 = false;
  bool _onlineCash = true;

  // Settings
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'English';

  void _updateProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile Updated Successfully!'),
        backgroundColor: const Color(0xFF157A70),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _ownerController.dispose();
    _pharmacyController.dispose();
    _licenseController.dispose();
    _locationController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Basic Details'),
                  const SizedBox(height: 16),
                  _buildTextField('Owner/Manager Name', _ownerController),
                  _buildTextField('Pharmacy Name', _pharmacyController),
                  _buildTextField('License Number', _licenseController),
                  _buildTextField('Location / Address', _locationController),
                  _buildTextField('Contact Info (Mobile)', _mobileController),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Service Preferences'),
                  const SizedBox(height: 16),
                  _buildRadioRow('Online Delivery', _onlineDelivery, (val) => setState(() => _onlineDelivery = val!)),
                  _buildRadioRow('24/7 Service', _open247, (val) => setState(() => _open247 = val!)),
                  _buildRadioRow('Accepts Online Payment', _onlineCash, (val) => setState(() => _onlineCash = val!)),

                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: _navy.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                      ),
                      child: const Text(
                        'Update',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),
                  _buildSectionTitle('App Settings'),
                  const SizedBox(height: 16),
                  _buildSettingsRow(
                    'Notification',
                    Icons.notifications_none_rounded,
                    Switch(
                      value: _notificationsEnabled,
                      onChanged: (val) => setState(() => _notificationsEnabled = val),
                      activeColor: _teal,
                      activeTrackColor: _teal.withOpacity(0.3),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingsRow(
                    'Languages',
                    Icons.language_rounded,
                    DropdownButton<String>(
                      value: _selectedLanguage,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: _teal),
                      underline: const SizedBox(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _teal,
                      ),
                      items: ['English', 'Hindi', 'Marathi']
                          .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedLanguage = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, top + 12, 24, 20),
      decoration: BoxDecoration(
        color: _bg,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: _teal),
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Pharmacy Profile',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _teal,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: _navy,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _navy.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: _textDark,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: controller,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioRow(String label, bool value, ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
            ),
          ),
          Row(
            children: [
              Radio<bool>(
                value: true,
                groupValue: value,
                onChanged: onChanged,
                activeColor: _navy,
                visualDensity: const VisualDensity(horizontal: -4),
              ),
              const Text('Yes', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(width: 16),
              Radio<bool>(
                value: false,
                groupValue: value,
                onChanged: onChanged,
                activeColor: _navy,
                visualDensity: const VisualDensity(horizontal: -4),
              ),
              const Text('No', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsRow(String label, IconData icon, Widget trailing) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: _textDark, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
