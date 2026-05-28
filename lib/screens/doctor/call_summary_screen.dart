import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/services/sarvam_service.dart';
import 'package:flutter_application_1/screens/call/ai_call/ai_call_screen.dart';

class CallSummaryScreen extends StatefulWidget {
  final int callDurationSecs;
  final String language;
  final List<Map<String, String>> messages;
  final Map<String, dynamic>? summaryData;

  const CallSummaryScreen({
    super.key,
    required this.callDurationSecs,
    required this.language,
    required this.messages,
    this.summaryData,
  });

  @override
  State<CallSummaryScreen> createState() => _CallSummaryScreenState();
}

class _CallSummaryScreenState extends State<CallSummaryScreen>
    with SingleTickerProviderStateMixin {
  bool _showFullTranscript = false;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  static const _bg = Color(0xFFFFFFFF);
  static const _surface = Color(0xFFF5F7FA);
  static const _teal = Color(0xFF00C4A1);
  static const _textDark = Color(0xFF0A0A0A);
  static const _textSub = Color(0xFF6E6E73);
  static const _orange = Color(0xFFFF6B35);
  static const _red = Color(0xFFFF3B30);
  static const _yellow = Color(0xFFFFCC00);

  String get _durationStr {
    final m = widget.callDurationSecs ~/ 60;
    final s = widget.callDurationSecs % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  String get _langName =>
      SarvamService.languageNames[widget.language] ?? widget.language;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    final complaint = widget.summaryData?['chief_complaint'] as String? ?? '';
    final severity = widget.summaryData?['severity'] as String? ?? '';
    final advice = widget.summaryData?['advice'] as String? ?? '';
    final remedies =
        (widget.summaryData?['home_remedies'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final referToDoctor =
        widget.summaryData?['refer_to_doctor'] as bool? ?? false;

    return Scaffold(
      backgroundColor: _bg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildHeroSliver(complaint, severity, referToDoctor),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (referToDoctor) _buildUrgentBanner(),
                  if (advice.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    _buildSectionLabel('DIAGNOSIS INSIGHT'),
                    const SizedBox(height: 14),
                    _buildAdviceCard(advice),
                  ],
                  if (remedies.isNotEmpty) ...[
                    const SizedBox(height: 36),
                    _buildSectionLabel('WHAT TO DO NOW'),
                    const SizedBox(height: 6),
                    const Text(
                      'Follow these remedies at home',
                      style: TextStyle(color: _textSub, fontSize: 15),
                    ),
                    const SizedBox(height: 18),
                    ...remedies.asMap().entries.map(
                      (e) => _buildRemedyCard(e.value, e.key),
                    ),
                  ],
                  if (remedies.isEmpty && widget.summaryData == null) ...[
                    const SizedBox(height: 32),
                    _buildNoSummaryCard(),
                  ],
                  const SizedBox(height: 36),
                  _buildMetaRow(),
                  const SizedBox(height: 36),
                  _buildTranscriptSection(),
                  const SizedBox(height: 36),
                  _buildDisclaimerCard(),
                  const SizedBox(height: 40),
                  _buildActions(context),
                  const SizedBox(height: 20),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Hero ─────────────────────────────────────────────────────────────────────
  Widget _buildHeroSliver(String complaint, String severity, bool urgent) {
    final Color accent = urgent
        ? _red
        : severity == 'severe'
        ? _red
        : severity == 'moderate'
        ? _orange
        : _teal;

    return SliverToBoxAdapter(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [accent, accent.withOpacity(0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Consultation\nComplete',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -1.0,
                  ),
                ),
                if (complaint.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      complaint.length > 60
                          ? '${complaint.substring(0, 60)}...'
                          : complaint,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                if (severity.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        severity == 'severe'
                            ? Icons.warning_rounded
                            : severity == 'moderate'
                            ? Icons.info_rounded
                            : Icons.check_circle_rounded,
                        color: Colors.white.withOpacity(0.85),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${severity[0].toUpperCase()}${severity.substring(1)} severity',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Section Label ────────────────────────────────────────────────────────────
  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: _textSub,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }

  // ── Urgent Banner ────────────────────────────────────────────────────────────
  Widget _buildUrgentBanner() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F0),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _red.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_hospital_rounded,
                color: _red,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Doctor Visit Recommended',
                    style: TextStyle(
                      color: _red,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Your symptoms need professional medical attention. Please visit a clinic or PHC soon.',
                    style: TextStyle(
                      color: Color(0xFF9B1C1C),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Advice Card ──────────────────────────────────────────────────────────────
  Widget _buildAdviceCard(String advice) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _teal.withOpacity(0.06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _teal.withOpacity(0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _teal.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.lightbulb_rounded, color: _teal, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              advice,
              style: const TextStyle(
                color: _textDark,
                fontSize: 15,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Remedy Cards ─────────────────────────────────────────────────────────────
  static const _remedyEmojis = [
    '🌿',
    '💧',
    '🍵',
    '🧄',
    '🍋',
    '🌶️',
    '🧂',
    '🍯',
    '🫚',
    '🌾',
  ];
  static const _remedyColors = [
    Color(0xFF34C759),
    Color(0xFF007AFF),
    Color(0xFFFF9500),
    Color(0xFFAF52DE),
    Color(0xFFFF2D55),
    Color(0xFFFF3B30),
    Color(0xFF5AC8FA),
    Color(0xFFFFCC00),
    Color(0xFF00C4A1),
    Color(0xFFFF6B35),
  ];

  Widget _buildRemedyCard(String remedy, int index) {
    final color = _remedyColors[index % _remedyColors.length];
    final emoji = _remedyEmojis[index % _remedyEmojis.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'REMEDY ${index + 1}',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    remedy,
                    style: const TextStyle(
                      color: _textDark,
                      fontSize: 15,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── No Summary ───────────────────────────────────────────────────────────────
  Widget _buildNoSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text('💬', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 14),
          const Text(
            'No summary generated',
            style: TextStyle(
              color: _textDark,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'The call ended before a full health summary could be created. Try a new consultation.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textSub, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ── Meta Row ─────────────────────────────────────────────────────────────────
  Widget _buildMetaRow() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _metaTile(Icons.timer_rounded, 'Duration', _durationStr),
          _metaTile(Icons.language_rounded, 'Language', _langName),
          _metaTile(
            Icons.chat_bubble_rounded,
            'Messages',
            '${widget.messages.length}',
          ),
        ],
      ),
    );
  }

  Widget _metaTile(IconData icon, String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: _teal, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: _textDark,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: _textSub, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  // ── Transcript ───────────────────────────────────────────────────────────────
  Widget _buildTranscriptSection() {
    if (widget.messages.isEmpty) return const SizedBox.shrink();
    final shown = _showFullTranscript
        ? widget.messages
        : widget.messages.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel('CONVERSATION'),
        const SizedBox(height: 14),
        ...shown.map((m) => _buildBubble(m)),
        if (widget.messages.length > 4)
          GestureDetector(
            onTap: () =>
                setState(() => _showFullTranscript = !_showFullTranscript),
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  _showFullTranscript
                      ? 'Show Less'
                      : 'Show All ${widget.messages.length} Messages',
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBubble(Map<String, String> m) {
    final isUser = m['role'] == 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isUser)
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8, top: 2),
              decoration: BoxDecoration(
                color: _teal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.health_and_safety_rounded,
                color: _teal,
                size: 15,
              ),
            ),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? _teal : _surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
              ),
              child: Text(
                m['text'] ?? '',
                style: TextStyle(
                  color: isUser ? Colors.white : _textDark,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ),
          ),
          if (isUser)
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(left: 8, top: 2),
              decoration: BoxDecoration(
                color: _teal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_rounded, color: _teal, size: 16),
            ),
        ],
      ),
    );
  }

  // ── Disclaimer ───────────────────────────────────────────────────────────────
  Widget _buildDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _yellow.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _yellow.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'AI-generated guidance only. Not a substitute for professional medical advice. '
              'Always consult a qualified doctor for your health conditions.',
              style: TextStyle(
                color: _textDark.withOpacity(0.7),
                fontSize: 12.5,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Action Buttons ───────────────────────────────────────────────────────────
  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AICallScreen()),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _textDark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mic_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'New Consultation',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.grey.shade200, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text(
              'Back to Home',
              style: TextStyle(
                color: _textSub,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
