import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';
import 'package:flutter_application_1/services/local_auth.dart';
import 'package:flutter_application_1/main.dart' show appLang;
import 'package:flutter_application_1/services/simple_auth_service.dart';
import 'package:flutter_application_1/screens/auth/doctor_signup_screen.dart';
import 'package:flutter_application_1/screens/auth/pharmacist_signup_screen.dart';
import 'package:flutter_application_1/screens/patient/patient_home_screen.dart';
import 'package:flutter_application_1/screens/doctor/doctor_home_screen.dart';
import 'package:flutter_application_1/screens/common/home_screen.dart';
import 'package:flutter_application_1/screens/auth/login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscure = true;
  String _role = 'Patient';
  bool _isLoading = false;
  DateTime? _dob;
  String _countryCode = '+91';

  static const _roles = ['Pharma', 'Patient', 'Doctor'];
  static const _countryCodes = ['+91', '+1', '+44', '+971', '+61', '+81'];

  static const _teal = Color(0xFF38C9AC);
  static const _navy = Color(0xFF1B3A5C);
  static const _gradTop = Color(0xFF38C9AC);
  static const _gradBot = Color(0xFF1B3A5C);

  // Convenience accessor for current-language strings
  AppStrings get _s => tr(appLang.value);

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  // ── Date picker ────────────────────────────────────────────────
  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: _teal),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  // ── Role shortcuts ───────────────────────────────────────────
  void _handleRegister() {
    if (_role == 'Doctor') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DoctorSignUpScreen()),
      );
      return;
    }
    if (_role == 'Pharma') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PharmacistSignUpScreen()),
      );
      return;
    }
    _signUp();
  }

  // ── Sign Up (Patient only - Doctor/Pharma have separate screens) ───
  void _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your date of birth'),
          backgroundColor: Color(0xFFE57373),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    final displayName =
        '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();

    try {
      final result = await SimpleAuthService.signUp(
        email: email,
        password: password,
        fullName: displayName,
        mobile: '$_countryCode ${_mobileCtrl.text.trim()}',
        role: _role.toUpperCase(),
        dateOfBirth: _dob?.toIso8601String(),
        language: appLang.value,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        // Cache locally
        await LocalAuth.register(
          email: email,
          password: password,
          role: _role,
          displayName: displayName,
        );

        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => _role == 'Patient'
                ? const PatientHomeScreen()
                : _role == 'Doctor'
                ? const DoctorHomeScreen()
                : HomeScreen(role: _role),
          ),
          (route) => false,
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Sign-up failed'),
            backgroundColor: const Color(0xFFE57373),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sign-up error: $e'),
          backgroundColor: const Color(0xFFE57373),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Build ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenH,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_gradTop, _gradBot],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: Column(
                children: [
                  const SizedBox(height: 26),
                  const Text(
                    'Upchar Sathi',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _s.tagline,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: _buildForm(),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: '${_s.alreadyHaveAccount}  ',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                        children: [
                          TextSpan(
                            text: _s.loginNow,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Registration form ──────────────────────────────────────────
  Widget _buildForm() {
    final dobText = _dob == null
        ? null
        : '${_dob!.day.toString().padLeft(2, '0')}/'
              '${_dob!.month.toString().padLeft(2, '0')}/'
              '${_dob!.year}';

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              _s.signUp,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _navy,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              _s.createAccount,
              style: const TextStyle(fontSize: 12, color: Color(0xFF8A97A5)),
            ),
          ),
          const SizedBox(height: 20),

          // Name row
          Row(
            children: [
              Expanded(
                child: _SignupField(
                  controller: _firstNameCtrl,
                  hint: _s.firstName,
                  icon: Icons.person_outline,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SignupField(
                  controller: _lastNameCtrl,
                  hint: _s.lastName,
                  icon: Icons.person_outline,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Date of birth
          GestureDetector(
            onTap: _pickDob,
            child: AbsorbPointer(
              child: _SignupField(
                readOnly: true,
                controller: TextEditingController(text: dobText ?? ''),
                hint: 'Date of Birth',
                icon: Icons.calendar_today_outlined,
                validator: (_) => null,
                customHintStyle: dobText != null
                    ? const TextStyle(color: _navy, fontSize: 14)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Mobile number with country code
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FBFC),
                  border: Border.all(color: const Color(0xFFD8E6EC)),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _countryCode,
                    items: _countryCodes
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c,
                              style: const TextStyle(
                                fontSize: 13,
                                color: _navy,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _countryCode = v!),
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      size: 18,
                      color: Color(0xFF8A97A5),
                    ),
                    style: const TextStyle(color: _navy, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _mobileCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  style: const TextStyle(color: _navy, fontSize: 14),
                  decoration: _fieldDecoration(
                    hint: _s.mobile,
                    icon: Icons.phone_outlined,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (v.trim().length < 7) return 'Enter valid number';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Email
          _SignupField(
            controller: _emailCtrl,
            hint: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Required';
              final emailRegex = RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$');
              if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Password
          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscure,
            style: const TextStyle(color: _navy, fontSize: 14),
            decoration: _fieldDecoration(
              hint: 'Password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 18,
                  color: const Color(0xFF8A97A5),
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Required';
              if (v.length < 6) return 'Min 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 18),

          // Role selector
          Text(
            _s.selectRole,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _navy,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: _roles.map((role) {
              final selected = _role == role;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (role == 'Doctor') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DoctorSignUpScreen(),
                        ),
                      );
                      return;
                    }
                    if (role == 'Pharma') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PharmacistSignUpScreen(),
                        ),
                      );
                      return;
                    }
                    setState(() => _role = role);
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<String>(
                        value: role,
                        groupValue: _role,
                        onChanged: (v) {
                          if (v == 'Doctor') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DoctorSignUpScreen(),
                              ),
                            );
                            return;
                          }
                          if (v == 'Pharma') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PharmacistSignUpScreen(),
                              ),
                            );
                            return;
                          }
                          setState(() => _role = v!);
                        },
                        activeColor: _teal,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      Text(
                        role,
                        style: TextStyle(
                          fontSize: 12,
                          color: selected ? _teal : const Color(0xFF8A97A5),
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (_role == 'Doctor') ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF38C9AC).withOpacity(0.09),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF38C9AC).withOpacity(0.35),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: Color(0xFF38C9AC),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Doctor registration requires medical credentials & admin verification.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF1E8C80),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),

          // Register button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: _role == 'Doctor'
                    ? const Color(0xFF38C9AC)
                    : _navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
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
                        if (_role == 'Doctor') ...[
                          const Icon(Icons.medical_services_rounded, size: 18),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          _role == 'Doctor'
                              ? 'Continue as Doctor'
                              : _s.register,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Field decoration helper ────────────────────────────────────
  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF8A97A5), fontSize: 14),
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFF8A97A5)),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF7FBFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD8E6EC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD8E6EC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _teal, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE57373)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE57373), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

// ── Reusable field widget ──────────────────────────────────────────
class _SignupField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;
  final bool readOnly;
  final TextStyle? customHintStyle;
  final TextInputType? keyboardType;

  const _SignupField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.validator,
    this.readOnly = false,
    this.customHintStyle,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      style: const TextStyle(color: Color(0xFF1B3A5C), fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            customHintStyle ??
            const TextStyle(color: Color(0xFF8A97A5), fontSize: 14),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF8A97A5)),
        filled: true,
        fillColor: const Color(0xFFF7FBFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD8E6EC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD8E6EC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF38C9AC), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      validator: validator,
    );
  }
}
