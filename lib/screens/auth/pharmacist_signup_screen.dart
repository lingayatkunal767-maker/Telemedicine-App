import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application_1/screens/auth/login_screen.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';
import 'package:flutter_application_1/main.dart' show appLang;
import 'package:flutter_application_1/services/simple_auth_service.dart';

class PharmacistSignUpScreen extends StatefulWidget {
  const PharmacistSignUpScreen({super.key});

  @override
  State<PharmacistSignUpScreen> createState() => _PharmacistSignUpScreenState();
}

class _PharmacistSignUpScreenState extends State<PharmacistSignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // ── Personal ──────────────────────────────────────────────────
  final _fullNameCtrl = TextEditingController();
  bool _hasProfilePhoto = false;

  // ── Contact & Account ─────────────────────────────────────────
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _emailVerified = false;
  bool _phoneVerified = false;
  bool _otpSent = false;
  final _otpCtrl = TextEditingController();

  // ── License ───────────────────────────────────────────────────
  final _licNumCtrl = TextEditingController();
  final _licAuthorityCtrl = TextEditingController();
  DateTime? _licenseExpiry;
  String? _degree;
  String? _experience;

  // ── Documents ─────────────────────────────────────────────────
  String? _regCertFileName;
  String? _govIdFileName;
  bool get _regCertUploaded => _regCertFileName != null;
  bool get _govIdUploaded => _govIdFileName != null;

  // ── Pharmacy / Business ───────────────────────────────────────
  final _pharmacyNameCtrl = TextEditingController();
  final _pharmacyRegCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  TimeOfDay _workStart = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _workEnd = const TimeOfDay(hour: 21, minute: 0);
  bool? _emergencyAvailable; // true = Yes, false = No

  // ── Constants ─────────────────────────────────────────────────
  static const _teal = Color(0xFF38C9AC);
  static const _darkTeal = Color(0xFF1E8C80);
  static const _navy = Color(0xFF1B3A5C);
  static const _textCol = Color(0xFF1A2E35);
  static const _grey = Color(0xFF8A9EAA);
  static const _inputBg = Color(0xFFF7FAFA);
  static const _border = Color(0xFFDFECEC);

  static const _degrees = ['B.Pharm', 'D.Pharm', 'M.Pharm', 'Pharm.D'];
  static const _experienceOpts = [
    '< 1 year',
    '1-3 years',
    '3-5 years',
    '5-10 years',
    '10-15 years',
    '15+ years',
  ];

  AppStrings get _s => tr(appLang.value);

  // ── Lifecycle ─────────────────────────────────────────────────
  @override
  void dispose() {
    for (final c in [
      _fullNameCtrl,
      _emailCtrl,
      _mobileCtrl,
      _otpCtrl,
      _passwordCtrl,
      _licNumCtrl,
      _licAuthorityCtrl,
      _pharmacyNameCtrl,
      _pharmacyRegCtrl,
      _gstCtrl,
      _addressCtrl,
      _cityCtrl,
      _stateCtrl,
      _pincodeCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────
  Future<void> _pickLicenseExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year + 2),
      firstDate: now,
      lastDate: DateTime(now.year + 30),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _teal,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _licenseExpiry = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _workStart : _workEnd,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _teal,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isStart ? _workStart = picked : _workEnd = picked);
    }
  }

  void _sendOtp() {
    if (_mobileCtrl.text.trim().length < 10) {
      _snack('Enter a valid 10-digit mobile number');
      return;
    }
    setState(() => _otpSent = true);
    _snack('OTP sent to +91 ${_mobileCtrl.text.trim()}');
  }

  void _verifyOtp() {
    if (_otpCtrl.text.trim().length != 6) {
      _snack('Enter the 6-digit OTP');
      return;
    }
    setState(() => _phoneVerified = true);
    _snack('Phone verified');
  }

  void _verifyEmail() {
    if (!_emailCtrl.text.contains('@')) {
      _snack('Enter a valid email first');
      return;
    }
    _snack('Verification link sent to ${_emailCtrl.text.trim()}');
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _emailVerified = true);
        _snack('Email verified');
      }
    });
  }

  Future<void> _pickFile({required bool isRegCert}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withReadStream: false,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.size > 5 * 1024 * 1024) {
          _snack('File size must be less than 5 MB');
          return;
        }
        setState(() {
          if (isRegCert) {
            _regCertFileName = file.name;
          } else {
            _govIdFileName = file.name;
          }
        });
        _snack(
          isRegCert ? 'Registration certificate uploaded' : 'ID proof uploaded',
        );
      }
    } catch (_) {
      _snack('Could not open file picker. Please try again.');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      _snack('Please fill in all required fields');
      return;
    }
    if (_licenseExpiry == null) {
      _snack('Please select license expiry date');
      return;
    }
    if (_degree == null) {
      _snack('Please select your degree');
      return;
    }
    if (_experience == null) {
      _snack('Please select years of experience');
      return;
    }
    if (_emergencyAvailable == null) {
      _snack('Please select emergency availability');
      return;
    }
    setState(() => _isLoading = true);
    try {
      // ── Sign up with backend ──────────────────────────────────────
      // Note: Currently backend doesn't have separate pharmacist details endpoint
      // You may need to extend the backend API to support pharmacist-specific fields
      final result = await SimpleAuthService.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        fullName: _fullNameCtrl.text.trim(),
        mobile: _mobileCtrl.text.trim(),
        role: 'PHARMACIST',
        language: appLang.value,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success'] != true) {
        _snack(result['message'] ?? 'Registration failed');
        return;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _snack('Submission failed: $e');
      return;
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        title: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF34A853),
              size: 28,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _s.applicationSubmitted,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Your pharmacist registration has been submitted.\n\nOur team will verify your credentials within 24-48 hours. You will receive an email once approved.',
          style: TextStyle(
            fontSize: 13.5,
            color: Color(0xFF546E7A),
            height: 1.55,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false,
            ),
            child: Text(
              _s.goToLogin,
              style: const TextStyle(
                color: _teal,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: _darkTeal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F8),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── 1. Personal Information ──────────────────
                    _sectionHeader(_s.personalInfo, Icons.person_rounded),
                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () => setState(() => _hasProfilePhoto = true),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFF0FAFA),
                                border: Border.all(color: _teal, width: 2.5),
                              ),
                              child: _hasProfilePhoto
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 44,
                                      color: _teal,
                                    )
                                  : const Icon(
                                      Icons.add_a_photo_rounded,
                                      size: 32,
                                      color: Color(0xFFB0BEC5),
                                    ),
                            ),
                            Positioned(
                              bottom: 2,
                              right: -2,
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: _teal,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Center(
                      child: Text(
                        'Tap to add profile photo (optional)',
                        style: TextStyle(fontSize: 12, color: _grey),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _label('Full Name (as per license) *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _fullNameCtrl,
                      hint: 'Aarav Singh',
                      icon: Icons.badge_rounded,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),

                    // ── 2. Contact & Account ─────────────────────
                    const SizedBox(height: 26),
                    _sectionHeader(
                      _s.contactAccount,
                      Icons.contact_mail_rounded,
                    ),
                    const SizedBox(height: 16),
                    _label('Email Address *'),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _field(
                            ctrl: _emailCtrl,
                            hint: 'pharmacist@example.com',
                            icon: Icons.email_rounded,
                            keyboard: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
                              if (!v.contains('@')) {
                                return 'Invalid email';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        _actionBtn(
                          label: _emailVerified ? 'Done' : 'Verify',
                          done: _emailVerified,
                          onTap: _verifyEmail,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label('Mobile Number *'),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _field(
                            ctrl: _mobileCtrl,
                            hint: '9876543210',
                            icon: Icons.phone_android_rounded,
                            keyboard: TextInputType.phone,
                            enabled: !_otpSent,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
                              if (v.trim().length < 10) {
                                return 'Invalid number';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        _actionBtn(
                          label: _phoneVerified
                              ? 'Verified'
                              : _otpSent
                              ? 'Resend'
                              : 'Send OTP',
                          done: _phoneVerified,
                          onTap: _phoneVerified ? () {} : _sendOtp,
                        ),
                      ],
                    ),
                    if (_otpSent && !_phoneVerified) ...[
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _field(
                              ctrl: _otpCtrl,
                              hint: 'Enter 6-digit OTP',
                              icon: Icons.pin_rounded,
                              keyboard: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _actionBtn(
                            label: 'Verify OTP',
                            done: false,
                            onTap: _verifyOtp,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 5, left: 2),
                        child: Text(
                          'Check your SMS for the 6-digit code',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: _teal.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _label('Password (min 8 chars + special symbol) *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _passwordCtrl,
                      hint: 'Min 8 chars + symbol',
                      icon: Icons.lock_rounded,
                      obscure: _obscure,
                      suffix: GestureDetector(
                        onTap: () => setState(() => _obscure = !_obscure),
                        child: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color: _grey,
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (v.length < 8) return 'Minimum 8 characters';
                        if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(v)) {
                          return 'Add a special character';
                        }
                        return null;
                      },
                    ),

                    // ── 3. License Details ───────────────────────
                    const SizedBox(height: 26),
                    _sectionHeader('License Details', Icons.verified_rounded),
                    const SizedBox(height: 16),
                    _label('Pharmacy License Number *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _licNumCtrl,
                      hint: 'PH-MH-12345',
                      icon: Icons.numbers_rounded,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    _label('License Issuing Authority *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _licAuthorityCtrl,
                      hint: 'Maharashtra State Pharmacy Council',
                      icon: Icons.account_balance_rounded,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    _label('License Expiry Date *'),
                    const SizedBox(height: 6),
                    _datePicker(
                      value: _licenseExpiry,
                      hint: 'Select license expiry date',
                      icon: Icons.event_rounded,
                      onTap: _pickLicenseExpiry,
                    ),
                    const SizedBox(height: 14),
                    _label('Degree *'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _degrees
                          .map(
                            (d) => _chip(
                              label: d,
                              selected: _degree == d,
                              onTap: () => setState(() => _degree = d),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    _label('Years of Experience *'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _experienceOpts
                          .map(
                            (e) => _chip(
                              label: e,
                              selected: _experience == e,
                              onTap: () => setState(() => _experience = e),
                            ),
                          )
                          .toList(),
                    ),

                    // ── 4. Documents & Verification ──────────────
                    const SizedBox(height: 26),
                    _sectionHeader(
                      'Documents & Verification',
                      Icons.folder_rounded,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _teal.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _teal.withOpacity(0.22)),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 15,
                            color: _darkTeal,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Upload clear copies. Accepted: PDF, JPG, PNG (max 5 MB each).',
                              style: TextStyle(
                                fontSize: 12,
                                color: _darkTeal,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _uploadCard(
                      title: 'Registration Certificate',
                      subtitle: 'Pharmacy registration certificate (optional)',
                      icon: Icons.description_rounded,
                      uploaded: _regCertUploaded,
                      fileName: _regCertFileName,
                      onTap: () => _pickFile(isRegCert: true),
                    ),
                    const SizedBox(height: 10),
                    _uploadCard(
                      title: 'Government ID Proof',
                      subtitle: 'Aadhaar / PAN / Passport (optional)',
                      icon: Icons.credit_card_rounded,
                      uploaded: _govIdUploaded,
                      fileName: _govIdFileName,
                      onTap: () => _pickFile(isRegCert: false),
                    ),
                    const SizedBox(height: 18),
                    _verificationStep(
                      step: 1,
                      label: 'Email Verification',
                      desc: 'Verify your email address',
                      icon: Icons.email_rounded,
                      done: _emailVerified,
                    ),
                    _verificationStep(
                      step: 2,
                      label: 'Phone OTP Verification',
                      desc: 'Verify your mobile number',
                      icon: Icons.phone_android_rounded,
                      done: _phoneVerified,
                    ),
                    _verificationStep(
                      step: 3,
                      label: 'Document Verification',
                      desc: 'License & certificate validation',
                      icon: Icons.description_rounded,
                      done: _regCertUploaded,
                    ),
                    _verificationStep(
                      step: 4,
                      label: 'Admin Approval',
                      desc: 'Manual review before activation',
                      icon: Icons.shield_rounded,
                      done: false,
                      pending: true,
                    ),

                    // ── 5. Pharmacy / Business Details ───────────
                    const SizedBox(height: 26),
                    _sectionHeader(
                      'Pharmacy / Business Details',
                      Icons.local_pharmacy_rounded,
                    ),
                    const SizedBox(height: 16),
                    _label('Pharmacy Name *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _pharmacyNameCtrl,
                      hint: 'Aarav Medical Store',
                      icon: Icons.local_pharmacy_rounded,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    _label('Pharmacy Registration Number *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _pharmacyRegCtrl,
                      hint: 'REG-MH-2024-00123',
                      icon: Icons.app_registration_rounded,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    _label('GST Number (if applicable)'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _gstCtrl,
                      hint: '27ABCDE1234F1Z5',
                      icon: Icons.receipt_long_rounded,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[A-Za-z0-9]'),
                        ),
                        LengthLimitingTextInputFormatter(15),
                        UpperCaseTextFormatter(),
                      ],
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        if (!RegExp(
                          r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
                        ).hasMatch(v.trim())) {
                          return 'Invalid GST number format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    _label('Pharmacy Address *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _addressCtrl,
                      hint: 'Shop No., Street, Locality',
                      icon: Icons.location_on_rounded,
                      maxLines: 2,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('City *'),
                              const SizedBox(height: 6),
                              _field(
                                ctrl: _cityCtrl,
                                hint: 'Mumbai',
                                icon: Icons.location_city_rounded,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('State *'),
                              const SizedBox(height: 6),
                              _field(
                                ctrl: _stateCtrl,
                                hint: 'Maharashtra',
                                icon: Icons.map_rounded,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label('Pincode *'),
                    const SizedBox(height: 6),
                    _field(
                      ctrl: _pincodeCtrl,
                      hint: '400001',
                      icon: Icons.pin_drop_rounded,
                      keyboard: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Required';
                        }
                        if (v.trim().length != 6) {
                          return 'Enter valid 6-digit pincode';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    _label('Working Hours'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'From',
                                style: TextStyle(fontSize: 12, color: _grey),
                              ),
                              const SizedBox(height: 6),
                              _timePicker(
                                time: _workStart,
                                onTap: () => _pickTime(isStart: true),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'To',
                                style: TextStyle(fontSize: 12, color: _grey),
                              ),
                              const SizedBox(height: 6),
                              _timePicker(
                                time: _workEnd,
                                onTap: () => _pickTime(isStart: false),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _label('Emergency Availability *'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _emergencyOption(
                            label: 'Yes',
                            icon: Icons.check_circle_outline_rounded,
                            selected: _emergencyAvailable == true,
                            selectedColor: const Color(0xFF34A853),
                            onTap: () =>
                                setState(() => _emergencyAvailable = true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _emergencyOption(
                            label: 'No',
                            icon: Icons.cancel_outlined,
                            selected: _emergencyAvailable == false,
                            selectedColor: const Color(0xFFE53935),
                            onTap: () =>
                                setState(() => _emergencyAvailable = false),
                          ),
                        ),
                      ],
                    ),

                    // ── Submit ───────────────────────────────────
                    const SizedBox(height: 32),
                    GestureDetector(
                      onTap: _isLoading ? null : _submit,
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_teal, _darkTeal],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: _teal.withOpacity(0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      _s.submitForReview,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        child: RichText(
                          text: const TextSpan(
                            text: 'Already have an account?  ',
                            style: TextStyle(fontSize: 13, color: _grey),
                            children: [
                              TextSpan(
                                text: 'Sign In',
                                style: TextStyle(
                                  color: _teal,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────
  Widget _buildHeader() => Container(
    width: double.infinity,
    padding: EdgeInsets.fromLTRB(
      20,
      MediaQuery.of(context).padding.top + 14,
      20,
      18,
    ),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [_teal, _navy],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _s.pharmacistRegistration,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _s.fillAllSections,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.local_pharmacy_rounded, color: Colors.white, size: 13),
              SizedBox(width: 5),
              Text(
                'Pharma',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ── Reusable widgets ──────────────────────────────────────────
  Widget _sectionHeader(String title, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _teal.withOpacity(0.13),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: _teal),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Divider(color: Color(0xFFDFECEC), thickness: 1.2),
        ),
      ],
    ),
  );

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: _textCol,
    ),
  );

  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    bool obscure = false,
    bool enabled = true,
    Widget? suffix,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
  }) => TextFormField(
    controller: ctrl,
    obscureText: obscure,
    enabled: enabled,
    keyboardType: keyboard,
    maxLines: maxLines,
    validator: validator,
    inputFormatters: inputFormatters,
    style: const TextStyle(fontSize: 13.5, color: _textCol),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB0BEC5), fontSize: 13.5),
      filled: true,
      fillColor: _inputBg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      prefixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Icon(icon, size: 18, color: _teal),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 44),
      suffixIcon: suffix != null
          ? Padding(padding: const EdgeInsets.only(right: 12), child: suffix)
          : null,
      border: _ob(),
      enabledBorder: _ob(),
      focusedBorder: _ob(focused: true),
      errorBorder: _ob(error: true),
      focusedErrorBorder: _ob(error: true, focused: true),
      disabledBorder: _ob(),
    ),
  );

  OutlineInputBorder _ob({bool focused = false, bool error = false}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(
          color: error
              ? const Color(0xFFE57373)
              : focused
              ? _teal
              : _border,
          width: focused ? 1.8 : 1.4,
        ),
      );

  Widget _datePicker({
    required DateTime? value,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: _inputBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _border, width: 1.4),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _teal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value == null ? hint : DateFormat('dd MMM yyyy').format(value),
              style: TextStyle(
                fontSize: 13.5,
                color: value == null ? const Color(0xFFB0BEC5) : _textCol,
              ),
            ),
          ),
          const Icon(Icons.arrow_drop_down_rounded, color: _grey, size: 20),
        ],
      ),
    ),
  );

  Widget _timePicker({required TimeOfDay time, required VoidCallback onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _inputBg,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: _border, width: 1.4),
          ),
          child: Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 18, color: _teal),
              const SizedBox(width: 10),
              Text(
                time.format(context),
                style: const TextStyle(fontSize: 13.5, color: _textCol),
              ),
              const Spacer(),
              const Icon(Icons.arrow_drop_down_rounded, color: _grey, size: 20),
            ],
          ),
        ),
      );

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? _teal : _inputBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? _teal : _border, width: 1.4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          color: selected ? Colors.white : _grey,
          fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
        ),
      ),
    ),
  );

  Widget _actionBtn({
    required String label,
    required bool done,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFE8F8F0) : _teal.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: done ? const Color(0xFF34A853) : _teal,
          width: 1.4,
        ),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: done ? const Color(0xFF34A853) : _teal,
          ),
        ),
      ),
    ),
  );

  Widget _emergencyOption({
    required String label,
    required IconData icon,
    required bool selected,
    required Color selectedColor,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: selected ? selectedColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? selectedColor : _border,
          width: selected ? 2 : 1.4,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: selected ? selectedColor : _grey),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? selectedColor : _grey,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _uploadCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool uploaded,
    required VoidCallback onTap,
    String? fileName,
  }) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: uploaded ? const Color(0xFFE8F8F0) : Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: uploaded ? const Color(0xFF34A853) : _border,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: uploaded
                  ? const Color(0xFF34A853).withOpacity(0.12)
                  : _teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              uploaded ? Icons.check_rounded : icon,
              size: 22,
              color: uploaded ? const Color(0xFF34A853) : _teal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: uploaded ? const Color(0xFF2E7D32) : _textCol,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  uploaded && fileName != null
                      ? fileName
                      : uploaded
                      ? 'Uploaded successfully'
                      : subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: uploaded ? const Color(0xFF2E7D32) : _grey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            uploaded ? Icons.check_circle_rounded : Icons.upload_file_rounded,
            size: 20,
            color: uploaded ? const Color(0xFF34A853) : _grey,
          ),
        ],
      ),
    ),
  );

  Widget _verificationStep({
    required int step,
    required String label,
    required String desc,
    required IconData icon,
    required bool done,
    bool pending = false,
  }) {
    final color = done
        ? const Color(0xFF34A853)
        : pending
        ? const Color(0xFFFBBC05)
        : const Color(0xFFCFD8DC);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              done ? Icons.check_rounded : icon,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _textCol,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 11.5, color: _grey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              done
                  ? 'Done'
                  : pending
                  ? 'Pending'
                  : 'Required',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Forces all typed characters to uppercase (used for GST field).
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
