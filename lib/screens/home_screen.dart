import 'package:flutter/material.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/screens/results_screen.dart';
import 'package:pathfinder_ai/services/auth_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';
import 'package:pathfinder_ai/widgets/resume_upload_sheet.dart';
import 'package:pathfinder_ai/widgets/score_gauge.dart';

/// Obsidian Bento Command Dashboard.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.goal,
    required this.careerFit,
    required this.futureProof,
    required this.onOpenTab,
    this.completedPhasesCount = 0,
    this.activeResumeName,
    this.cvProfile,
    this.marketSummary,
    this.isSyncingMarket = false,
    this.onSyncMarket,
    this.onResumeUpdated,
    this.onCvAnalyzed,
  });

  final String goal;
  final int? careerFit;
  final int? futureProof;
  final ValueChanged<int> onOpenTab;
  final int completedPhasesCount;
  final String? activeResumeName;
  final Map<String, dynamic>? cvProfile;
  final String? marketSummary;
  final bool isSyncingMarket;
  final VoidCallback? onSyncMarket;
  final ValueChanged<String>? onResumeUpdated;
  final void Function(String fileName, Map<String, dynamic> analysis)?
      onCvAnalyzed;

  void _openResults(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          careerFit: careerFit,
          futureProof: futureProof,
          analyzedResumeName: activeResumeName,
          cvProfile: cvProfile,
        ),
      ),
    );
  }

  String _displayUserName() {
    final cvName = cvProfile?['studentName']?.toString().trim();
    if (cvName != null && cvName.isNotEmpty && cvName.toLowerCase() != 'string') {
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

  @override
  Widget build(BuildContext context) {
    final goalText = goal.trim().isEmpty ? starterCareerGoal : goal;
    final totalPhases = roadmapPhases.length;
    final roadmapRatio = totalPhases == 0
        ? 0.0
        : (completedPhasesCount / totalPhases).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 108),
      children: [
        // 1. Scholar Greeting Strip
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, ${_displayUserName()}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                  if (cvProfile?['educationSummary'] != null &&
                      cvProfile!['educationSummary']
                          .toString()
                          .trim()
                          .isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      cvProfile!['educationSummary'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            StatusPill(
              label: 'ACTIVE',
              backgroundColor: AppColors.primaryLight,
              textColor: AppColors.primary,
              icon: Icons.bolt_rounded,
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 2. Primary Bento Telemetry Panel (Dual Gauges)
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
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const StatusPill(
                    label: 'CAREER TELEMETRY',
                    backgroundColor: AppColors.surfaceMuted,
                    textColor: AppColors.secondary,
                    icon: Icons.radar_rounded,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onSyncMarket != null) ...[
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: isSyncingMarket ? null : onSyncMarket,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSyncingMarket)
                                    const SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.sync_rounded,
                                      size: 13,
                                      color: AppColors.primary,
                                    ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isSyncingMarket ? 'Syncing' : 'Sync Market',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _openResults(context),
                          borderRadius: BorderRadius.circular(999),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Full Report',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 14,
                                  color: AppColors.primaryDark,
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
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ScoreGauge(
                      score: careerFit,
                      label: 'Career Fit',
                      subtitle: careerFit == null
                          ? 'Upload CV to score'
                          : 'Domain Alignment',
                      accentColor: AppColors.primary,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 120,
                    color: AppColors.border,
                  ),
                  Expanded(
                    child: ScoreGauge(
                      score: futureProof,
                      label: 'Future-Proof',
                      subtitle: futureProof == null
                          ? 'Upload CV to score'
                          : 'AI Resilience',
                      accentColor: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              if (careerFit == null || futureProof == null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Text(
                    'No scores yet — upload your CV or take the Skill Quiz to calculate your live Career Fit & Future-Proof Index.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ] else if (marketSummary != null && marketSummary!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    marketSummary!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Asymmetric 2-Column Bento Row: Target Goal + Roadmap Progress
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(16),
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
                          Container(
                            width: 4,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'TARGET GOAL',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        goalText,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: InkWell(
                  onTap: () => onOpenTab(3),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ROADMAP',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$completedPhasesCount/$totalPhases',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                            color: AppColors.amber,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: roadmapRatio,
                            minHeight: 6,
                            color: AppColors.amber,
                            backgroundColor: AppColors.surfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. AI Resume Scanner Strip
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI CV Skill Extractor',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activeResumeName ?? 'No CV uploaded yet — tap Scan CV',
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
              const SizedBox(width: 10),
              FilledButton(
                onPressed: () => showResumeIngestionSheet(
                  context,
                  careerFit: careerFit,
                  futureProof: futureProof,
                  onResumeSelected: (name) => onResumeUpdated?.call(name),
                  onCvAnalyzed: onCvAnalyzed,
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                ),
                child: const Text('Scan CV'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 5. 2x2 Quick Command Grid
        const Text(
          'QUICK LAUNCH',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BentoModuleTile(
                icon: Icons.quiz_rounded,
                title: 'Skill Quiz',
                subtitle: 'Find your best path',
                accent: AppColors.primary,
                onTap: () => onOpenTab(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BentoModuleTile(
                icon: Icons.travel_explore_rounded,
                title: 'Explorer',
                subtitle: 'AI tracks & chat',
                accent: AppColors.secondary,
                onTap: () => onOpenTab(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _BentoModuleTile(
                icon: Icons.alt_route_rounded,
                title: 'Roadmap',
                subtitle: 'Phase milestones',
                accent: AppColors.amber,
                onTap: () => onOpenTab(3),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BentoModuleTile(
                icon: Icons.badge_rounded,
                title: 'Profile',
                subtitle: 'Goal & CV vault',
                accent: const Color(0xFFA78BFA),
                onTap: () => onOpenTab(4),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BentoModuleTile extends StatelessWidget {
  const _BentoModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accent, size: 18),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
