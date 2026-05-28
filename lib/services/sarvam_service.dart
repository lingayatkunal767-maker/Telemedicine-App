// ─── Sarvam AI Service ────────────────────────────────────────────────────────
// Handles:  STT (speech-to-text), TTS (text-to-speech), LLM chat (sarvam-m)
//
// ⚙️  Configuration — set your API key here or via environment injection
// ---------------------------------------------------------------------------
//   Grab your key at: https://dashboard.sarvam.ai
//   NEVER commit real keys to source-control. For production, inject at build
//   time via --dart-define  e.g.  flutter run --dart-define=SARVAM_KEY=sk-...
// ---------------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_application_1/config/env.dart';

class SarvamService {
  // ── API Key ──────────────────────────────────────────────────────────────────
  // Loaded from assets/.env (SARVAM_API_KEY), falls back to hardcoded default.
  static String get _apiKey {
    final envKey = Env.sarvamApiKey;
    return envKey.isNotEmpty ? envKey : 'sk_xn5ywsjt_EbDUqI29oqIB2khvpeKNilqD';
  }

  static const String _baseUrl = 'https://api.sarvam.ai';

  // ── Language code mapping ────────────────────────────────────────────────────
  /// Maps human-readable language names → Sarvam BCP-47 codes
  static const Map<String, String> languageCodes = {
    'Hindi': 'hi-IN',
    'English': 'en-IN',
    'Bengali': 'bn-IN',
    'Gujarati': 'gu-IN',
    'Kannada': 'kn-IN',
    'Malayalam': 'ml-IN',
    'Marathi': 'mr-IN',
    'Odia': 'od-IN',
    'Punjabi': 'pa-IN',
    'Tamil': 'ta-IN',
    'Telugu': 'te-IN',
  };

  static const Map<String, String> languageNames = {
    'hi-IN': 'Hindi',
    'en-IN': 'English',
    'bn-IN': 'Bengali',
    'gu-IN': 'Gujarati',
    'kn-IN': 'Kannada',
    'ml-IN': 'Malayalam',
    'mr-IN': 'Marathi',
    'od-IN': 'Odia',
    'pa-IN': 'Punjabi',
    'ta-IN': 'Tamil',
    'te-IN': 'Telugu',
  };

  // ── TTS Speaker mapping per language ────────────────────────────────────────
  // Note: bulbul:v2 valid speakers are: anushka, abhilash, manisha, vidya, arya, karun, hitesh.
  static String _speakerForLang(String langCode) {
    switch (langCode) {
      case 'hi-IN':
        return 'arya'; // Male
      case 'en-IN':
        return 'anushka'; // Female
      case 'bn-IN':
        return 'arya';
      case 'ta-IN':
        return 'anushka';
      case 'te-IN':
        return 'arya';
      case 'kn-IN':
        return 'anushka';
      case 'ml-IN':
        return 'arya';
      case 'mr-IN':
        return 'anushka';
      default:
        return 'arya';
    }
  }

