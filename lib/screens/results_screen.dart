import 'package:flutter/material.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';
import 'package:pathfinder_ai/widgets/score_gauge.dart';

import '../services/gemini_service.dart';

/// Displays Career Fit & AI Future-Proof telemetry report, skill gaps,
/// pivot steps, and launches [ContextualAdvisorSheet].
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.careerFit,
    required this.futureProof,
    this.analyzedResumeName,
    this.cvProfile,
  });

  final int? careerFit;
  final int? futureProof;
  final String? analyzedResumeName;
  final Map<String, dynamic>? cvProfile;

  List<String> _stringList(String key, List<String> fallback) {
    final raw = cvProfile?[key];
    if (raw is List && raw.isNotEmpty) {
      return [for (final item in raw) item.toString()];
    }
    return fallback;
  }

  void _openAdvisor(BuildContext context) {
    final tracks = cvProfile?['recommendedTracks'];
    final topTrack =
        tracks is List && tracks.isNotEmpty && tracks.first is Map
            ? (tracks.first['title']?.toString() ??
                'Future-Proof Mobile & Cloud Engineering')
            : 'Future-Proof Mobile & Cloud Engineering';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => ContextualAdvisorSheet(
        careerTrack: topTrack,
        futureProofIndex: futureProof ?? 80,
        cvProfile: cvProfile,
        suggestedPrompts: const [
          'What is my highest-impact next step this week?',
          'How do I close my top skill gaps for internships?',
          'Which portfolio project will boost my Future-Proof Index?',
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasData =
        careerFit != null && futureProof != null || cvProfile != null;
    final extractedSkills = _stringList('extractedSkills', const []);
    final gaps = _stringList('skillGaps', skillGaps);
    final actions = _stringList('immediateActionItems', pivotBridgeSteps);
    final studentName = cvProfile?['studentName']?.toString();
    final education = cvProfile?['educationSummary']?.toString();
    final rawTracks = cvProfile?['recommendedTracks'];
    final tracks = rawTracks is List
        ? [
            for (final item in rawTracks)
              if (item is Map) Map<String, dynamic>.from(item),
          ]
        : <Map<String, dynamic>>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostic Telemetry Report'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        children: [
          if (analyzedResumeName != null && analyzedResumeName!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Analyzed CV: $analyzedResumeName',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        if (studentName != null && studentName.isNotEmpty)
                          Text(
                            education != null && education.isNotEmpty
                                ? '$studentName • $education'
                                : studentName,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StatusPill(
                  label: 'CAREER FIT COMPASS',
                  backgroundColor: AppColors.surfaceMuted,
                  textColor: AppColors.primary,
                  icon: Icons.explore_rounded,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ScoreGauge(
                      score: careerFit,
                      label: 'Career Fit',
                      subtitle:
                          cvProfile != null ? 'Gemini CV Score' : 'Profile match',
                      accentColor: AppColors.primary,
                    ),
                    Container(width: 1, height: 110, color: AppColors.border),
                    ScoreGauge(
                      score: futureProof,
                      label: 'Future-Proof',
                      subtitle: 'AI resilience',
                      accentColor: AppColors.secondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!hasData) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No Telemetry Data Yet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Upload your CV on the Command dashboard or complete the Diagnostic Assessment to generate your personalized skill gaps, career tracks, and action plan.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
          if (extractedSkills.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Extracted CV Skills',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final skill in extractedSkills)
                        StatusPill(
                          label: skill,
                          backgroundColor: AppColors.primaryLight,
                          textColor: AppColors.primary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (tracks.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI-Recommended Career Tracks',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  for (final track in tracks) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  track['title']?.toString() ?? 'Career Track',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusPill(
                                label:
                                    '${track['matchPercentage'] ?? careerFit}% MATCH',
                                backgroundColor: AppColors.primaryLight,
                                textColor: AppColors.primary,
                              ),
                            ],
                          ),
                          if (track['reason'] != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              track['reason'].toString(),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Key Skill Gaps',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                ...gaps.map(
                  (gap) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.amber,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            gap,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.compare_arrows_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cvProfile != null
                            ? 'Career Pivot Bridge'
                            : 'Career Pivot Bridge (Recommended Steps)',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Stepping-stone transition plan from your current baseline to your target role.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                ...actions.map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            step,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ],
          ElevatedButton.icon(
            onPressed: () => _openAdvisor(context),
            icon: const Icon(Icons.auto_awesome_rounded),
            label: const Text('Ask Contextual AI Career Advisor'),
          ),
        ],
      ),
    );
  }
}

class ContextualAdvisorSheet extends StatefulWidget {
  final String careerTrack;
  final int futureProofIndex;
  final List<String> suggestedPrompts;
  final Map<String, dynamic>? cvProfile;

  const ContextualAdvisorSheet({
    super.key,
    required this.careerTrack,
    required this.futureProofIndex,
    required this.suggestedPrompts,
    this.cvProfile,
  });

  @override
  State<ContextualAdvisorSheet> createState() => _ContextualAdvisorSheetState();
}

class _ContextualAdvisorSheetState extends State<ContextualAdvisorSheet> {
  final TextEditingController _questionController = TextEditingController();
  bool _isLoading = false;
  String? _selectedPrompt;
  String _advisorResponse = '';

  @override
  void initState() {
    super.initState();
    if (widget.suggestedPrompts.isNotEmpty) {
      _queryAdvisor(widget.suggestedPrompts.first);
    }
  }

  Future<void> _queryAdvisor(String prompt) async {
    if (prompt.trim().isEmpty || _isLoading) return;

    setState(() {
      _selectedPrompt = prompt;
      _isLoading = true;
    });

    try {
      final reply = await GeminiService.askCareerAdvisor(
        careerTrack: widget.careerTrack,
        futureProofIndex: widget.futureProofIndex,
        userMessage: prompt,
        cvProfile: widget.cvProfile,
      );

      if (!mounted) return;
      setState(() {
        _advisorResponse = reply;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _advisorResponse = 'Could not reach AI advisor right now ($e).';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: bottomInset + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppColors.cyanAccentGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Contextual AI Career Advisor',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        widget.careerTrack,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'SUGGESTED CONTEXTUAL PROMPTS',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ...widget.suggestedPrompts.map((prompt) {
              final selected = _selectedPrompt == prompt;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => _queryAdvisor(prompt),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primaryLight
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      prompt,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected ? AppColors.primary : AppColors.text,
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Advisor Guidance',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else
                    Text(
                      _advisorResponse,
                      style: const TextStyle(height: 1.45, fontSize: 13),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _questionController,
                    decoration: const InputDecoration(
                      hintText: 'Ask a follow-up about this career track...',
                    ),
                    onSubmitted: (val) {
                      _queryAdvisor(val);
                      _questionController.clear();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      final text = _questionController.text;
                      _questionController.clear();
                      _queryAdvisor(text);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(54, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    child: const Icon(Icons.send_rounded),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
