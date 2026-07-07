import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';
import 'package:flutter_application_1/main.dart' show appLang;
import 'package:flutter_application_1/screens/auth/login_screen.dart';

// ─── Language Option Model ─────────────────────────────────────────────────────
class _LangOption {
  final String
  code; // matches AppLocalizations key ('English'/'Hindi'/'Marathi')
  final String nativeName; // name in its own script
  final String englishName;
  final List<Color> gradient;
  final String sampleText; // a short phrase in that language

  const _LangOption({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.gradient,
    required this.sampleText,
  });
}

const _languages = [
  _LangOption(
    code: 'English',
    nativeName: 'English',
    englishName: 'English',
    gradient: [Color(0xFF43C6AC), Color(0xFF2A9D8F)],
    sampleText: 'Your health, our priority',
  ),
  _LangOption(
    code: 'Hindi',
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
    gradient: [Color(0xFFFF8A65), Color(0xFFF4511E)],
    sampleText: 'आपका स्वास्थ्य, हमारी ज़िम्मेदारी',
  ),
  _LangOption(
    code: 'Marathi',
    nativeName: 'मराठी',
    englishName: 'Marathi',
    gradient: [Color(0xFF667EEA), Color(0xFF764BA2)],
    sampleText: 'तुमचे आरोग्य, आमची जबाबदारी',
  ),
];

// ─── Screen ───────────────────────────────────────────────────────────────────
class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with SingleTickerProviderStateMixin {
  String _selected = appLang.value;
  late AnimationController _btnAnim;
  late Animation<double> _btnScale;

  @override
  void initState() {
    super.initState();
    _btnAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _btnScale = Tween<double>(
      begin: 1,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _btnAnim, curve: Curves.easeInOut));
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _btnAnim.dispose();
    super.dispose();
  }

  void _select(String code) {
    setState(() => _selected = code);
    appLang.value = code; // update global notifier → rebuilds whole app
  }

  void _continue() {
    appLang.value = _selected;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = tr(_selected);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Gradient background ──────────────────────────────────
          Container(
            height: size.height * 0.52,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2A9D8F), Color(0xFF1B3A5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // ── White bottom sheet ───────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: size.height * 0.54,
            child: const ColoredBox(color: Colors.white),
          ),
          // ── Curved edge ──────────────────────────────────────────
          Positioned(
            top: size.height * 0.47,
            left: 0,
            right: 0,
            child: Container(
              height: 48,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(36),
                  topRight: Radius.circular(36),
                ),
              ),
            ),
          ),

          // ── Content ──────────────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
              
                // App bar area
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Upchar Sathi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Headline
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      // Language icon pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.translate_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              s.selectLanguage,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.chooseLanguage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.chooseLanguageSub,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // ── Language cards ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: _languages.map((lang) {
                      final isSelected = _selected == lang.code;
                      return GestureDetector(
                        onTap: () => _select(lang.code),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: lang.gradient,
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  )
                                : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : const Color(0xFFE2EAF0),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? lang.gradient[0].withValues(alpha: 0.32)
                                    : Colors.black.withValues(alpha: 0.04),
                                blurRadius: isSelected ? 18 : 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Names
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.nativeName,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF1A2E35),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      lang.sampleText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isSelected
                                            ? Colors.white.withValues(
                                                alpha: 0.8,
                                              )
                                            : const Color(0xFF8A9EAA),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Check icon
                              AnimatedOpacity(
                                opacity: isSelected ? 1 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 28),

                // ── Continue button ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTapDown: (_) => _btnAnim.forward(),
                    onTapUp: (_) {
                      _btnAnim.reverse();
                      _continue();
                    },
                    onTapCancel: () => _btnAnim.reverse(),
                    child: ScaleTransition(
                      scale: _btnScale,
                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _languages
                                .firstWhere((l) => l.code == _selected)
                                .gradient,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: _languages
                                  .firstWhere((l) => l.code == _selected)
                                  .gradient[0]
                                  .withValues(alpha: 0.38),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            s.continueBtn,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}
