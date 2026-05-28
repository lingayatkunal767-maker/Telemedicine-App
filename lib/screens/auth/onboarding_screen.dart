import 'package:flutter/material.dart';
import 'package:flutter_application_1/l10n/app_localizations.dart';
import 'package:flutter_application_1/main.dart' show appLang;
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/screens/auth/login_screen.dart';

// ─── Data model ────────────────────────────────────────────────────────────────
class _SlideData {
  final List<Color> gradient;
  final IconData icon;
  final IconData badge1Icon;
  final String badge1Label;
  final String badge1Sub;
  final IconData badge2Icon;
  final String badge2Label;
  final String badge2Sub;
  final String title;
  final String desc;

  const _SlideData({
    required this.gradient,
    required this.icon,
    required this.badge1Icon,
    required this.badge1Label,
    required this.badge1Sub,
    required this.badge2Icon,
    required this.badge2Label,
    required this.badge2Sub,
    required this.title,
    required this.desc,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Computed slide list based on current language
  List<_SlideData> get _slides {
    final s = tr(appLang.value);
    return [
      _SlideData(
        gradient: const [Color(0xFF43C6AC), Color(0xFF2A9D8F)],
        icon: Icons.medical_services_rounded,
        badge1Icon: Icons.people_alt_rounded,
        badge1Label: '500+',
        badge1Sub: s.navAppointments,
        badge2Icon: Icons.star_rounded,
        badge2Label: '4.9',
        badge2Sub: 'Rating',
        title: s.slide1Title,
        desc: s.slide1Desc,
      ),
      _SlideData(
        gradient: const [Color(0xFF667EEA), Color(0xFF764BA2)],
        icon: Icons.video_call_rounded,
        badge1Icon: Icons.access_time_rounded,
        badge1Label: '24/7',
        badge1Sub: 'Available',
        badge2Icon: Icons.verified_rounded,
        badge2Label: '100%',
        badge2Sub: 'Certified',
        title: s.slide2Title,
        desc: s.slide2Desc,
      ),
      _SlideData(
        gradient: const [Color(0xFFf093fb), Color(0xFFf5576c)],
        icon: Icons.favorite_rounded,
        badge1Icon: Icons.shield_rounded,
        badge1Label: 'Safe',
        badge1Sub: 'Secure',
        badge2Icon: Icons.local_pharmacy_rounded,
        badge2Label: 'Fast',
        badge2Sub: 'Delivery',
        title: s.slide3Title,
        desc: s.slide3Desc,
      ),
    ];
  }

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _animController.forward();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    _animController.reset();
    _animController.forward();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final slides = _slides; // translated for current language
    final slide = slides[_currentPage];
    final s = tr(appLang.value);

    return Scaffold(
      body: Stack(
        children: [
          // ── Animated gradient background (top 62%) ──
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: size.height * 0.62,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: slide.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // ── White area underneath ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: size.height * 0.44,
            child: const ColoredBox(color: Colors.white),
          ),

          // ── Curved white edge ──
          Positioned(
            top: size.height * 0.57,
            left: 0,
            right: 0,
            child: Container(
              height: 50,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(36),
                  topRight: Radius.circular(36),
                ),
              ),
            ),
          ),

          // ── Main column ──
          SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.medical_services_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Upchar Sathi',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: _goToLogin,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            s.skip,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Illustration (swipeable)
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: slides.length,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (ctx, i) => _IllustrationArea(data: slides[i]),
                  ),
                ),

                // White text + controls
                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 8, 26, 0),
                      child: Column(
                        children: [
                          // Step indicator
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: slide.gradient[0].withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Step ${_currentPage + 1} of ${slides.length}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: slide.gradient[0],
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                              height: 1.25,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            slide.desc,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textGrey,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Dots + button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: List.generate(
                                  slides.length,
                                  (i) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 280),
                                    margin: const EdgeInsets.only(right: 6),
                                    width: i == _currentPage ? 22 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: i == _currentPage
                                          ? slide.gradient[0]
                                          : AppColors.dotInactive,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: _nextPage,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  height: 54,
                                  width: _currentPage == slides.length - 1
                                      ? 150
                                      : 54,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: slide.gradient,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(27),
                                    boxShadow: [
                                      BoxShadow(
                                        color: slide.gradient[0].withValues(
                                          alpha: 0.38,
                                        ),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: _currentPage == slides.length - 1
                                        ? Text(
                                            s.getStarted,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 24,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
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
}

// ─── Illustration area ─────────────────────────────────────────────────────────
class _IllustrationArea extends StatelessWidget {
  final _SlideData data;
  const _IllustrationArea({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
          ),
          // Middle ring
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
          ),
          // Inner ring
          Container(
            width: 144,
            height: 144,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
          ),
          // Icon circle
          Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: data.gradient[0].withValues(alpha: 0.22),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(data.icon, size: 56, color: data.gradient[0]),
          ),

          // Badge top-right
          Positioned(
            top: 16,
            right: 8,
            child: _Badge(
              icon: data.badge1Icon,
              label: data.badge1Label,
              sub: data.badge1Sub,
              colors: data.gradient,
            ),
          ),

          // Badge bottom-left
          Positioned(
            bottom: 16,
            left: 8,
            child: _Badge(
              icon: data.badge2Icon,
              label: data.badge2Label,
              sub: data.badge2Sub,
              colors: data.gradient,
            ),
          ),

          // Dot grids
          Positioned(
            top: 24,
            left: 16,
            child: _DotGrid(color: Colors.white.withValues(alpha: 0.45)),
          ),
          Positioned(
            bottom: 24,
            right: 16,
            child: _DotGrid(color: Colors.white.withValues(alpha: 0.45)),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final List<Color> colors;

  const _Badge({
    required this.icon,
    required this.label,
    required this.sub,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: Colors.white),
          ),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                sub,
                style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DotGrid extends StatelessWidget {
  final Color color;
  const _DotGrid({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        physics: const NeverScrollableScrollPhysics(),
        children: List.generate(
          9,
          (_) => DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

// ─── Legacy compat (kept for OnboardingData) ────────────────────────────────
class OnboardingData {
  final String title;
  final String subtitle;
  final String description;
  final IconData iconData;
  final Color bgColor;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.iconData,
    required this.bgColor,
  });
}
