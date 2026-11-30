import 'package:flutter/material.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/screens/assessment_screen.dart';
import 'package:pathfinder_ai/screens/explorer_screen.dart';
import 'package:pathfinder_ai/screens/home_screen.dart';
import 'package:pathfinder_ai/screens/profile_screen.dart';
import 'package:pathfinder_ai/screens/roadmap_screen.dart';
import 'package:pathfinder_ai/services/gemini_service.dart';
import 'package:pathfinder_ai/services/user_data_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';

/// Adaptive Command Shell hosting all 5 core modules:
/// Left Navigation Rail on wide screens, Floating Glass Pill Dock on mobile.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _loading = true;
  String _goal = starterCareerGoal;
  int? _careerFit;
  int? _futureProof;
  List<String> _completedPhaseIds = const [];
  List<String> _focusDomains = const [];
  String? _activeResumeName;
  Map<String, dynamic>? _cvProfile;
  String? _marketSummary;
  List<Map<String, dynamic>> _generatedRoadmap = const [];
  bool _syncingMarket = false;
  bool _generatingRoadmap = false;
  String? _savingTargetTitle;

  static const _navItems = [
    (label: 'Dashboard', icon: Icons.grid_view_rounded),
    (label: 'Skill Quiz', icon: Icons.quiz_rounded),
    (label: 'Explorer', icon: Icons.travel_explore_rounded),
    (label: 'Roadmap', icon: Icons.alt_route_rounded),
    (label: 'Profile', icon: Icons.badge_rounded),
  ];

  static const _subtitles = [
    'HOME OVERVIEW',
    'CAREER & SKILL QUIZ',
    'TRACK INTELLIGENCE',
    'MILESTONE TIMELINE',
    'SCHOLAR IDENTITY',
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await UserDataService.loadUser();
    if (!mounted) return;
    setState(() {
      _goal = user.careerGoal;
      _careerFit = user.careerFit;
      _futureProof = user.futureProof;
      _completedPhaseIds = user.completedPhaseIds;
      _focusDomains = user.focusDomains;
      _activeResumeName = user.activeResumeName;
      _cvProfile = user.cvProfile;
      _marketSummary = user.marketSummary;
      _generatedRoadmap = user.generatedRoadmap;
      _loading = false;
    });
  }

  Future<void> _reloadScores() async {
    final user = await UserDataService.loadUser();
    if (!mounted) return;
    setState(() {
      _careerFit = user.careerFit;
      _futureProof = user.futureProof;
      _marketSummary = user.marketSummary;
    });
  }

  Future<void> _syncMarketMetrics() async {
    if (_syncingMarket) return;
    setState(() => _syncingMarket = true);
    final result = await GeminiService.evaluateMarketMetrics(
      careerGoal: _goal,
      completedPhasesCount: _completedPhaseIds.length,
      totalPhases: roadmapPhases.length,
      cvProfile: _cvProfile,
    );
    final newFit = _extractInt(result['careerFitScore'], _careerFit ?? 76);
    final newFuture =
        _extractInt(result['futureProofIndex'], _futureProof ?? 84);
    final summary = result['marketSummary']?.toString();

    await UserDataService.saveScores(
      careerFit: newFit,
      futureProof: newFuture,
      marketSummary: summary,
    );
    if (!mounted) return;
    setState(() {
      _careerFit = newFit;
      _futureProof = newFuture;
      _marketSummary = summary;
      _syncingMarket = false;
    });
  }

  void _openTab(int index) {
    setState(() => _index = index);
  }

  Future<String?> _saveGoal(String goal) async {
    final trimmed = goal.trim();
    final error = await UserDataService.saveTargetGoal(trimmed);
    if (error == null && mounted) {
      setState(() => _goal = trimmed);
      _syncMarketMetrics();
    }
    return error;
  }

  /// Saves a suggested resume goal without opening Roadmap.
  Future<void> _useSuggestedGoal(String goal) async {
    final trimmed = goal.trim();
    if (trimmed.isEmpty) return;
    final error = await UserDataService.saveTargetGoal(trimmed);
    if (!mounted) return;
    if (error != null) {
      _showSnack(error);
      return;
    }
    setState(() => _goal = trimmed);
    _showSnack('Target goal saved.');
  }

  Future<void> _saveQuizGoal(String goal) async {
    final trimmed = goal.trim();
    if (trimmed.isEmpty) return;
    final error = await UserDataService.saveTargetGoal(trimmed);
    if (error == null && mounted) {
      setState(() => _goal = trimmed);
    }
  }

  Future<void> _setTargetFromExplorer(String roleTitle) async {
    if (_savingTargetTitle != null || _generatingRoadmap) return;
    final trimmed = roleTitle.trim();
    if (trimmed.isEmpty) return;
    setState(() => _savingTargetTitle = trimmed);
    final error = await UserDataService.saveTargetGoal(trimmed);
    if (!mounted) return;
    if (error != null) {
      setState(() => _savingTargetTitle = null);
      _showSnack(error);
      return;
    }
    setState(() => _goal = trimmed);
    _syncMarketMetrics();
    final generated = await _refreshRoadmap();
    if (!mounted) return;
    setState(() {
      _savingTargetTitle = null;
      if (generated) _index = 3;
    });
  }

  Future<bool> _refreshRoadmap() async {
    if (_generatingRoadmap) return false;
    setState(() => _generatingRoadmap = true);
    try {
      final phases = await GeminiService.generateRoadmapPhases(
        targetGoal: _goal,
        cvProfile: _cvProfile,
      );
      final saveError = await UserDataService.saveGeneratedRoadmap(phases);
      if (!mounted) return false;
      setState(() {
        _generatedRoadmap = phases;
        _generatingRoadmap = false;
      });
      if (saveError != null) {
        _showSnack(saveError);
      }
      return true;
    } catch (_) {
      if (!mounted) return false;
      setState(() => _generatingRoadmap = false);
      _showSnack(
        'Could not refresh the AI roadmap. Your current phases are unchanged.',
      );
      return false;
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  int _extractInt(Object? value, int fallback) {
    if (value is int) return value.clamp(0, 100);
    if (value is num) return value.round().clamp(0, 100);
    return fallback;
  }

  Future<void> _handleCvAnalyzed(
    String fileName,
    Map<String, dynamic> analysis,
  ) async {
    final tracks = analysis['recommendedTracks'];
    final firstTrack =
        tracks is List && tracks.isNotEmpty && tracks.first is Map
            ? Map<String, dynamic>.from(tracks.first as Map)
            : null;

    final newFit = _extractInt(
      analysis['careerFitScore'] ?? firstTrack?['matchPercentage'],
      _careerFit ?? 76,
    );
    final newFuture = _extractInt(
      firstTrack?['futureProofIndex'],
      (newFit + 4).clamp(0, 100),
    );

    if (!mounted) return;
    setState(() {
      _activeResumeName = fileName;
      _careerFit = newFit;
      _futureProof = newFuture;
      _cvProfile = analysis;
    });

    await UserDataService.saveCvAnalysis(
      resumeName: fileName,
      careerFit: newFit,
      futureProof: newFuture,
      cvProfile: analysis,
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return IndexedStack(
      index: _index,
      children: [
        HomeScreen(
          goal: _goal,
          careerFit: _careerFit,
          futureProof: _futureProof,
          completedPhasesCount: _completedPhaseIds.length,
          activeResumeName: _activeResumeName,
          cvProfile: _cvProfile,
          marketSummary: _marketSummary,
          isSyncingMarket: _syncingMarket,
          onSyncMarket: _syncMarketMetrics,
          onResumeUpdated: (name) => setState(() => _activeResumeName = name),
          onCvAnalyzed: _handleCvAnalyzed,
          onOpenTab: _openTab,
        ),
        AssessmentScreen(
          onScoresSaved: _reloadScores,
          onTargetGoal: _saveQuizGoal,
          careerGoal: _goal,
          completedPhasesCount: _completedPhaseIds.length,
          cvProfile: _cvProfile,
        ),
        ExplorerScreen(
          cvProfile: _cvProfile,
          savingGoalTitle: _savingTargetTitle,
          onSetTargetGoal: _setTargetFromExplorer,
          onUseSuggestedGoal: _useSuggestedGoal,
        ),
        RoadmapScreen(
          completedPhaseIds: _completedPhaseIds,
          careerGoal: _goal,
          cvProfile: _cvProfile,
          generatedRoadmap: _generatedRoadmap,
          isRefreshingRoadmap: _generatingRoadmap,
          onRefreshRoadmap: _refreshRoadmap,
          onPhasesUpdated: (ids) => setState(() => _completedPhaseIds = ids),
        ),
        ProfileScreen(
          goal: _goal,
          careerFit: _careerFit,
          futureProof: _futureProof,
          completedPhasesCount: _completedPhaseIds.length,
          focusDomains: _focusDomains,
          activeResumeName: _activeResumeName,
          cvProfile: _cvProfile,
          onResumeUpdated: (name) => setState(() => _activeResumeName = name),
          onCvAnalyzed: _handleCvAnalyzed,
          onFocusDomainsChanged: (tags) {
            setState(() => _focusDomains = tags);
            UserDataService.saveFocusDomains(tags);
          },
          onGoalSaved: _saveGoal,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 760;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (isWide)
              _CommandSidebar(
                selectedIndex: _index,
                items: _navItems,
                onSelect: _openTab,
              ),
            Expanded(
              child: Column(
                children: [
                  _CommandTopBar(
                    title: _navItems[_index].label,
                    subtitle: _subtitles[_index],
                    showBrand: !isWide,
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(child: _buildBody()),
                        if (!isWide)
                          Positioned(
                            left: 14,
                            right: 14,
                            bottom: 12,
                            child: _FloatingPillDock(
                              selectedIndex: _index,
                              items: _navItems,
                              onSelect: _openTab,
                            ),
                          ),
                      ],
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
}

class _CommandTopBar extends StatelessWidget {
  const _CommandTopBar({
    required this.title,
    required this.subtitle,
    required this.showBrand,
  });

  final String title;
  final String subtitle;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (showBrand) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                Icons.explore_rounded,
                color: AppColors.primary,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'GEMINI LIVE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommandSidebar extends StatelessWidget {
  const _CommandSidebar({
    required this.selectedIndex,
    required this.items,
    required this.onSelect,
  });

  final int selectedIndex;
  final List<({String label, IconData icon})> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 216,
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.cyanAccentGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  color: AppColors.primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PathFinder',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'CAREER OS',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < items.length; i++) ...[
            InkWell(
              onTap: () => onSelect(i),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: selectedIndex == i
                      ? AppColors.primaryLight
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selectedIndex == i
                        ? AppColors.primary.withValues(alpha: 0.45)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      items[i].icon,
                      size: 19,
                      color: selectedIndex == i
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      items[i].label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: selectedIndex == i
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: selectedIndex == i
                            ? AppColors.text
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _FloatingPillDock extends StatelessWidget {
  const _FloatingPillDock({
    required this.selectedIndex,
    required this.items,
    required this.onSelect,
  });

  final int selectedIndex;
  final List<({String label, IconData icon})> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: selectedIndex == i
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].icon,
                        size: 19,
                        color: selectedIndex == i
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: selectedIndex == i
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: selectedIndex == i
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
