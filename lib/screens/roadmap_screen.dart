import 'package:flutter/material.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/services/gemini_service.dart';
import 'package:pathfinder_ai/services/user_data_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';
import 'package:pathfinder_ai/widgets/advisor_guidance_panel.dart';
import 'package:pathfinder_ai/widgets/score_gauge.dart';

/// Advanced Interactive Milestone Roadmap with sub-task checklists,
/// phase filtering, real-time Dashboard sync, and inline Gemini AI sprint coaching.
class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({
    super.key,
    required this.completedPhaseIds,
    this.careerGoal = starterCareerGoal,
    this.cvProfile,
    this.generatedRoadmap = const [],
    this.isRefreshingRoadmap = false,
    this.onRefreshRoadmap,
    this.onPhasesUpdated,
  });

  final List<String> completedPhaseIds;
  final String careerGoal;
  final Map<String, dynamic>? cvProfile;
  final List<Map<String, dynamic>> generatedRoadmap;
  final bool isRefreshingRoadmap;
  final VoidCallback? onRefreshRoadmap;
  final ValueChanged<List<String>>? onPhasesUpdated;

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  late List<RoadmapPhase> _phases;
  late List<bool> _done;
  late List<List<bool>> _subTasksDone;
  int _expandedIndex = 0;
  String _filter = 'All'; // 'All' | 'Active' | 'Completed'
  final Map<int, String> _aiCoaching = {};
  final Set<int> _loadingCoach = {};

  @override
  void initState() {
    super.initState();
    _initPhases();
  }

  @override
  void didUpdateWidget(covariant RoadmapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cvProfile != widget.cvProfile ||
        oldWidget.careerGoal != widget.careerGoal ||
        oldWidget.generatedRoadmap != widget.generatedRoadmap) {
      _aiCoaching.clear();
      _loadingCoach.clear();
      _initPhases();
    }
  }

  void _initPhases() {
    _phases = resolveRoadmapPhases(
      cvProfile: widget.cvProfile,
      careerGoal: widget.careerGoal,
      generatedPhases: widget.generatedRoadmap,
    );
    _done = [
      for (final phase in _phases)
        widget.completedPhaseIds.contains(phase.id),
    ];
    _subTasksDone = [
      for (var i = 0; i < _phases.length; i++)
        List<bool>.filled(_phases[i].milestones.length, _done[i]),
    ];
    final firstIncomplete = _done.indexWhere((d) => !d);
    _expandedIndex = firstIncomplete == -1 ? 0 : firstIncomplete;
  }

  Future<void> _persistPhases() async {
    final ids = [
      for (var i = 0; i < _phases.length; i++)
        if (_done[i]) _phases[i].id,
    ];
    widget.onPhasesUpdated?.call(ids);
    final error = await UserDataService.saveCompletedPhaseIds(ids);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _togglePhase(int index, bool value) async {
    setState(() {
      _done[index] = value;
      for (var j = 0; j < _subTasksDone[index].length; j++) {
        _subTasksDone[index][j] = value;
      }
      if (value && index + 1 < _phases.length && !_done[index + 1]) {
        _expandedIndex = index + 1;
      }
    });
    await _persistPhases();
  }

  Future<void> _toggleSubTask(int phaseIdx, int taskIdx, bool value) async {
    final wasDone = _done[phaseIdx];
    setState(() {
      _subTasksDone[phaseIdx][taskIdx] = value;
      _done[phaseIdx] = _subTasksDone[phaseIdx].every((t) => t);
    });
    if (wasDone != _done[phaseIdx]) {
      await _persistPhases();
    }
  }

  Future<void> _askPhaseCoach(int index) async {
    if (_loadingCoach.contains(index)) return;
    final phase = _phases[index];
    setState(() => _loadingCoach.add(index));

    try {
      final reply = await GeminiService.askCareerAdvisor(
        careerTrack: widget.careerGoal,
        futureProofIndex: futureProofScore,
        cvProfile: widget.cvProfile,
        userMessage:
            'Give a practical 3-step weekly sprint plan for roadmap phase "${phase.title}" (${phase.duration}). Focus on: ${phase.detail}. Milestones: ${phase.milestones.join(', ')}.',
      );
      if (!mounted) return;
      setState(() {
        _aiCoaching[index] = reply;
        _loadingCoach.remove(index);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _aiCoaching[index] = 'Could not load AI sprint plan right now ($e).';
        _loadingCoach.remove(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _done.where((d) => d).length;
    final totalTasks = _subTasksDone.fold<int>(0, (sum, l) => sum + l.length);
    final doneTasks = _subTasksDone.fold<int>(
      0,
      (sum, l) => sum + l.where((t) => t).length,
    );
    final progress = totalTasks == 0 ? 0.0 : doneTasks / totalTasks;
    final percent = (progress * 100).round();
    final activeIdx = _done.indexWhere((d) => !d);

    final visibleIndices = <int>[
      for (var i = 0; i < _phases.length; i++)
        if (_filter == 'All' ||
            (_filter == 'Active' && !_done[i]) ||
            (_filter == 'Completed' && _done[i]))
          i,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 108),
      children: [
        // 1. Advanced Telemetry Header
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusPill(
                    label: activeIdx == -1
                        ? 'ALL PHASES COMPLETE'
                        : 'UP NEXT • PHASE ${activeIdx + 1}',
                    backgroundColor: AppColors.surfaceMuted,
                    textColor: AppColors.primary,
                    icon: Icons.rocket_launch_rounded,
                  ),
                  Text(
                    '$percent%',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '$doneCount/${_phases.length} Phases  •  $doneTasks/$totalTasks Tasks Done',
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.careerGoal,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: AppColors.primary,
                  backgroundColor: AppColors.surfaceMuted,
                ),
              ),
              if (activeIdx != -1) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      setState(() => _expandedIndex = activeIdx);
                      _askPhaseCoach(activeIdx);
                    },
                    icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                    label: Text(
                      'Generate AI Sprint Plan for Phase ${activeIdx + 1}',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: widget.isRefreshingRoadmap
                ? null
                : widget.onRefreshRoadmap,
            icon: const Icon(Icons.auto_awesome_rounded, size: 17),
            label: Text(
              widget.isRefreshingRoadmap
                  ? 'Refreshing roadmap...'
                  : 'Generate / Refresh AI Roadmap',
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 2. Phase Filter Pills
        Row(
          children: [
            for (final tab in ['All', 'Active', 'Completed']) ...[
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _filter = tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _filter == tab
                          ? AppColors.primary
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _filter == tab
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      tab,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _filter == tab
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              if (tab != 'Completed') const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 18),

        if (visibleIndices.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                _filter == 'Completed'
                    ? 'No phases completed yet — check off tasks to unlock!'
                    : 'All phases are completed!',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),

        // 3. Connected Interactive Timeline Nodes
        for (var pos = 0; pos < visibleIndices.length; pos++)
          _AdvancedTimelineNode(
            phase: _phases[visibleIndices[pos]],
            index: visibleIndices[pos],
            isLast: pos == visibleIndices.length - 1,
            isActive: visibleIndices[pos] == activeIdx,
            isExpanded: _expandedIndex == visibleIndices[pos],
            completed: _done[visibleIndices[pos]],
            subTasksDone: _subTasksDone[visibleIndices[pos]],
            aiCoaching: _aiCoaching[visibleIndices[pos]],
            isLoadingCoach: _loadingCoach.contains(visibleIndices[pos]),
            onToggleExpand: () => setState(() {
              final idx = visibleIndices[pos];
              _expandedIndex = _expandedIndex == idx ? -1 : idx;
            }),
            onTogglePhase: (val) => _togglePhase(visibleIndices[pos], val),
            onToggleSubTask: (taskIdx, val) =>
                _toggleSubTask(visibleIndices[pos], taskIdx, val),
            onAskCoach: () => _askPhaseCoach(visibleIndices[pos]),
          ),
      ],
    );
  }
}

class _AdvancedTimelineNode extends StatelessWidget {
  const _AdvancedTimelineNode({
    required this.phase,
    required this.index,
    required this.isLast,
    required this.isActive,
    required this.isExpanded,
    required this.completed,
    required this.subTasksDone,
    required this.aiCoaching,
    required this.isLoadingCoach,
    required this.onToggleExpand,
    required this.onTogglePhase,
    required this.onToggleSubTask,
    required this.onAskCoach,
  });

  final RoadmapPhase phase;
  final int index;
  final bool isLast;
  final bool isActive;
  final bool isExpanded;
  final bool completed;
  final List<bool> subTasksDone;
  final String? aiCoaching;
  final bool isLoadingCoach;
  final VoidCallback onToggleExpand;
  final ValueChanged<bool> onTogglePhase;
  final void Function(int taskIdx, bool value) onToggleSubTask;
  final VoidCallback onAskCoach;

  @override
  Widget build(BuildContext context) {
    final doneTasks = subTasksDone.where((t) => t).length;
    final totalTasks = subTasksDone.length;
    final taskProgress = totalTasks == 0 ? 0.0 : doneTasks / totalTasks;

    final nodeColor = completed
        ? AppColors.primary
        : isActive
            ? AppColors.secondary
            : AppColors.surfaceMuted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Vertical Rail
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: nodeColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: completed
                          ? AppColors.primary
                          : isActive
                              ? AppColors.secondary
                              : AppColors.border,
                      width: 1.6,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: completed
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.primaryDark,
                        )
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: isActive
                                ? const Color(0xFF062033)
                                : AppColors.textSecondary,
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: completed ? AppColors.primary : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Right Expandable Phase Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: completed
                      ? AppColors.primaryLight
                      : isActive
                          ? AppColors.surfaceMuted
                          : AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: completed
                        ? AppColors.primary.withValues(alpha: 0.5)
                        : isActive
                            ? AppColors.secondary.withValues(alpha: 0.55)
                            : AppColors.border,
                    width: isActive ? 1.4 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: onToggleExpand,
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: StatusPill(
                                  label: '${phase.phaseTag} • ${phase.duration}'
                                      .toUpperCase(),
                                  backgroundColor: AppColors.card,
                                  textColor: completed
                                      ? AppColors.primary
                                      : isActive
                                          ? AppColors.secondary
                                          : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => onTogglePhase(!completed),
                                    child: Icon(
                                      completed
                                          ? Icons.task_alt_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: completed
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    isExpanded
                                        ? Icons.expand_less_rounded
                                        : Icons.expand_more_rounded,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            phase.title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            phase.detail,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: taskProgress,
                                    minHeight: 5,
                                    color: completed
                                        ? AppColors.primary
                                        : AppColors.secondary,
                                    backgroundColor: AppColors.card,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '$doneTasks/$totalTasks',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isExpanded) ...[
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      const Text(
                        'MILESTONE CHECKLIST',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (var t = 0; t < phase.milestones.length; t++)
                        InkWell(
                          onTap: () => onToggleSubTask(t, !subTasksDone[t]),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Icon(
                                  subTasksDone[t]
                                      ? Icons.check_box_rounded
                                      : Icons.check_box_outline_blank_rounded,
                                  size: 19,
                                  color: subTasksDone[t]
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    phase.milestones[t],
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      decoration: subTasksDone[t]
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: subTasksDone[t]
                                          ? AppColors.textSecondary
                                          : AppColors.text,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: isLoadingCoach ? null : onAskCoach,
                          icon: isLoadingCoach
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                          label: Text(
                            isLoadingCoach
                                ? 'Generating AI Sprint Plan...'
                                : 'AI Coach for This Phase',
                          ),
                        ),
                      ),
                      if (aiCoaching != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.tips_and_updates_rounded,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'AI Sprint Plan',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              AdvisorGuidanceText(text: aiCoaching!),
                            ],
                          ),
                        ),
                      ],
                    ],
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
