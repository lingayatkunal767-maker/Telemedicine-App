// ─── AI Health Call Screen ────────────────────────────────────────────────────
// Clean phone-call style UI — no hold, no ring tone
// • Press CALL to start  •  MIC to speak  •  END to hang up
// • Full conversation saved to patient history (SQLite)
// • STT → LLM (sarvam-m) → TTS via Sarvam AI  (robust, no deprecated APIs)

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

import '../services/sarvam_service.dart';
import '../services/local_db_service.dart';
import 'call_summary_screen.dart';

// ── Call states ───────────────────────────────────────────────────────────────
enum _CallState { idle, connected, recording, processing, ended }

// ── Chat message model ────────────────────────────────────────────────────────
class _Msg {
  final String role; // 'user' | 'assistant'
  final String text;
  final DateTime time;
  _Msg({required this.role, required this.text}) : time = DateTime.now();
}

// ─────────────────────────────────────────────────────────────────────────────
class AICallScreen extends StatefulWidget {
  const AICallScreen({super.key});

  @override
  State<AICallScreen> createState() => _AICallScreenState();
}

class _AICallScreenState extends State<AICallScreen>
    with TickerProviderStateMixin {
  // ── State ─────────────────────────────────────────────────────────────────
  _CallState _state = _CallState.idle;
  String _selectedLang = 'hi-IN';
  final List<_Msg> _messages = [];
  final List<Map<String, String>> _llmHistory = [];
  bool _aiSpeaking = false;

  // ── Timer ─────────────────────────────────────────────────────────────────
  int _callSeconds = 0;
  Timer? _callTimer;

  // ── Audio ─────────────────────────────────────────────────────────────────
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  String? _recordingPath;

  // ── Text fallback ─────────────────────────────────────────────────────────
  bool _showTextInput = false;
  final TextEditingController _textCtrl = TextEditingController();

  // ── Scroll ────────────────────────────────────────────────────────────────
  final ScrollController _scroll = ScrollController();

  // ── Animations ────────────────────────────────────────────────────────────
  late AnimationController _pulseCtrl;
  late AnimationController _recCtrl;
  late Animation<double> _p1, _p2, _p3;

  // ── Colours ───────────────────────────────────────────────────────────────
  static const _callGreen = Color(0xFF25D366);
  static const _callRed = Color(0xFFFF3B30);
  static const _teal = Color(0xFF1ABC9C);
  static const _bg = Color(0xFF0D1B22);
  static const _card = Color(0xFF162530);
  static const _card2 = Color(0xFF1C2F3C);
  static const _agentBg = Color(0xFF0E2030);
  static const _chatSaved = Color(0xFF27AE60);

  // ─── Lifecycle ────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _p1 = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(
        parent: _pulseCtrl,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      ),
    );
    _p2 = Tween<double>(begin: 1.0, end: 1.85).animate(
      CurvedAnimation(
        parent: _pulseCtrl,
        curve: const Interval(0.1, 0.80, curve: Curves.easeOut),
      ),
    );
    _p3 = Tween<double>(begin: 1.0, end: 2.2).animate(
      CurvedAnimation(
        parent: _pulseCtrl,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );
    _recCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  // ─── Start call ───────────────────────────────────────────────────────────
  Future<void> _startCall() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        _snack('Microphone permission is required to call Aarogya Mitra.');
        return;
      }
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _state = _CallState.connected;
      _callSeconds = 0;
    });
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _callSeconds++);
    });
    await _aiSpeak(_greetingForLang(_selectedLang));
  }

  // ─── End call ─────────────────────────────────────────────────────────────
  Future<void> _endCall({Map<String, dynamic>? summaryData}) async {
    _callTimer?.cancel();
    if (await _recorder.isRecording()) await _recorder.stop();
    await _player.stop();
    _recCtrl.stop();
    _recCtrl.reset();
    if (!mounted) return;
    setState(() => _state = _CallState.ended);
    HapticFeedback.heavyImpact();

    final allText = _messages.map((m) => m.text).join(' ').toLowerCase();
    final keywords = _extractKeywords(allText);
    final medicines = await LocalDbService.getMedicinesForSymptoms(keywords);

    // Build full conversation log for history
    final conversationLog = _messages
        .map(
          (m) => {
            'role': m.role,
            'text': m.text,
            'time': m.time.toIso8601String(),
          },
        )
        .toList();

    final record = CallRecord(
      date: DateTime.now().toIso8601String(),
      durationSecs: _callSeconds,
      summary:
          summaryData?['advice'] ??
          (_messages.isNotEmpty
              ? 'Health consultation — ${_messages.length} messages'
              : 'No consultation data'),
      language: _selectedLang,
      medicines: medicines.map((m) => m.name).toList(),
      conversationLog: conversationLog,
    );

    if (!kIsWeb) {
      await LocalDbService.saveCallRecord(record);
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => CallSummaryScreen(
          callDurationSecs: _callSeconds,
          language: _selectedLang,
          messages: _messages
              .map((m) => {'role': m.role, 'text': m.text})
              .toList(),
          medicines: medicines,
          summaryData: summaryData,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  // ─── Mic toggle: tap to start recording, tap again to stop & send ─────────
  Future<void> _toggleMic() async {
    if (_aiSpeaking || _state == _CallState.processing) {
      _snack('Please wait — Aarogya Mitra is responding…');
      return;
    }
    if (_state == _CallState.recording) {
      await _stopAndProcess();
      return;
    }
    if (_state != _CallState.connected) return;

    final envPath = '';
    if (!kIsWeb) {
      final dir = await getTemporaryDirectory();
      _recordingPath =
          '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.wav';
    } else {
      _recordingPath =
          'rec_${DateTime.now().millisecondsSinceEpoch}.wav'; // Web doesn't need absolute path
    }

    try {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
          bitRate: 256000,
        ),
        path: _recordingPath!,
      );
    } catch (e) {
      _snack('Could not start recording: $e');
      return;
    }
    if (!mounted) return;
    setState(() => _state = _CallState.recording);
    HapticFeedback.mediumImpact();
    _recCtrl.repeat(reverse: true);
  }

  Future<void> _stopAndProcess() async {
    if (_state != _CallState.recording) return;
    _recCtrl.stop();
    _recCtrl.reset();

    String? path;
    try {
      path = await _recorder.stop();
    } catch (e) {
      debugPrint('Recorder stop error: $e');
    }
    final filePath = path ?? _recordingPath;
    setState(() => _state = _CallState.processing);
    HapticFeedback.lightImpact();

    try {
      if (filePath == null) throw Exception('No recording saved — try again.');

      String mimeType = 'audio/wav';
      String ext = 'wav';
      List<int> audioBytes;

      if (kIsWeb) {
        final response = await http.get(Uri.parse(filePath));
        audioBytes = response.bodyBytes;

        final ct = response.headers['content-type']?.toLowerCase() ?? '';
        if (ct.contains('webm')) {
          mimeType = 'audio/webm';
          ext = 'webm';
        } else if (ct.contains('mp4')) {
          mimeType = 'audio/mp4';
          ext = 'm4a';
        } else if (ct.contains('ogg')) {
          mimeType = 'audio/ogg';
          ext = 'ogg';
        } else if (ct.contains('mpeg')) {
          mimeType = 'audio/mpeg';
          ext = 'mp3';
        }
      } else {
        final audioFile = File(filePath);
        if (!await audioFile.exists()) {
          throw Exception('Recording file missing — tap mic and try again.');
        }
        audioBytes = await audioFile.readAsBytes();
      }

      final size = audioBytes.length;
      if (size < 512) {
        throw Exception(
          'Recording too short (${size}B) — please speak louder.',
        );
      }

      // 1 ─ STT
      final transcript = await SarvamService.transcribeAudio(
        Uint8List.fromList(audioBytes),
        _selectedLang,
        filename: 'audio.$ext',
        mimeType: mimeType,
      );
      if (transcript.trim().isEmpty) {
        final msg = _noAudioMsg();
        setState(() => _state = _CallState.connected);
        _addMsg('assistant', msg);
        await _aiSpeak(msg);
        return;
      }
      _addMsg('user', transcript);

      // 2 ─ LLM
      _llmHistory.add({'role': 'user', 'content': transcript});
      final reply = await SarvamService.chat(
        messages: _llmHistory,
        langCode: _selectedLang,
      );
      _llmHistory.add({'role': 'assistant', 'content': reply});

      final summary = SarvamService.parseSummary(reply);
      if (summary != null) {
        final clean = reply.contains('<SUMMARY>')
            ? reply.substring(0, reply.indexOf('<SUMMARY>')).trim()
            : reply;
        final spoken = clean.isNotEmpty ? clean : reply;
        _addMsg('assistant', spoken);
        await _aiSpeak(spoken);
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) _endCall(summaryData: summary);
        return;
      }

      _addMsg('assistant', reply);
      // 3 ─ TTS
      await _aiSpeak(reply);
    } catch (e) {
      debugPrint('Pipeline error: $e');
      final errMsg = _errorMsgForException(e.toString());
      setState(() => _state = _CallState.connected);
      _addMsg('assistant', errMsg);
      _snack(_shortError(e.toString()));
    }
  }

  // ─── Text Fallback ─────────────────────────────────────────────────────────
  Future<void> _sendText() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty || _state != _CallState.connected) return;
    _textCtrl.clear();
    FocusScope.of(context).unfocus();
    setState(() => _state = _CallState.processing);
    _addMsg('user', text);
    try {
      _llmHistory.add({'role': 'user', 'content': text});
      final reply = await SarvamService.chat(
        messages: _llmHistory,
        langCode: _selectedLang,
      );
      _llmHistory.add({'role': 'assistant', 'content': reply});
      final summary = SarvamService.parseSummary(reply);
      if (summary != null) {
        final clean = reply.contains('<SUMMARY>')
            ? reply.substring(0, reply.indexOf('<SUMMARY>')).trim()
            : reply;
        final spoken = clean.isNotEmpty ? clean : reply;
        _addMsg('assistant', spoken);
        await _aiSpeak(spoken);
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) _endCall(summaryData: summary);
        return;
      }
      _addMsg('assistant', reply);
      await _aiSpeak(reply);
    } catch (e) {
      debugPrint('Text error: $e');
      setState(() => _state = _CallState.connected);
      _addMsg('assistant', _errorMsgForException(e.toString()));
    }
  }

  // ─── TTS ──────────────────────────────────────────────────────────────────
  Future<void> _aiSpeak(String text) async {
    if (!mounted) return;
    setState(() => _aiSpeaking = true);
    try {
      final bytes = await SarvamService.textToSpeech(
        text: text,
        langCode: _selectedLang,
      );

      if (kIsWeb) {
        await _player.setAudioSource(MyCustomSource(bytes));
      } else {
        final dir = await getTemporaryDirectory();
        final f = File(
          '${dir.path}/tts_${DateTime.now().millisecondsSinceEpoch}.wav',
        );
        await f.writeAsBytes(bytes);
        await _player.setFilePath(f.path);
      }

      await _player.play();
      await _player.playerStateStream.firstWhere(
        (s) =>
            s.processingState == ProcessingState.completed ||
            s.processingState == ProcessingState.idle,
      );
    } catch (e) {
      debugPrint('TTS error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _aiSpeaking = false;
          if (_state == _CallState.processing) _state = _CallState.connected;
        });
      }
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  void _addMsg(String role, String text) {
    if (!mounted) return;
    setState(() => _messages.add(_Msg(role: role, text: text)));
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _greetingForLang(String lang) {
    switch (lang) {
      case 'hi-IN':
        return 'Namaste! Main aapka AI health assistant hoon. Batayein, aaj kya takleef hai?';
      case 'en-IN':
        return 'Hello! I am your AI health assistant. What health problem do you have today?';
      case 'mr-IN':
        return 'Namaskar! Mi tumcha AI arogya sahayak ahe. Aaj kay tras ahe?';
      case 'ta-IN':
        return 'Vanakkam! Naan unga AI health assistant. Innikku unga samasya enna?';
      case 'te-IN':
        return 'Namaste! Nenu meeru AI health assistant ni. Nedu meekenti samasya undi?';
      case 'bn-IN':
        return 'Namaskar! Ami apnar AI health sahayak. Aaj apnar ki shomosya?';
      case 'kn-IN':
        return 'Namaskara! Naanu nimma AI aarogya sahayakara. Indu samasyeyenu?';
      case 'gu-IN':
        return 'Namaskar! Hu tamaro AI swasthya sahayak. Aaj tamne shun taklif che?';
      case 'ml-IN':
        return 'Namaskaram! Ente AI health assistant aanu. Innu ninakku enthu?';
      case 'pa-IN':
        return 'Sat Sri Akal! Aaj ki takleef hai?';
      default:
        return 'Namaste! Main aapka AI health assistant hoon. Kya takleef hai?';
    }
  }

  String _noAudioMsg() {
    switch (_selectedLang) {
      case 'hi-IN':
        return 'Aapki awaaz nahi aayi. Thoda aur zor se bolein.';
      case 'en-IN':
        return 'Could not hear you. Please speak louder.';
      default:
        return 'Could not hear clearly. Please speak again.';
    }
  }

  String _errorMsgForException(String err) {
    if (err.contains('Rate limit') || err.contains('429')) {
      return _selectedLang == 'hi-IN'
          ? 'Thodi der baad dobara bolein — abhi bahut requests hain.'
          : 'Too many requests — please wait a moment and try again.';
    }
    if (err.contains('API key') || err.contains('401') || err.contains('403')) {
      return _selectedLang == 'hi-IN'
          ? 'Service abhi available nahi hai. Baad mein try karein.'
          : 'Service unavailable at the moment. Please try later.';
    }
    if (err.contains('network') || err.contains('SocketException')) {
      return _selectedLang == 'hi-IN'
          ? 'Internet connection nahi hai. Please check karein.'
          : 'No internet connection. Please check your network.';
    }
    return _selectedLang == 'hi-IN'
        ? 'Kuch technical samasya aayi. Kripya dobara bolein.'
        : 'A technical issue occurred. Please try speaking again.';
  }

  String _shortError(String err) {
    final msg = err.replaceAll('Exception: ', '');
    return msg.length > 120 ? '${msg.substring(0, 120)}...' : msg;
  }

  List<String> _extractKeywords(String text) {
    const words = [
      'fever',
      'bukhar',
      'cold',
      'zukam',
      'cough',
      'khansi',
      'headache',
      'sir dard',
      'dard',
      'pain',
      'vomiting',
      'ulti',
      'diarrhea',
      'dast',
      'loose motions',
      'stomach',
      'allergy',
      'khujli',
      'rash',
      'itching',
      'weakness',
      'kamzori',
      'diabetes',
      'sugar',
      'blood pressure',
      'asthma',
      'saans',
      'wound',
      'cut',
      'burn',
      'acidity',
      'gas',
      'constipation',
      'kabz',
      'throat',
      'gala',
      'sneezing',
      'infection',
      'fungal',
      'worm',
      'eye',
      'aankh',
      'swelling',
      'joint',
      'muscle',
      'sprain',
      'back pain',
      'pregnancy',
    ];
    return words.where((w) => text.contains(w)).toList();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: _card2,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String get _timerStr {
    final m = _callSeconds ~/ 60;
    final s = _callSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _pulseCtrl.dispose();
    _recCtrl.dispose();
    _recorder.dispose();
    _player.dispose();
    _scroll.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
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
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: Column(
                children: [
                  _buildAgentCard(context),
                  if (_state == _CallState.idle) _buildLangPicker(),
                  Expanded(child: _buildTranscript()),
                  if (_showTextInput &&
                      (_state == _CallState.connected ||
                          _state == _CallState.processing))
                    _buildTextBar(),
                  const SizedBox(height: 8),
                  _buildControls(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Top bar ──────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    final isActive =
        _state == _CallState.connected ||
        _state == _CallState.recording ||
        _state == _CallState.processing;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: _card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () =>
                (_state == _CallState.idle || _state == _CallState.ended)
                ? Navigator.pop(context)
                : _confirmEnd(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: _card2, shape: BoxShape.circle),
              child: const Icon(
                Icons.arrow_back_ios_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ),
          ),
          const Spacer(),
          Column(
            children: [
              const Text(
                'Aarogya Mitra',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'AI Health Assistant',
                style: TextStyle(
                  color: _teal.withOpacity(0.9),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isActive
                  ? _callGreen.withOpacity(0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isActive
                    ? _callGreen.withOpacity(0.35)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isActive) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: _callGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  isActive ? _timerStr : '',
                  style: const TextStyle(
                    color: _callGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Agent card (replaces old _buildAvatar) ────────────────────────────────
  Widget _buildAgentCard(BuildContext context) {
    final pulse = _state == _CallState.connected || _aiSpeaking;
    final recording = _state == _CallState.recording;
    final processing = _state == _CallState.processing;
    final double avatarSize = 100;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: _agentBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _teal.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _teal.withOpacity(0.07),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          // Animated avatar
          SizedBox(
            width: avatarSize,
            height: avatarSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (pulse) ...[
                  AnimatedBuilder(
                    animation: _p3,
                    builder: (_, __) => _ring(_p3.value, 0.04, avatarSize),
                  ),
                  AnimatedBuilder(
                    animation: _p2,
                    builder: (_, __) => _ring(_p2.value, 0.07, avatarSize),
                  ),
                  AnimatedBuilder(
                    animation: _p1,
                    builder: (_, __) => _ring(_p1.value, 0.13, avatarSize),
                  ),
                ],
                if (recording)
                  AnimatedBuilder(
                    animation: _recCtrl,
                    builder: (_, __) => _ring(
                      1.0 + _recCtrl.value * 0.45,
                      0.28,
                      avatarSize,
                      color: _callRed,
                    ),
                  ),
                Container(
                  width: avatarSize * 0.60,
                  height: avatarSize * 0.60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: recording
                          ? [_callRed, const Color(0xFF8B0000)]
                          : [_teal, const Color(0xFF0E7B5C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (recording ? _callRed : _teal).withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: processing
                      ? const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          ),
                        )
                      : Icon(
                          recording
                              ? Icons.mic_rounded
                              : _aiSpeaking
                              ? Icons.volume_up_rounded
                              : _state == _CallState.idle
                              ? Icons.support_agent_rounded
                              : Icons.support_agent_rounded,
                          color: Colors.white,
                          size: avatarSize * 0.32,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Agent info card
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Aarogya Mitra',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _teal.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _teal.withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'AI',
                        style: TextStyle(
                          color: _teal,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'आपका AI स्वास्थ्य सहायक\nYour AI Health Assistant',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: recording
                        ? _callRed.withOpacity(0.15)
                        : processing
                        ? Colors.orange.withOpacity(0.15)
                        : _aiSpeaking
                        ? _teal.withOpacity(0.15)
                        : Colors.white.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: recording
                          ? _callRed.withOpacity(0.4)
                          : processing
                          ? Colors.orange.withOpacity(0.4)
                          : _aiSpeaking
                          ? _teal.withOpacity(0.4)
                          : Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    recording
                        ? '🎤 Sun raha hoon…'
                        : processing
                        ? '⏳ Soch raha hoon…'
                        : _aiSpeaking
                        ? '🔊 Bol raha hoon…'
                        : _state == _CallState.idle
                        ? '💤 Tayaar hoon'
                        : '✅ Sunne ke liye tayaar',
                    style: TextStyle(
                      color: recording
                          ? _callRed
                          : processing
                          ? Colors.orangeAccent
                          : _aiSpeaking
                          ? _teal
                          : Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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

  Widget _ring(
    double scale,
    double opacity,
    double baseSize, {
    Color color = _teal,
  }) => Transform.scale(
    scale: scale,
    child: Container(
      width: baseSize * 0.7,
      height: baseSize * 0.7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(opacity), width: 1.5),
      ),
    ),
  );

  // _buildStatusRow is now folded into _buildAgentCard — kept as no-op
  // ignore: unused_element
  Widget _buildStatusRow() => const SizedBox.shrink();

  // ─── Language picker — scrollable large chips ───────────────────────────────
  Widget _buildLangPicker() {
    final langs = [
      _LangChip('Hindi', 'हिन्दी', 'hi-IN'),
      _LangChip('Marathi', 'मराठी', 'mr-IN'),
      _LangChip('English', 'English', 'en-IN'),
      _LangChip('Bengali', 'বাংলা', 'bn-IN'),
      _LangChip('Telugu', 'తెలుగు', 'te-IN'),
      _LangChip('Tamil', 'தமிழ்', 'ta-IN'),
      _LangChip('Gujarati', 'ગુજરાતી', 'gu-IN'),
      _LangChip('Kannada', 'ಕನ್ನಡ', 'kn-IN'),
      _LangChip('Malayalam', 'മലയാളം', 'ml-IN'),
      _LangChip('Punjabi', 'ਪੰਜਾਬੀ', 'pa-IN'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: Row(
            children: [
              Icon(Icons.language_rounded, color: _teal, size: 17),
              const SizedBox(width: 7),
              const Text(
                'Apni bhasha chunein  •  Select Language',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
            itemCount: langs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final l = langs[i];
              final sel = _selectedLang == l.code;
              return GestureDetector(
                onTap: () => setState(() => _selectedLang = l.code),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: sel ? _teal : _card2,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: sel ? _teal : Colors.white.withOpacity(0.15),
                      width: 1.5,
                    ),
                    boxShadow: sel
                        ? [
                            BoxShadow(
                              color: _teal.withOpacity(0.4),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l.native,
                        style: TextStyle(
                          color: sel ? Colors.white : Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        l.english,
                        style: TextStyle(
                          color: sel
                              ? Colors.white.withOpacity(0.75)
                              : Colors.white38,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  // ─── Transcript ────────────────────────────────────────────────────────────
  Widget _buildTranscript() {
    if (_messages.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_state == _CallState.idle) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: _card2,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _teal.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      _StepRow(
                        step: '1',
                        color: _teal,
                        icon: Icons.language_rounded,
                        text: 'Apni bhasha chunein\nSelect language above',
                      ),
                      const SizedBox(height: 14),
                      _StepRow(
                        step: '2',
                        color: _callGreen,
                        icon: Icons.call_rounded,
                        text:
                            'Call ka green button dabayein\nPress the green CALL button',
                      ),
                      const SizedBox(height: 14),
                      _StepRow(
                        step: '3',
                        color: Colors.orangeAccent,
                        icon: Icons.mic_rounded,
                        text:
                            'Mic dabake bolen, phir rokein\nTap mic, speak, tap again to send',
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Icon(
                  Icons.record_voice_over_rounded,
                  color: _teal.withOpacity(0.4),
                  size: 40,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Baat karna shuru karein…\nTap mic to speak',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 14,
                    height: 1.65,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      itemCount: _messages.length,
      itemBuilder: (_, i) => _buildBubble(_messages[i]),
    );
  }

  Widget _buildBubble(_Msg msg) {
    final isUser = msg.role == 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          // Agent avatar chip
          if (!isUser) ...[
            Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_teal, Color(0xFF0E5C44)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.76,
              ),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              decoration: BoxDecoration(
                gradient: isUser
                    ? const LinearGradient(
                        colors: [Color(0xFF1ABC9C), Color(0xFF0A7A52)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isUser ? null : const Color(0xFF1D3245),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isUser ? 20 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 20),
                ),
                border: isUser
                    ? null
                    : Border.all(color: _teal.withOpacity(0.2), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: isUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  // Label row
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isUser
                              ? Icons.person_rounded
                              : Icons.support_agent_rounded,
                          color: isUser ? Colors.white60 : _teal,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isUser ? 'Aap / You' : 'Aarogya Mitra',
                          style: TextStyle(
                            color: isUser ? Colors.white60 : _teal,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SelectableText(
                    msg.text,
                    style: TextStyle(
                      color: isUser
                          ? Colors.white
                          : Colors.white.withOpacity(0.92),
                      fontSize: 15.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${msg.time.hour.toString().padLeft(2, '0')}:'
                    '${msg.time.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: isUser
                          ? Colors.white.withOpacity(0.5)
                          : Colors.white30,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // User avatar chip
          if (isUser) ...[
            Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.only(left: 8, bottom: 2),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Text input bar ───────────────────────────────────────────────────────
  Widget _buildTextBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 6, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _teal.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.keyboard_rounded, color: _teal, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _textCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Type your health problem...',
                hintStyle: TextStyle(color: Colors.white38, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
              onSubmitted: (_) => _sendText(),
              textInputAction: TextInputAction.send,
            ),
          ),
          GestureDetector(
            onTap: _sendText,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: _teal,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Controls area ────────────────────────────────────────────────────────
  Widget _buildControls() {
    // ─ IDLE: large accessible CALL button ─
    if (_state == _CallState.idle) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: GestureDetector(
          onTap: _startCall,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF25D366), Color(0xFF0A6640)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: _callGreen.withOpacity(0.55),
                  blurRadius: 28,
                  spreadRadius: 4,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.call_rounded, color: Colors.white, size: 42),
                const SizedBox(height: 6),
                const Text(
                  'CALL • कॉल करें',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Aarogya Mitra se baat karein',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.72),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ─ ACTIVE: End Call | MIC | Keyboard ─
    if (_state == _CallState.connected ||
        _state == _CallState.recording ||
        _state == _CallState.processing) {
      final isRec = _state == _CallState.recording;
      final isBusy = _state == _CallState.processing || _aiSpeaking;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            // Hint banner
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
              decoration: BoxDecoration(
                color:
                    (isRec
                            ? _callRed
                            : isBusy
                            ? _teal
                            : _callGreen)
                        .withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color:
                      (isRec
                              ? _callRed
                              : isBusy
                              ? _teal
                              : _callGreen)
                          .withOpacity(0.35),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_state == _CallState.recording)
                    _BlinkDot(color: _callRed)
                  else
                    Icon(
                      isBusy
                          ? Icons.hourglass_top_rounded
                          : Icons.touch_app_rounded,
                      size: 14,
                      color: isBusy ? _teal : _callGreen,
                    ),
                  const SizedBox(width: 7),
                  Text(
                    isBusy
                        ? 'Aarogya Mitra soch rahi hai… Please wait'
                        : isRec
                        ? 'Roke aur bheje • Tap to Stop & Send'
                        : 'Mic dabake bolein • Tap mic to speak',
                    style: TextStyle(
                      color: isRec
                          ? _callRed
                          : isBusy
                          ? _teal
                          : _callGreen,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // 3-button row
            Row(
              children: [
                // End Call
                Expanded(
                  child: GestureDetector(
                    onTap: _confirmEnd,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: _callRed.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _callRed.withOpacity(0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _callRed.withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.call_end_rounded,
                            color: _callRed,
                            size: 30,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'BAND KAREIN',
                            style: TextStyle(
                              color: _callRed,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'End Call',
                            style: TextStyle(
                              color: _callRed.withOpacity(0.65),
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // MIC — large centre button
                GestureDetector(
                  onTap: isBusy ? null : _toggleMic,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isRec
                            ? [_callRed, const Color(0xFF8B0000)]
                            : isBusy
                            ? [const Color(0xFF263241), const Color(0xFF1A2533)]
                            : [_callGreen, const Color(0xFF0A6640)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              (isRec
                                      ? _callRed
                                      : isBusy
                                      ? Colors.blueGrey
                                      : _callGreen)
                                  .withOpacity(0.55),
                          blurRadius: 26,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isBusy
                              ? Icons.hourglass_top_rounded
                              : isRec
                              ? Icons.stop_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isBusy
                              ? 'Wait'
                              : isRec
                              ? 'STOP'
                              : 'MIC',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Keyboard toggle
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _showTextInput = !_showTextInput),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: _showTextInput
                            ? _teal.withOpacity(0.18)
                            : _card2,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _showTextInput
                              ? _teal.withOpacity(0.5)
                              : Colors.white.withOpacity(0.12),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _showTextInput
                                ? Icons.keyboard_hide_rounded
                                : Icons.keyboard_rounded,
                            color: _showTextInput ? _teal : Colors.white54,
                            size: 28,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'TYPE',
                            style: TextStyle(
                              color: _showTextInput ? _teal : Colors.white38,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'Likhe',
                            style: TextStyle(
                              color: _showTextInput
                                  ? _teal.withOpacity(0.65)
                                  : Colors.white24,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // ─── Confirm end dialog ────────────────────────────────────────────────────
  Future<void> _confirmEnd() async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: _callRed.withOpacity(0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _callRed.withOpacity(0.4),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.call_end_rounded,
                  color: _callRed,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Call Khatam Karen?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              const Text(
                'End Consultation?',
                style: TextStyle(color: Colors.white54, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _chatSaved.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _chatSaved.withOpacity(0.25)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.save_alt_rounded, color: _chatSaved, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Aapki poori baat save ho jayegi\naur dawa ki salah bhi milegi.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: _teal.withOpacity(0.5),
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Wapas / Back',
                        style: TextStyle(
                          color: _teal,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _callRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Band Karen',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (res == true && mounted) await _endCall();
  }
}

// ── Language chip data model ───────────────────────────────────────────────────
class _LangChip {
  final String english;
  final String native;
  final String code;
  const _LangChip(this.english, this.native, this.code);
}

// ── Step guide row ─────────────────────────────────────────────────────────────
class _StepRow extends StatelessWidget {
  final String step;
  final Color color;
  final IconData icon;
  final String text;
  const _StepRow({
    required this.step,
    required this.color,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color.withOpacity(0.18),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.55), width: 1.5),
          ),
          child: Center(
            child: Text(
              step,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Icon(icon, color: color.withOpacity(0.6), size: 20),
        ),
      ],
    );
  }
}

// ── Blinking red dot ──────────────────────────────────────────────────────────
class _BlinkDot extends StatefulWidget {
  final Color color;
  const _BlinkDot({required this.color});
  @override
  State<_BlinkDot> createState() => _BlinkDotState();
}

class _BlinkDotState extends State<_BlinkDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _c.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: widget.color.withOpacity(0.4 + 0.6 * _c.value),
      shape: BoxShape.circle,
    ),
  );
}

// ── Waveform bar ──────────────────────────────────────────────────────────────
class _WaveBar extends StatefulWidget {
  const _WaveBar();
  @override
  State<_WaveBar> createState() => _WaveBarState();
}

class _WaveBarState extends State<_WaveBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  static const List<double> _base = [
    0.35,
    0.65,
    0.90,
    0.55,
    1.0,
    0.75,
    0.40,
    0.85,
    0.60,
    0.45,
  ];
  static const List<double> _off = [
    0.0,
    0.15,
    0.30,
    0.05,
    0.45,
    0.20,
    0.55,
    0.10,
    0.35,
    0.60,
  ];
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _c.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: List.generate(10, (i) {
      final phase = (_c.value + _off[i]) % 1.0;
      final h = 3.0 + (_base[i] * 14.0 * (0.15 + 0.85 * sin(phase * pi).abs()));
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        width: 3,
        height: h,
        decoration: BoxDecoration(
          color: const Color(0xFF1ABC9C).withOpacity(0.85),
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }),
  );
}

// ─── Custom Audio Source for Web TTS bytes ────────────────────────────────────
class MyCustomSource extends StreamAudioSource {
  final List<int> bytes;
  MyCustomSource(this.bytes);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start ??= 0;
    end ??= bytes.length;
    return StreamAudioResponse(
      sourceLength: bytes.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(bytes.sublist(start, end)),
      contentType: 'audio/wav',
    );
  }
}