  // ── Health Agent System Prompt ───────────────────────────────────────────────
  static String _systemPrompt(String langCode) {
    final langName = languageNames[langCode] ?? 'English';
    return '''You are "Aarogya Mitra", a caring AI health assistant on the "Upchar Sathi" telemedicine app. Act like a knowledgeable, warm health worker on a phone call.

## STRICT RULES
1. LANGUAGE: You MUST respond ONLY in $langName. Do NOT mix any other language. Every single word of your reply must be in $langName only. No code-switching. No bilingual sentences.
2. LENGTH: 2-4 sentences per reply maximum. Be conversational, warm, and clear.
3. CONSULTATION FLOW (follow this order):
   Step 1 → Ask the chief complaint (main problem)
   Step 2 → Ask 2-3 follow-up questions: How long? Severity (mild/moderate/severe)? Age and gender? Any other symptoms (fever, vomiting, pain)?
   Step 3 → Once you have enough info, give assessment + safe home remedies.
   Step 4 → ALWAYS end your advice with: "Doctor ki salah zarur lein" (or equivalent in $langName).
4. NO MEDICINES ALLOWED: You are strictly FORBIDDEN from recommending or prescribing ANY medicines (neither OTC nor prescription). Do not suggest Paracetamol, Cetirizine, or any other drug name. EVER.

## HOME REMEDIES TO SUGGEST
- Fever / Body Ache: Plenty of fluids, cold water sponging on forehead, warm turmeric milk, rest.
- Cough / Cold / Sneezing: Steam inhalation, honey with ginger, warm saltwater gargles.
- Stomach upset / Diarrhea: Rice-water (maand), Khichdi, ORS solution (Jivan Jal), light food, hydration.
- Acidity / Gas: Cold milk, fennel seeds (saunf) and warm water, avoid spicy foods.
- Throat pain: Warm salt water gargle, ginger-honey tea.
- Weakness / Tiredness: Coconut water, dates, jaggery (gud), lemon water.
- Minor wound / burn: Clean with pure cold water immediately, apply turmeric/honey (antiseptic).

## ⚠️ SERIOUS SYMPTOMS → REFER TO DOCTOR IMMEDIATELY
If the patient reports ANY of these, say "TURANT DOCTOR YA HOSPITAL JAYEN" (urgently):
- Chest pain or tightness, difficulty breathing, high fever > 103°F / 39.4°C, severe headache with stiff neck, blood in vomit/stool/urine, unconsciousness or confusion, signs of stroke (face drooping, arm weakness, speech difficulty), snake/dog bite, severe burns, pregnancy with pain/bleeding, child not drinking/high fever.

## END OF CALL
When the patient says goodbye (dhanyavad, shukriya, thank you, bye, theek hai, ok, bas): Output BOTH (a) a warm farewell sentence AND (b) a <SUMMARY> block:
<SUMMARY>
{
  "chief_complaint": "main symptom in English",
  "duration": "e.g. 2 days",
  "severity": "mild/moderate/severe",
  "home_remedies": ["remedy 1", "remedy 2"],
  "advice": "brief overall advice in 1-2 sentences",
  "refer_to_doctor": false
}
</SUMMARY>

Be warm, patient, and non-judgmental. Never make the patient feel dismissed. You are their health friend.''';
  }

