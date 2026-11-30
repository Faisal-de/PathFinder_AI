import 'package:flutter/material.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/services/gemini_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';
import 'package:pathfinder_ai/widgets/advisor_chat_bar.dart';
import 'package:pathfinder_ai/widgets/advisor_guidance_panel.dart';
import 'package:pathfinder_ai/widgets/score_gauge.dart';

/// Interactive Career Track Explorer & Live Contextual Gemini Advisor.
class ExplorerScreen extends StatefulWidget {
  const ExplorerScreen({
    super.key,
    this.cvProfile,
    this.savingGoalTitle,
    this.onSetTargetGoal,
    this.onUseSuggestedGoal,
  });

  final Map<String, dynamic>? cvProfile;
  final String? savingGoalTitle;
  final Future<void> Function(String roleTitle)? onSetTargetGoal;
  final Future<void> Function(String goal)? onUseSuggestedGoal;

  @override
  State<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends State<ExplorerScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const _categories = [
    'All',
    'Data Science',
    'AI & Data',
    'Mobile & Flutter',
    'Cloud & DevOps',
    'Cybersecurity',
    'Full-Stack',
    'UI/UX & Product',
  ];

  List<CareerTrack> get _filteredTracks {
    return careerTracks.where((track) {
      final matchesCat =
          _selectedCategory == 'All' || track.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          track.title.toLowerCase().contains(q) ||
          track.summary.toLowerCase().contains(q) ||
          track.coreSkills.any((s) => s.toLowerCase().contains(q));
      return matchesCat && matchesQuery;
    }).toList();
  }

  void _openContextualAdvisor(CareerTrack track) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ContextualAdvisorSheet(
        track: track,
        cvProfile: widget.cvProfile,
        onUseSuggestedGoal: widget.onUseSuggestedGoal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracks = _filteredTracks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 108),
      children: [
        TextField(
          onChanged: (val) => setState(() => _searchQuery = val),
          decoration: const InputDecoration(
            hintText: 'Search roles, Flutter, Cloud, AI, electives...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final selected = _selectedCategory == cat;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        if (tracks.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Text(
                'No career tracks match your search filter.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),

        for (final track in tracks) ...[
          _CareerTrackDossier(
            track: track,
            savingGoalTitle: widget.savingGoalTitle,
            onAskAdvisor: () => _openContextualAdvisor(track),
            onSetTargetGoal: widget.onSetTargetGoal == null
                ? null
                : () => widget.onSetTargetGoal!(track.title),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _CareerTrackDossier extends StatelessWidget {
  const _CareerTrackDossier({
    required this.track,
    required this.onAskAdvisor,
    this.savingGoalTitle,
    this.onSetTargetGoal,
  });

  final CareerTrack track;
  final VoidCallback onAskAdvisor;
  final String? savingGoalTitle;
  final VoidCallback? onSetTargetGoal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(track.icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusPill(
                          label: 'FIT ${track.fitScore}%',
                          backgroundColor: AppColors.primaryLight,
                          textColor: AppColors.primary,
                        ),
                        StatusPill(
                          label: 'RESILIENCE ${track.futureProofScore}%',
                          backgroundColor: AppColors.secondaryLight,
                          textColor: AppColors.secondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            track.summary,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final skill in track.coreSkills)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    skill,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ELECTIVES: ${track.recommendedElectives.join(' • ')}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.amber,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'FYP Idea: ${track.fypIdea}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAskAdvisor,
              icon: const Icon(
                Icons.auto_awesome_rounded,
                size: 17,
                color: AppColors.primary,
              ),
              label: const Text('Open Contextual AI Advisor'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: savingGoalTitle != null ? null : onSetTargetGoal,
              icon: savingGoalTitle == track.title
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.primary,
                      ),
                    )
                  : const Icon(Icons.flag_rounded, size: 17),
              label: Text(
                savingGoalTitle == track.title
                    ? 'Saving goal...'
                    : 'Set Target Goal',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContextualAdvisorSheet extends StatefulWidget {
  const _ContextualAdvisorSheet({
    required this.track,
    this.cvProfile,
    this.onUseSuggestedGoal,
  });

  final CareerTrack track;
  final Map<String, dynamic>? cvProfile;
  final Future<void> Function(String goal)? onUseSuggestedGoal;

  @override
  State<_ContextualAdvisorSheet> createState() =>
      _ContextualAdvisorSheetState();
}

class _ContextualAdvisorSheetState extends State<_ContextualAdvisorSheet> {
  final _controller = TextEditingController();
  late String _selectedQuestion;
  String _advisorResponse = '';
  String? _resumeContext;
  String? _suggestedGoal;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedQuestion = widget.track.advisorPrompts.first;
    _askQuestion(_selectedQuestion);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _askQuestion(String q) async {
    final trimmed = q.trim();
    if (trimmed.isEmpty || _isLoading) return;
    setState(() {
      _selectedQuestion = trimmed;
      _isLoading = true;
      _controller.clear();
    });

    try {
      final reply = await GeminiService.askCareerAdvisor(
        careerTrack: widget.track.title,
        futureProofIndex: widget.track.futureProofScore,
        userMessage: trimmed,
        cvProfile: widget.cvProfile,
        resumeSummary: _resumeContext,
      );
      if (!mounted) return;
      setState(() {
        _advisorResponse = reply;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _advisorResponse =
            'Unable to reach Gemini AI right now.\n\nDetails: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    size: 20,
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
                        widget.track.title,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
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
            for (final prompt in widget.track.advisorPrompts)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  onTap: () => _askQuestion(prompt),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedQuestion == prompt
                          ? AppColors.primaryLight
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedQuestion == prompt
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      prompt,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _selectedQuestion == prompt
                            ? AppColors.primary
                            : AppColors.text,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            AdvisorGuidancePanel(
              response: _advisorResponse,
              isLoading: _isLoading,
              onClear: () => setState(() => _advisorResponse = ''),
            ),
            if (widget.onUseSuggestedGoal != null &&
                _suggestedGoal != null &&
                _suggestedGoal!.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      widget.onUseSuggestedGoal!(_suggestedGoal!),
                  child: const Text('Use suggested goal'),
                ),
              ),
            const SizedBox(height: 14),
            AdvisorChatBar(
              controller: _controller,
              enabled: !_isLoading,
              onSend: _askQuestion,
              onChecked: (inspection) {
                setState(() {
                  _advisorResponse = resumeGuidanceText(inspection);
                  _resumeContext = inspection.isResume
                      ? inspection.contextBlock
                      : null;
                  _suggestedGoal = inspection.isResume
                      ? inspection.suggestedGoal
                      : null;
                });
              },
              onCleared: () {
                setState(() {
                  _resumeContext = null;
                  _suggestedGoal = null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
