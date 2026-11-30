import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Result of checking whether a document is a resume.
class ResumeInspection {
  const ResumeInspection({
    required this.isResume,
    required this.reason,
    required this.summary,
    required this.skills,
    required this.suggestedGoal,
  });

  final bool isResume;
  final String reason;
  final String summary;
  final List<String> skills;
  final String suggestedGoal;

  String get contextBlock {
    final skillLine = skills.isEmpty ? 'none listed' : skills.join(', ');
    return 'Summary: $summary\nSkills: $skillLine\nSuggested goal: $suggestedGoal';
  }
}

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

  /// Checks whether text or a file is a real resume. Empty content does not call the network.
  static Future<ResumeInspection> inspectResume({
    String? text,
    Uint8List? fileBytes,
    String mimeType = 'text/plain',
    String fileName = 'resume',
  }) async {
    final trimmed = text?.trim() ?? '';
    final bytes = fileBytes;
    if (trimmed.isEmpty && (bytes == null || bytes.isEmpty)) {
      return const ResumeInspection(
        isResume: false,
        reason:
            'This file is empty. Upload or paste a resume with education, skills, experience, or projects.',
        summary: '',
        skills: [],
        suggestedGoal: '',
      );
    }

    final prompt = '''
Decide whether this document is a real CV or resume.
A resume includes education, skills, work or project experience, or a professional summary.
Random notes, fact lists, and unrelated text are not resumes.
Return ONLY JSON:
{
  "isResume": false,
  "reason": "short reason",
  "summary": "one or two sentences, or empty when it is not a resume",
  "skills": ["Skill"],
  "suggestedGoal": "one career goal title, or empty when it is not a resume"
}
File name: $fileName
''';

    final parts = <Map<String, dynamic>>[
      {'text': trimmed.isEmpty ? prompt : '$prompt\n\nDocument text:\n$trimmed'},
    ];
    if (bytes != null && bytes.isNotEmpty && trimmed.isEmpty) {
      parts.add({
        'inline_data': {
          'mime_type': mimeType,
          'data': base64Encode(bytes),
        },
      });
    }

    final response = await _postWithRetry({
      'contents': [
        {'parts': parts},
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.1,
      },
    });

    if (response.statusCode != 200) {
      throw Exception('Resume check failed (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw Exception('Unexpected resume check');
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty || candidates.first is! Map) {
      throw Exception('No resume check');
    }
    final content = (candidates.first as Map)['content'];
    if (content is! Map) throw Exception('Resume check was empty');
    final responseParts = content['parts'];
    if (responseParts is! List ||
        responseParts.isEmpty ||
        responseParts.first is! Map) {
      throw Exception('Resume check was empty');
    }
    final rawText =
        (responseParts.first as Map)['text']?.toString().trim() ?? '';
    final cleaned = rawText
        .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '');
    final parsed = jsonDecode(cleaned);
    if (parsed is! Map || parsed['isResume'] is! bool) {
      throw Exception('Resume check was incomplete');
    }
    final rawSkills = parsed['skills'];
    return ResumeInspection(
      isResume: parsed['isResume'] as bool,
      reason: parsed['reason']?.toString() ?? '',
      summary: parsed['summary']?.toString() ?? '',
      skills: rawSkills is List
          ? [for (final skill in rawSkills.take(6)) skill.toString()]
          : const [],
      suggestedGoal: parsed['suggestedGoal']?.toString().trim() ?? '',
    );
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
  "isResume": true,
  "rejectionReason": "",
  "suggestedGoal": "One career goal that fits this CV",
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
If the file is not a CV or resume (it has no education, skills, experience, projects, or professional summary, such as random notes), set isResume to false, explain why in rejectionReason, and leave the other fields empty.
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

  /// Asks for exactly four phases. Throws on a missing key, network error, or bad JSON.
  static Future<List<Map<String, dynamic>>> generateRoadmapPhases({
    required String targetGoal,
    Map<String, dynamic>? cvProfile,
  }) async {
    final cvContext = cvProfile != null
        ? 'CV context: ${jsonEncode(cvProfile)}'
        : 'CV context: none.';
    final prompt =
        '''
Return ONLY valid JSON with this exact structure:
{
  "roadmapPhases": [
    {
      "id": "phase_1",
      "phaseTag": "PHASE 01",
      "duration": "Weeks 1-2",
      "title": "Short phase title",
      "detail": "One sentence about what to do.",
      "milestones": ["Milestone 1", "Milestone 2", "Milestone 3"]
    }
  ]
}
Create exactly 4 progressive phases for this target career goal: $targetGoal.
Use ids phase_1, phase_2, phase_3, and phase_4 in that order.
$cvContext
''';

    final response = await _postWithRetry({
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {'temperature': 0.4},
    });

    if (response.statusCode != 200) {
      throw Exception('Roadmap request failed (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw Exception('Unexpected roadmap response');
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty || candidates.first is! Map) {
      throw Exception('No roadmap response');
    }
    final content = (candidates.first as Map)['content'];
    if (content is! Map) throw Exception('Roadmap response was empty');
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty || parts.first is! Map) {
      throw Exception('Roadmap response was empty');
    }
    final rawText = (parts.first as Map)['text']?.toString().trim() ?? '';
    final cleaned = rawText
        .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '');
    final parsed = jsonDecode(cleaned);
    if (parsed is! Map) throw Exception('Roadmap JSON was not an object');
    final raw = parsed['roadmapPhases'];
    if (raw is! List) throw Exception('Roadmap phases missing');

    final phases = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (phases.length == 4) break;
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final n = phases.length + 1;
      final milestones = map['milestones'];
      phases.add({
        'id': 'phase_$n',
        'phaseTag': map['phaseTag']?.toString() ?? 'PHASE 0$n',
        'duration': map['duration']?.toString() ?? '2 Weeks',
        'title': map['title']?.toString() ?? 'Phase $n',
        'detail': map['detail']?.toString() ?? '',
        'milestones': milestones is List
            ? [for (final step in milestones) step.toString()]
            : <String>[
                'Practice the core skill',
                'Finish a small project',
                'Review what you learned',
              ],
      });
    }
    if (phases.length != 4) {
      throw Exception('Expected 4 roadmap phases');
    }
    return phases;
  }

  /// Powers the Contextual AI Career Advisor modal with live responses.
  static Future<String> askCareerAdvisor({
    required String careerTrack,
    required int futureProofIndex,
    required String userMessage,
    Map<String, dynamic>? cvProfile,
    String? resumeSummary,
  }) async {
    final profileContext = cvProfile != null
        ? 'Student CV Context: ${jsonEncode(cvProfile)}'
        : 'Student CV Context: Not uploaded yet.';
    final attached = resumeSummary != null && resumeSummary.trim().isNotEmpty
        ? 'Attached resume summary:\n${resumeSummary.trim()}'
        : '';

    final systemPrompt =
        '''
You are the PathFinder Contextual AI Career Advisor.
Active Career Track: $careerTrack (Future-Proof Index: $futureProofIndex%).
$profileContext
$attached

Reply in a medium length that is easy to scan. Use either 3 or 4 short bullet points, or 3 concise monthly/phase blocks. Each bullet or block is one or two sentences. You may use **bold** only for a short title at the start of a bullet. Do not write long paragraphs or nested lists.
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
