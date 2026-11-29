import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class GeminiService {
  /// Passed at build/run time via `--dart-define=GEMINI_API_KEY=...`
  /// (never hardcoded in source control).
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// Optional Firebase Cloud Function proxy URL via `--dart-define=GEMINI_PROXY_URL=...`
  /// so the Gemini API key stays strictly on the server.
  static const String _proxyUrl = String.fromEnvironment('GEMINI_PROXY_URL');

  static const List<String> _models = [
    'gemini-flash-lite-latest',
    'gemini-3.8-flash',
    'gemini-flash-latest',
  ];

  static Uri _endpointFor(String model) => Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_apiKey',
      );

  /// Sends a POST request to Gemini (via Cloud Function proxy if configured,
  /// otherwise directly with `--dart-define=GEMINI_API_KEY=...`).
  static Future<http.Response> _postWithRetry(
    Map<String, dynamic> payload,
  ) async {
    if (_proxyUrl.isNotEmpty) {
      return http
          .post(
            Uri.parse(_proxyUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'payload': payload, 'models': _models}),
          )
          .timeout(const Duration(seconds: 25));
    }

    if (_apiKey.isEmpty) {
      throw Exception(
        'Missing GEMINI_API_KEY. Run with --dart-define=GEMINI_API_KEY=YOUR_KEY '
        'or configure --dart-define=GEMINI_PROXY_URL=YOUR_FUNCTION_URL.',
      );
    }

    final body = jsonEncode(payload);
    http.Response? lastResponse;
    Object? lastError;

    for (final model in _models) {
      try {
        final response = await http
            .post(
              _endpointFor(model),
              headers: {'Content-Type': 'application/json'},
              body: body,
            )
            .timeout(const Duration(seconds: 20));

        if (response.statusCode == 200) {
          return response;
        }

        lastResponse = response;
        final isRetryable = response.statusCode == 503 ||
            response.statusCode == 429 ||
            response.statusCode == 404;
        if (!isRetryable) {
          return response;
        }
      } catch (e) {
        lastError = e;
      }
    }

    if (lastResponse != null) return lastResponse;
    throw Exception('All Gemini models failed: $lastError');
  }

  /// Analyzes a student's uploaded CV (PDF or TXT) in real time and returns structured JSON.
  static Future<Map<String, dynamic>> analyzeResume({
    required Uint8List fileBytes,
    required String mimeType,
    required String fileName,
  }) async {
    final base64File = base64Encode(fileBytes);

    const prompt = '''
You are an expert technical career counselor and ATS resume analyzer.
Analyze the attached student CV/resume thoroughly and return ONLY a valid JSON object with this exact structure:
{
  "studentName": "string",
  "educationSummary": "string (degree, university, current semester/year if present)",
  "careerFitScore": 85,
  "extractedSkills": ["Skill 1", "Skill 2"],
  "skillGaps": ["Missing Skill 1", "Missing Skill 2"],
  "recommendedTracks": [
    {
      "title": "Career Track Title",
      "matchPercentage": 90,
      "futureProofIndex": 93,
      "reason": "1-2 sentence explanation tied directly to the student's CV"
    }
  ],
  "immediateActionItems": [
    "Actionable step 1",
    "Actionable step 2",
    "Actionable step 3"
  ],
  "roadmapPhases": [
    {
      "id": "phase_1",
      "phaseTag": "PHASE 01",
      "duration": "Weeks 1–2",
      "title": "Field-specific foundation phase title",
      "detail": "1 sentence tailored to the student's CV and target field.",
      "milestones": ["Milestone 1", "Milestone 2", "Milestone 3"]
    }
  ]
}
(Include 4 progressive roadmapPhases tailored strictly to the student's CV domain and skill gaps.)
''';

    final response = await _postWithRetry({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {'mime_type': mimeType, 'data': base64File},
            },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.3,
      },
    });

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini CV analysis failed (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>;
    final content = candidates[0]['content'] as Map<String, dynamic>;
    final parts = content['parts'] as List<dynamic>;
    final rawText = (parts[0]['text'] as String).trim();
    final cleaned = rawText
        .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '');
    return jsonDecode(cleaned) as Map<String, dynamic>;
  }

  /// Powers the Contextual AI Career Advisor modal with live responses.
  static Future<String> askCareerAdvisor({
    required String careerTrack,
    required int futureProofIndex,
    required String userMessage,
    Map<String, dynamic>? cvProfile,
  }) async {
    final profileContext = cvProfile != null
        ? 'Student CV Context: ${jsonEncode(cvProfile)}'
        : 'Student CV Context: Not uploaded yet.';

    final systemPrompt =
        '''
You are the PathFinder Contextual AI Career Advisor.
Active Career Track: $careerTrack (Future-Proof Index: $futureProofIndex%).
$profileContext

Provide concise, practical, bullet-pointed guidance tailored specifically to this career track and the student's profile. Keep responses under 180 words and use clear bullet points.
''';

    final response = await _postWithRetry({
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': userMessage},
          ],
        },
      ],
      'generationConfig': {'temperature': 0.6},
    });

    if (response.statusCode != 200) {
      throw Exception(
        'Advisor error (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>;
    final content = candidates[0]['content'] as Map<String, dynamic>;
    final parts = content['parts'] as List<dynamic>;
    return parts[0]['text'] as String;
  }

  /// Evaluates Career Fit & Future-Proof Index against current 2026 tech market
  /// demand using Gemini AI, with a deterministic fallback if offline.
  static Future<Map<String, dynamic>> evaluateMarketMetrics({
    required String careerGoal,
    required int completedPhasesCount,
    required int totalPhases,
    Map<String, dynamic>? cvProfile,
    List<String>? assessmentSummary,
  }) async {
    final cvContext = cvProfile != null
        ? 'CV Profile: ${jsonEncode(cvProfile)}'
        : 'CV Profile: Not uploaded yet.';
    final assessmentContext =
        (assessmentSummary != null && assessmentSummary.isNotEmpty)
        ? 'Diagnostic Assessment Responses:\n${assessmentSummary.join('\n')}'
        : 'Diagnostic Assessment Responses: Not submitted in this session.';

    final prompt =
        '''
You are a 2026 tech job-market intelligence engine.
Evaluate the student's Career Fit Score (0-100) and AI Future-Proof Index (0-100) against current 2026 hiring demand, AI automation resilience, and required skills.

IMPORTANT:
- Look closely at the student's Diagnostic Assessment answers to identify the target field they chose (e.g., Mobile Apps, Data Science & AI, Websites & Full-Stack, Cloud & Backend, Cybersecurity).
- Compare that chosen field with their uploaded CV (if present).
- If their CV is in a DIFFERENT field than their diagnostic answers (for example, CV shows web/mobile skills but they answered Data Science or Cybersecurity), score Career Fit honestly to reflect the transition gap, and tailor ALL skillGaps, immediateActionItems, and recommendedTracks specifically to bridge from their CV into the field they chose!
- Keep wording clear and beginner-friendly.

Target Career Goal: $careerGoal
Roadmap Progress: $completedPhasesCount of $totalPhases phases completed.
$cvContext
$assessmentContext

Return ONLY valid JSON with this exact structure:
{
  "careerFitScore": 82,
  "futureProofIndex": 88,
  "marketSummary": "1-2 concise sentences explaining how these scores reflect current 2026 market demand and any gap between their CV and chosen field.",
  "recommendedTracks": [
    {
      "title": "Recommended Field Title matching their diagnostic & CV",
      "matchPercentage": 82,
      "futureProofIndex": 88,
      "reason": "1-2 clear sentences explaining how their CV and answers align with this track."
    }
  ],
  "skillGaps": ["Gap 1 tailored to chosen field", "Gap 2", "Gap 3"],
  "immediateActionItems": ["Beginner-friendly step 1 for chosen field", "Step 2", "Step 3"]
}
''';

    try {
      final response = await _postWithRetry({
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'temperature': 0.25,
        },
      });

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>;
        final content = candidates[0]['content'] as Map<String, dynamic>;
        final parts = content['parts'] as List<dynamic>;
        final rawText = (parts[0]['text'] as String).trim();
        final cleaned = rawText
            .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
            .replaceFirst(RegExp(r'\s*```$'), '');
        final parsed = jsonDecode(cleaned) as Map<String, dynamic>;
        return {
          'careerFitScore': _clampScore(parsed['careerFitScore'], 76),
          'futureProofIndex': _clampScore(parsed['futureProofIndex'], 84),
          'marketSummary':
              parsed['marketSummary']?.toString() ??
              'Calibrated against 2026 tech hiring demand.',
          if (parsed['skillGaps'] is List) 'skillGaps': parsed['skillGaps'],
          if (parsed['immediateActionItems'] is List)
            'immediateActionItems': parsed['immediateActionItems'],
          if (parsed['recommendedTracks'] is List)
            'recommendedTracks': parsed['recommendedTracks'],
        };
      }
    } catch (_) {
      // Fall through to deterministic market scoring algorithm below.
    }

    return _fallbackMarketMetrics(
      careerGoal: careerGoal,
      completedPhasesCount: completedPhasesCount,
      totalPhases: totalPhases,
      cvProfile: cvProfile,
      assessmentSummary: assessmentSummary,
    );
  }

  static int _clampScore(Object? value, int fallback) {
    if (value is int) return value.clamp(35, 99);
    if (value is num) return value.round().clamp(35, 99);
    return fallback;
  }

  /// Deterministic market-weighted scoring fallback when Gemini is unreachable.
  static Map<String, dynamic> _fallbackMarketMetrics({
    required String careerGoal,
    required int completedPhasesCount,
    required int totalPhases,
    Map<String, dynamic>? cvProfile,
    List<String>? assessmentSummary,
  }) {
    final answersText = (assessmentSummary ?? const []).join(' ').toLowerCase();
    final combinedField = '$careerGoal $answersText'.toLowerCase();
    final skills = cvProfile?['extractedSkills'];
    final skillStrings = skills is List
        ? [for (final s in skills) s.toString().toLowerCase()]
        : <String>[];
    final skillCount = skillStrings.length;
    final phaseBonus = totalPhases > 0
        ? ((completedPhasesCount / totalPhases) * 14).round()
        : 0;

    // Match CV skills against the field selected in the diagnostic.
    final List<String> fieldKeywords;
    final String fieldTitle;
    if (answersText.contains('data science')) {
      fieldTitle = 'Data Science & Predictive Analytics';
      fieldKeywords = ['python', 'sql', 'pandas', 'ml', 'data', 'statistics'];
    } else if (answersText.contains('cybersecurity')) {
      fieldTitle = 'Cybersecurity & Cloud Defense';
      fieldKeywords = ['security', 'network', 'linux', 'owasp', 'iam', 'bash'];
    } else if (answersText.contains('cloud')) {
      fieldTitle = 'Cloud & Backend Engineering';
      fieldKeywords = ['cloud', 'docker', 'aws', 'firebase', 'api', 'sql'];
    } else if (answersText.contains('websites') ||
        answersText.contains('full-stack')) {
      fieldTitle = 'Full-Stack Web Engineering';
      fieldKeywords = ['react', 'node', 'typescript', 'sql', 'html', 'css'];
    } else if (answersText.contains('mobile')) {
      fieldTitle = 'Cross-Platform Mobile Engineering';
      fieldKeywords = ['flutter', 'dart', 'android', 'ios', 'firebase'];
    } else {
      fieldTitle = careerGoal;
      fieldKeywords = ['ai', 'cloud', 'python', 'flutter', 'sql', 'data'];
    }

    final matchedSkills = skillStrings
        .where((s) => fieldKeywords.any((k) => s.contains(k)))
        .length;
    final cvBonus = skillCount == 0
        ? 0
        : (matchedSkills > 0 ? (matchedSkills * 5).clamp(4, 16) : 2);
    final assessmentBonus = (assessmentSummary?.isNotEmpty ?? false) ? 5 : 0;

    final highDemandKeywords = [
      'ai',
      'ml',
      'cloud',
      'cyber',
      'data',
      'flutter',
      'full-stack',
      'devops',
    ];
    final marketDemandBoost =
        highDemandKeywords.any(combinedField.contains) ? 8 : 3;

    final fit = (60 + phaseBonus + cvBonus + assessmentBonus).clamp(45, 96);
    final future =
        (68 + marketDemandBoost + (phaseBonus ~/ 2) + (cvBonus ~/ 2))
            .clamp(55, 98);

    final mismatchNote = (skillCount > 0 && matchedSkills == 0)
        ? 'Your uploaded CV focuses on other skills, so transitioning into $fieldTitle will require building core foundations first.'
        : 'Calibrated for $fieldTitle ($skillCount CV skills, $completedPhasesCount/$totalPhases roadmap phases).';

    return {
      'careerFitScore': fit,
      'futureProofIndex': future,
      'marketSummary': mismatchNote,
      'recommendedTracks': [
        {
          'title': fieldTitle,
          'matchPercentage': fit,
          'futureProofIndex': future,
          'reason': mismatchNote,
        },
      ],
    };
  }
}
