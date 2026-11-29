import 'package:flutter/material.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/screens/login_screen.dart';
import 'package:pathfinder_ai/services/auth_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';
import 'package:pathfinder_ai/widgets/resume_upload_sheet.dart';
import 'package:pathfinder_ai/widgets/score_gauge.dart';

/// Scholar Identity Profile: CV-synced identity, live career snapshot,
/// extracted CV skills, target goal editor, and persistent focus domains.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.goal,
    required this.onGoalSaved,
    this.careerFit,
    this.futureProof,
    this.completedPhasesCount = 0,
    this.focusDomains = const [],
    this.onFocusDomainsChanged,
    this.activeResumeName,
    this.cvProfile,
    this.onResumeUpdated,
    this.onCvAnalyzed,
  });

  final String goal;
  final Future<String?> Function(String goal) onGoalSaved;
  final int? careerFit;
  final int? futureProof;
  final int completedPhasesCount;
  final List<String> focusDomains;
  final ValueChanged<List<String>>? onFocusDomainsChanged;
  final String? activeResumeName;
  final Map<String, dynamic>? cvProfile;
  final ValueChanged<String>? onResumeUpdated;
  final void Function(String fileName, Map<String, dynamic> analysis)?
      onCvAnalyzed;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _goalController;
  late Set<String> _selectedTags;
  bool _savingGoal = false;

  @override
  void initState() {
    super.initState();
    _goalController = TextEditingController(text: widget.goal);
    _selectedTags = _initialTags();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.goal != widget.goal &&
        _goalController.text != widget.goal) {
      _goalController.text = widget.goal;
    }
    if (oldWidget.focusDomains != widget.focusDomains ||
        oldWidget.cvProfile != widget.cvProfile) {
      _selectedTags = _initialTags();
    }
  }

  Set<String> _initialTags() {
    if (widget.focusDomains.isNotEmpty) {
      return widget.focusDomains.toSet();
    }
    final contextText =
        '${widget.goal} ${widget.cvProfile?['recommendedTracks'] ?? ''} ${widget.cvProfile?['extractedSkills'] ?? ''}'
            .toLowerCase();
    final matched = <String>{};
    if (contextText.contains('data science') ||
        contextText.contains('pandas') ||
        contextText.contains('analytics')) {
      matched.add('Data Science');
    }
    if (contextText.contains('ai') || contextText.contains('llm')) {
      matched.add('AI & LLMs');
    }
    if (contextText.contains('flutter') || contextText.contains('mobile')) {
      matched.add('Mobile Apps');
    }
    if (contextText.contains('cloud') || contextText.contains('devops')) {
      matched.add('Cloud & DevOps');
    }
    if (contextText.contains('cyber') || contextText.contains('security')) {
      matched.add('Cybersecurity');
    }
    if (contextText.contains('web') || contextText.contains('full-stack')) {
      matched.add('Full-Stack Web');
    }
    return matched;
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  String _resolvedEmail() {
    return AuthService.currentUser?.email ?? DummyUser.email;
  }

  String _resolvedName() {
    final cvName = widget.cvProfile?['studentName']?.toString().trim();
    if (cvName != null &&
        cvName.isNotEmpty &&
        cvName.toLowerCase() != 'string') {
      return cvName;
    }
    final email = AuthService.currentUser?.email;
    if (email != null && email.contains('@')) {
      final prefix = email.split('@').first;
      if (prefix.isNotEmpty) {
        return prefix[0].toUpperCase() + prefix.substring(1);
      }
    }
    return DummyUser.name;
  }

  Future<void> _save() async {
    setState(() => _savingGoal = true);
    final error = await widget.onGoalSaved(_goalController.text.trim());
    if (!mounted) return;
    setState(() => _savingGoal = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Career trajectory goal saved.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            error == null ? AppColors.primaryLight : AppColors.error,
      ),
    );
  }

  Future<void> _logout() async {
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = _resolvedName();
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'S';
    final rawSkills = widget.cvProfile?['extractedSkills'];
    final extractedSkills = rawSkills is List
        ? [for (final s in rawSkills) s.toString()]
        : const <String>[];
    final totalPhases = resolveRoadmapPhases(
      cvProfile: widget.cvProfile,
      careerGoal: widget.goal,
    ).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 108),
      children: [
        // 1. Scholar Identity & Career Snapshot Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: AppColors.cyanAccentGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _resolvedEmail(),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        if (widget.cvProfile?['educationSummary'] != null &&
                            widget.cvProfile!['educationSummary']
                                .toString()
                                .trim()
                                .isNotEmpty) ...[
                          const SizedBox(height: 8),
                          StatusPill(
                            label: widget.cvProfile!['educationSummary']
                                .toString(),
                            backgroundColor: AppColors.surfaceMuted,
                            textColor: AppColors.primary,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _SnapshotStat(
                      label: 'CAREER FIT',
                      value: widget.careerFit != null
                          ? '${widget.careerFit}%'
                          : '--',
                      color: AppColors.primary,
                    ),
                    Container(width: 1, height: 28, color: AppColors.border),
                    _SnapshotStat(
                      label: 'FUTURE-PROOF',
                      value: widget.futureProof != null
                          ? '${widget.futureProof}%'
                          : '--',
                      color: AppColors.secondary,
                    ),
                    Container(width: 1, height: 28, color: AppColors.border),
                    _SnapshotStat(
                      label: 'ROADMAP',
                      value: '${widget.completedPhasesCount}/$totalPhases',
                      color: AppColors.amber,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Resume Vault Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Active Resume Vault',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.activeResumeName ?? 'No CV uploaded yet',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => showResumeIngestionSheet(
                  context,
                  careerFit: widget.careerFit,
                  futureProof: widget.futureProof,
                  onResumeSelected: (val) => widget.onResumeUpdated?.call(val),
                  onCvAnalyzed: widget.onCvAnalyzed,
                ),
                child: Text(
                  widget.activeResumeName == null ? 'Upload' : 'Replace',
                ),
              ),
            ],
          ),
        ),
        if (extractedSkills.isNotEmpty) ...[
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
                  'Verified CV Skills',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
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
        const SizedBox(height: 14),

        // 3. Target Career Trajectory Editor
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
                'Target Career Trajectory Goal',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Displayed on your Dashboard and used to calibrate your Roadmap and Market Scores.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _goalController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Describe your target career role...',
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _savingGoal ? null : _save,
                child: _savingGoal
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.primaryDark,
                        ),
                      )
                    : const Text('Save Trajectory Goal'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Domain Focus Tags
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
                'Focus Domains',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in preferenceTags)
                    FilterChip(
                      label: Text(tag),
                      selected: _selectedTags.contains(tag),
                      selectedColor: AppColors.primaryLight,
                      checkmarkColor: AppColors.primary,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTags.add(tag);
                          } else {
                            _selectedTags.remove(tag);
                          }
                        });
                        widget.onFocusDomainsChanged
                            ?.call(_selectedTags.toList());
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 5. Sign Out
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded, color: AppColors.error),
          label: const Text(
            'Sign Out',
            style: TextStyle(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}

class _SnapshotStat extends StatelessWidget {
  const _SnapshotStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
