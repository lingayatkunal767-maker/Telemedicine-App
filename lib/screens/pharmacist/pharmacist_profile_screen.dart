import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/pharmacist_preference_store.dart';

class PharmacistProfileScreen extends StatefulWidget {
  const PharmacistProfileScreen({super.key, this.onPreferenceChanged});

  final VoidCallback? onPreferenceChanged;

  @override
  State<PharmacistProfileScreen> createState() =>
      _PharmacistProfileScreenState();
}

class _PharmacistProfileScreenState extends State<PharmacistProfileScreen> {
  // ── colours ──────────────────────────────────────────────────────
  static const _teal = Color(0xFF38C9AC);
  static const _bg = Color(0xFFF4F7FA);
  static const _textDark = Color(0xFF1A2E35);
  static const _navy = Color(0xFF023B56);

  final _formKey = GlobalKey<FormState>();

  // ── text controllers — empty by default (no pre-filled data) ─────
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _pharmacyCtrl;
  late final TextEditingController _licenseCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _mobileCtrl;

  // ── preferences ───────────────────────────────────────────────────
  late bool _onlineDelivery;
  late bool _open247;
  late bool _onlineCash;
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'English';

  // ── image ─────────────────────────────────────────────────────────
  String? _imagePath; // local file path

  @override
  void initState() {
    super.initState();
    final store = PharmacistPreferenceStore.instance;

    // Restore whatever the store holds (empty strings until first save)
    _ownerCtrl = TextEditingController(text: store.ownerName);
    _pharmacyCtrl = TextEditingController(text: store.pharmacyName);
    _licenseCtrl = TextEditingController(text: store.license);
    _locationCtrl = TextEditingController(text: store.location);
    _mobileCtrl = TextEditingController(text: store.mobile);

    _onlineDelivery = store.onlineDelivery;
    _open247 = store.open247;
    _onlineCash = store.onlineCash;
    _imagePath = store.profileImagePath;
  }

