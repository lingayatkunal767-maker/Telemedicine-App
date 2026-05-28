// ignore_for_file: experimental_member_use

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'package:flutter_application_1/services/sarvam_service.dart';
import 'package:flutter_application_1/services/local_db_service.dart';
import 'package:flutter_application_1/screens/doctor/call_summary_screen.dart';

import 'widgets/avatar_pulse.dart';
import 'widgets/call_controls.dart';
import 'widgets/transcript_view.dart';

// Provides byte-stream audio source for flutter web compatibility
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

class AICallScreen extends StatefulWidget {
  const AICallScreen({super.key});

  @override
  State<AICallScreen> createState() => _AICallScreenState();
}

class _AICallScreenState extends State<AICallScreen>
    with TickerProviderStateMixin {
  CallState _state = CallState.idle;
  String _selectedLang = 'en-IN';
  final List<Map<String, dynamic>> _messages = [];
  final List<Map<String, String>> _llmHistory = [];
  bool _aiSpeaking = false;

  int _callSeconds = 0;
  Timer? _callTimer;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  String? _recordingPath;

  final ScrollController _scroll = ScrollController();

  late AnimationController _pulseCtrl;
  late AnimationController _recCtrl;
  late Animation<double> _p1, _p2, _p3;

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
    _p2 = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(
        parent: _pulseCtrl,
        curve: const Interval(0.15, 0.8, curve: Curves.easeOut),
      ),
    );
    _p3 = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _pulseCtrl,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _recCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (mounted) setState(() => _aiSpeaking = false);
      }
    });

    _startCallTimer();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _recCtrl.dispose();
    _callTimer?.cancel();
    _recorder.dispose();
    _player.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _callSeconds++);
    });
    setState(() => _state = CallState.connected);
  }

  String get _formattedTime {
    final m = _callSeconds ~/ 60;
    final s = _callSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _scrollToBottom() {
    if (!_scroll.hasClients) return;
    Future.delayed(const Duration(milliseconds: 100), () {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _startRecording() async {
    try {
      if (!kIsWeb) {
        final status = await Permission.microphone.request();
        if (status != PermissionStatus.granted) {
          throw Exception('Microphone permission required.');
        }
      } else {
        final hasMic = await _recorder.hasPermission();
        if (!hasMic) throw Exception('Microphone permission required on Web.');
      }

      await _player.stop();
      setState(() {
        _aiSpeaking = false;
        _state = CallState.recording;
      });

      final recordConfig = const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
        bitRate: 256000,
      );

      if (kIsWeb) {
        await _recorder.start(recordConfig, path: '');
      } else {
        final dir = await getTemporaryDirectory();
        final recordingsDir = Directory(p.join(dir.path, 'recordings'));
        if (!await recordingsDir.exists()) {
          await recordingsDir.create(recursive: true);
        }
        _recordingPath = p.join(
          recordingsDir.path,
          'audio_${DateTime.now().millisecondsSinceEpoch}.wav',
        );
        await _recorder.start(recordConfig, path: _recordingPath!);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _state = CallState.connected);
      }
    }
  }

  Future<void> _stopAndProcess() async {
    if (_state != CallState.recording) return;

    try {
      final filePath = await _recorder.stop();
      if (filePath != null) _recordingPath = filePath;

      setState(() => _state = CallState.processing);

      if (_recordingPath == null) {
        throw Exception('No recording saved — try again.');
      }

      String mimeType = 'audio/wav';
      String ext = 'wav';
      List<int> audioBytes;

      if (kIsWeb) {
        final response = await http.get(Uri.parse(_recordingPath!));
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
        final audioFile = File(_recordingPath!);
        if (!await audioFile.exists()) {
          throw Exception('Recording file missing — tap mic and try again.');
        }
        audioBytes = await audioFile.readAsBytes();
      }

      final transcript = await SarvamService.transcribeAudio(
        Uint8List.fromList(audioBytes),
        _selectedLang,
        filename: 'audio.$ext',
        mimeType: mimeType,
      );

      if (transcript.trim().isEmpty) {
        const msg =
            "I couldn't hear you clearly. Please tap the mic, speak close to your phone, and try again.";
        _addMessage('assistant', msg);
        await _aiSpeak(msg);
        return;
      }

      _addMessage('user', transcript);
      _llmHistory.add({'role': 'user', 'content': transcript});

      final aiText = await SarvamService.chat(
        messages: _llmHistory,
        langCode: _selectedLang,
      );
      _addMessage('assistant', aiText);
      _llmHistory.add({'role': 'assistant', 'content': aiText});

      if (aiText.contains('<SUMMARY>')) {
        _endCallAndShowSummary(aiText);
      } else {
        await _aiSpeak(aiText);
      }
    } catch (e) {
      if (mounted) {
        _addMessage('assistant', 'Sorry, an error occurred: $e');
      }
    } finally {
      if (mounted && _state != CallState.ended) {
        setState(() => _state = CallState.connected);
      }
    }
  }

  void _addMessage(String role, String text) {
    if (mounted) {
      setState(() {
        _messages.add({
          'role': role,
          'text': text
              .replaceAll(RegExp(r'<SUMMARY>[\\s\\S]*?</SUMMARY>'), '')
              .trim(),
          'time': DateTime.now().toIso8601String(),
        });
      });
      _scrollToBottom();
    }
  }

  Future<void> _aiSpeak(String text) async {
    final cleanText = text
        .replaceAll(RegExp(r'<SUMMARY>[\\s\\S]*?</SUMMARY>'), '')
        .trim();
    if (cleanText.isEmpty) return;

    try {
      if (mounted) setState(() => _aiSpeaking = true);
      final audioBytes = await SarvamService.textToSpeech(
        text: cleanText,
        langCode: _selectedLang,
      );

      if (kIsWeb) {
        await _player.setAudioSource(MyCustomSource(audioBytes));
      } else {
        final dir = await getTemporaryDirectory();
        final ttsDir = Directory(p.join(dir.path, 'tts'));
        if (!await ttsDir.exists()) {
          await ttsDir.create(recursive: true);
        }
        final file = File(
          p.join(
            ttsDir.path,
            'tts_${DateTime.now().millisecondsSinceEpoch}.wav',
          ),
        );
        await file.writeAsBytes(audioBytes);
        await _player.setFilePath(file.path);
      }
      await _player.play();
    } catch (_) {
      if (mounted) setState(() => _aiSpeaking = false);
    }
  }

  void _endCallAndShowSummary(String? finalAiText) async {
    if (_state == CallState.ended) return;
    setState(() => _state = CallState.ended);
    _callTimer?.cancel();
    await _recorder.stop();
    await _player.stop();

    Map<String, dynamic>? summaryData;
    if (finalAiText != null && finalAiText.contains('<SUMMARY>')) {
      summaryData = SarvamService.parseSummary(finalAiText);
    }

    final record = CallRecord(
      date: DateTime.now().toIso8601String(),
      durationSecs: _callSeconds,
      summary: summaryData?['advice'] ?? 'Consultation ended.',
      language: _selectedLang,
      conversationLog: _messages
          .map(
            (m) => {
              'role': m['role'] as String,
              'text': m['text'] as String,
              'time': m['time'] as String,
            },
          )
          .toList(),
    );

    await LocalDbService.saveCallRecord(record);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CallSummaryScreen(
          callDurationSecs: _callSeconds,
          language: _selectedLang,
          messages: _messages
              .map(
                (m) => {
                  'role': m['role'] as String,
                  'text': m['text'] as String,
                },
              )
              .toList(),
          summaryData: summaryData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          _buildTopBar(),

          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 30),
                AvatarPulse(
                  isSpeaking: _aiSpeaking || _state == CallState.processing,
                  p1: _p1,
                  p2: _p2,
                  p3: _p3,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: TranscriptView(
                    messages: _messages,
                    scrollController: _scroll,
                  ),
                ),
              ],
            ),
          ),

          CallControls(
            state: _state,
            onMicPress: _startRecording,
            onMicRelease: _stopAndProcess,
            onEndCall: () => _endCallAndShowSummary(null),
            recCtrlValue: _recCtrl,
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 20,
        right: 20,
        bottom: 15,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AI Consultation',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1ABC9C),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formattedTime,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _buildLangPicker(),
        ],
      ),
    );
  }

  Widget _buildLangPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedLang,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.black54,
            size: 18,
          ),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(16),
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          onChanged: (v) {
            if (v != null) setState(() => _selectedLang = v);
          },
          items: SarvamService.languageNames.entries.map((e) {
            return DropdownMenuItem(value: e.key, child: Text(e.value));
          }).toList(),
        ),
      ),
    );
  }
}