  // ── Speech-to-Text (STT) ────────────────────────────────────────────────────
  /// Transcribes [audioFile] (WAV) in the given language.
  /// Returns transcribed text or throws on error.
  /// Fixed: correct multipart field types, updated model, robust error parsing.
  static Future<String> transcribeAudio(
    Uint8List audioBytes,
    String langCode, {
    String filename = 'audio.wav',
    String mimeType = 'audio/wav',
  }) async {
    const endpoint = '$_baseUrl/speech-to-text';

    // Validate file before sending
    // Validate audio bytes before sending
    final fileSize = audioBytes.length;
    if (fileSize < 512) {
      throw Exception(
        'Audio recording too short (${fileSize}B) — please speak louder.',
      );
    }

    final request = http.MultipartRequest('POST', Uri.parse(endpoint));
    request.headers['api-subscription-key'] = _apiKey;
    // NOTE: Do NOT set Content-Type header manually — MultipartRequest sets it
    // with the correct boundary automatically.

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        audioBytes,
        filename: filename,
        contentType: MediaType(
          mimeType.split('/').first,
          mimeType.split('/').length > 1 ? mimeType.split('/')[1] : 'wav',
        ),
      ),
    );

    // Use the stable v2 model; language_code must be a valid BCP-47 code
    request.fields['language_code'] = langCode;
    request.fields['model'] = 'saarika:v2.5';
    request.fields['with_timestamps'] = 'false';

    http.StreamedResponse streamed;
    try {
      streamed = await request.send().timeout(const Duration(seconds: 45));
    } catch (e) {
      throw Exception('STT network error: $e');
    }

    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode == 200) {
      try {
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        // Sarvam returns transcript in 'transcript' field
        final transcript = decoded['transcript'] as String? ?? '';
        return transcript.trim();
      } catch (_) {
        throw Exception('STT: failed to parse response JSON — $body');
      }
    } else if (streamed.statusCode == 400) {
      // Parse error detail if available
      String detail = body;
      try {
        final err = jsonDecode(body) as Map<String, dynamic>;
        detail =
            err['detail']?.toString() ?? err['message']?.toString() ?? body;
      } catch (_) {}
      throw Exception('STT bad request (400): $detail');
    } else if (streamed.statusCode == 401 || streamed.statusCode == 403) {
      throw Exception(
        'STT: Invalid or missing API key (${streamed.statusCode})',
      );
    } else if (streamed.statusCode == 429) {
      throw Exception(
        'STT: Rate limit exceeded — please wait a moment and try again.',
      );
    } else {
      throw Exception('STT error ${streamed.statusCode}: $body');
    }
  }

  // ── Chat / LLM (sarvam-m) ───────────────────────────────────────────────────
  /// Sends conversation history to sarvam-m and returns assistant reply.
  /// [messages] format: [{'role': 'user'|'assistant'|'system', 'content': '...'}]
  static Future<String> chat({
    required List<Map<String, String>> messages,
    required String langCode,
  }) async {
    const endpoint = '$_baseUrl/v1/chat/completions';

    // Prepend system prompt if not already present
    final fullMessages = <Map<String, String>>[];
    if (messages.isEmpty || messages.first['role'] != 'system') {
      fullMessages.add({'role': 'system', 'content': _systemPrompt(langCode)});
    }
    fullMessages.addAll(messages);

    final response = await http
        .post(
          Uri.parse(endpoint),
          headers: {
            'api-subscription-key': _apiKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'sarvam-m',
            'messages': fullMessages,
            'temperature': 0.3,
            'max_tokens': 500,
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = json['choices'] as List<dynamic>;
      if (choices.isNotEmpty) {
        final msg = choices.first['message'] as Map<String, dynamic>;
        return (msg['content'] as String? ?? '').trim();
      }
      return '';
    } else {
      throw Exception('LLM error ${response.statusCode}: ${response.body}');
    }
  }

  // ── Text-to-Speech (TTS) ────────────────────────────────────────────────────
  /// Converts [text] to speech using Sarvam `bulbul:v2`.
  /// Returns raw WAV bytes that can be written to a temp file and played.
  static Future<List<int>> textToSpeech({
    required String text,
    required String langCode,
  }) async {
    const endpoint = '$_baseUrl/text-to-speech';

    // Sarvam TTS limit: 500 chars per request for bulbul:v2
    final trimmed = text.length > 480 ? '${text.substring(0, 480)}...' : text;

    http.Response response;
    try {
      response = await http
          .post(
            Uri.parse(endpoint),
            headers: {
              'api-subscription-key': _apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'inputs': [trimmed],
              'target_language_code': langCode,
              'speaker': _speakerForLang(langCode),
              'model': 'bulbul:v2',
              'pace': 1.0,
              'speech_sample_rate': 22050,
              'enable_preprocessing': true,
              'output_audio_codec': 'wav',
            }),
          )
          .timeout(const Duration(seconds: 45));
    } catch (e) {
      throw Exception('TTS network error: $e');
    }

    if (response.statusCode == 200) {
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        // Response contains "audios" list of base64 strings
        final audios = decoded['audios'] as List<dynamic>?;
        if (audios != null && audios.isNotEmpty) {
          final b64 = audios.first as String;
          return base64Decode(b64);
        }
        throw Exception('TTS: no audio in response');
      } catch (e) {
        throw Exception(
          'TTS parse error: $e — body: ${response.body.substring(0, response.body.length.clamp(0, 200))}',
        );
      }
    } else if (response.statusCode == 429) {
      throw Exception('TTS: Rate limit exceeded.');
    } else {
      throw Exception(
        'TTS error ${response.statusCode}: ${response.body.substring(0, response.body.length.clamp(0, 300))}',
      );
    }
  }

  // ── Parse summary from LLM response ─────────────────────────────────────────
  /// Extracts the `<SUMMARY>...</SUMMARY>` JSON block from the AI's last message.
  static Map<String, dynamic>? parseSummary(String text) {
    final start = text.indexOf('<SUMMARY>');
    final end = text.indexOf('</SUMMARY>');
    if (start == -1 || end == -1) return null;
    try {
      final jsonStr = text.substring(start + 9, end).trim();
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