  @override
  void dispose() {
    _ownerCtrl.dispose();
    _pharmacyCtrl.dispose();
    _licenseCtrl.dispose();
    _locationCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  // ── image picker ──────────────────────────────────────────────────
  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      setState(() => _imagePath = result.files.single.path);
    }
  }

  // ── save & navigate home ──────────────────────────────────────────
  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final store = PharmacistPreferenceStore.instance;
    store.ownerName = _ownerCtrl.text.trim();
    store.pharmacyName = _pharmacyCtrl.text.trim();
    store.license = _licenseCtrl.text.trim();
    store.location = _locationCtrl.text.trim();
    store.mobile = _mobileCtrl.text.trim();
    store.onlineDelivery = _onlineDelivery;
    store.open247 = _open247;
    store.onlineCash = _onlineCash;
    store.profileImagePath = _imagePath;
    store.profileSaved = true;

    widget.onPreferenceChanged?.call();

    if (!mounted) return;

    // Success snack then pop back to home
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text('Profile saved!',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        backgroundColor: const Color(0xFF157A70),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 1),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.of(context).pop();
  }

  // ── live delivery preference update ──────────────────────────────
  void _onDeliveryChanged(bool? val) {
    if (val == null) return;
    setState(() => _onlineDelivery = val);
    PharmacistPreferenceStore.instance.onlineDelivery = val;
    widget.onPreferenceChanged?.call();
  }

  // ── build ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildGradientHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile image picker — overlaps the gradient
                    _buildProfileImagePicker(),
                    const SizedBox(height: 28),

                    _sectionTitle('Basic Details'),
                    const SizedBox(height: 14),
                    _field('Owner / Manager Name', Icons.person_outline_rounded,
                        _ownerCtrl, 'Enter your name'),
                    _field('Pharmacy Name', Icons.local_pharmacy_outlined,
                        _pharmacyCtrl, 'Enter pharmacy name'),
                    _field('License Number', Icons.badge_outlined,
                        _licenseCtrl, 'e.g. DL-8472948-AB'),
                    _field('Location / Address',
                        Icons.location_on_outlined, _locationCtrl,
                        'Enter full address'),
                    _field('Mobile Number', Icons.phone_outlined,
                        _mobileCtrl, '+91 XXXXX XXXXX',
                        keyboardType: TextInputType.phone),

                    const SizedBox(height: 28),
                    _sectionTitle('Service Preferences'),
                    const SizedBox(height: 14),
                    _buildPrefsCard(),

                    const SizedBox(height: 28),
                    _sectionTitle('App Settings'),
                    const SizedBox(height: 14),
                    _buildSettingsCard(),

                    const SizedBox(height: 36),
                    _buildSaveButton(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Gradient header ───────────────────────────────────────────────
  Widget _buildGradientHeader() {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      height: top + 110,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4ED8C6), Color(0xFF1EB5A4), Color(0xFF157A70)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33157A70),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, top + 14, 20, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 17, color: Colors.white),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pharmacy Profile',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Complete your profile',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Profile image picker (overlaps header) ────────────────────────
  Widget _buildProfileImagePicker() {
    return Center(
      child: Transform.translate(
        offset: const Offset(0, -1),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  // Avatar circle
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF157A70).withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: _imagePath != null
                          ? Image.file(
                              File(_imagePath!),
                              fit: BoxFit.cover,
                              width: 110,
                              height: 110,
                            )
                          : Container(
                              color: const Color(0xFFEBF5F4),
                              child: const Icon(
                                Icons.local_pharmacy_rounded,
                                size: 52,
                                color: _teal,
                              ),
                            ),
                    ),
                  ),
                  // Camera badge
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _navy,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withOpacity(0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.camera_alt_rounded,
                          size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _imagePath != null
                  ? 'Tap to change photo'
                  : 'Upload pharmacy / profile photo',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section title ─────────────────────────────────────────────────
  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: _teal,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: _textDark,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  // ── Text field with validation ────────────────────────────────────
  Widget _field(
    String label,
    IconData icon,
    TextEditingController ctrl,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            controller: ctrl,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textDark,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required' : null,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: Icon(icon, color: _teal, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                    color: Colors.grey.shade100, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _teal, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                    color: Colors.red, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                    color: Colors.red, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Preferences card ──────────────────────────────────────────────
  Widget _buildPrefsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _prefRow(
            'Online Delivery',
            Icons.delivery_dining_rounded,
            _onlineDelivery,
            _onDeliveryChanged,
          ),
          _divider(),
          _prefRow(
            '24/7 Service',
            Icons.access_time_rounded,
            _open247,
            (val) => setState(() => _open247 = val!),
          ),
          _divider(),
          _prefRow(
            'Online Payment',
            Icons.payment_rounded,
            _onlineCash,
            (val) => setState(() => _onlineCash = val!),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      Divider(color: Colors.grey.shade100, height: 1, indent: 20);

  Widget _prefRow(String label, IconData icon, bool value,
      ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _teal, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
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
            mainAxisSize: MainAxisSize.min,
            children: [
              _radioBtn('Yes', true, value, onChanged),
              const SizedBox(width: 4),
              _radioBtn('No', false, value, onChanged),
            ],
          ),
        ],
      ),
    );
  }

  Widget _radioBtn(String label, bool option, bool groupVal,
      ValueChanged<bool?> onChanged) {
    final selected = groupVal == option;
    return GestureDetector(
      onTap: () => onChanged(option),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? _navy : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : Colors.grey.shade500,
          ),
        ),
      ),
    );
  }

  // ── App settings card ─────────────────────────────────────────────
  Widget _buildSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.notifications_none_rounded,
                      color: Color(0xFFFF9800), size: 18),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                ),
                Switch(
                  value: _notificationsEnabled,
                  onChanged: (v) =>
                      setState(() => _notificationsEnabled = v),
                  activeColor: _teal,
                  activeTrackColor: _teal.withOpacity(0.3),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),
          _divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.language_rounded,
                      color: Color(0xFF2D8CFF), size: 18),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Language',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                ),
                DropdownButton<String>(
                  value: _selectedLanguage,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: _teal),
                  underline: const SizedBox(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _teal,
                  ),
                  items: ['English', 'Hindi', 'Marathi']
                      .map((l) =>
                          DropdownMenuItem(value: l, child: Text(l)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedLanguage = v);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Save button ───────────────────────────────────────────────────
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _saveProfile,
        icon: const Icon(Icons.save_rounded, size: 20),
        label: const Text(
          'Save & Go to Home',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _navy,
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: _navy.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
