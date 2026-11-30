import 'package:flutter/material.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/screens/results_screen.dart';
import 'package:pathfinder_ai/services/gemini_service.dart';
import 'package:pathfinder_ai/services/user_data_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';
import 'package:pathfinder_ai/widgets/score_gauge.dart';

/// Multi-step Diagnostic Calibration Console.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({
    super.key,
    required this.onScoresSaved,
    this.onTargetGoal,
    this.careerGoal = starterCareerGoal,
    this.completedPhasesCount = 0,
    this.cvProfile,
  });

  final Future<void> Function() onScoresSaved;
  final Future<void> Function(String goal)? onTargetGoal;
  final String careerGoal;
  final int completedPhasesCount;
  final Map<String, dynamic>? cvProfile;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  int _step = 0;
  bool _saving = false;
  final _customInterest = TextEditingController();
  late final List<int?> _answers = List<int?>.filled(
    assessmentQuestions.length,
    null,
  );

  @override
  void dispose() {
    _customInterest.dispose();
    super.dispose();
  }

  int _asInt(Object? value, int fallback) {
    if (value is int) return value.clamp(35, 99);
    if (value is num) return value.round().clamp(35, 99);
    return fallback;
  }

  /// Shared goal taken from the first answer after scores save successfully.
  String _quizTargetGoal() {
    final first = _answers.isNotEmpty ? _answers[0] : null;
    if (first == otherInterestIndex) {
      return 'Other: ${_customInterest.text.trim()}';
    }
    if (first == notSureInterestIndex) {
      return 'Not Sure Yet / Match Me Automatically';
    }
    final options = assessmentQuestions[0].options;
    if (first != null && first >= 0 && first < options.length) {
      return options[first];
    }
    return widget.careerGoal;
  }

  /// Option label sent to the existing AI summary. Other includes the typed text.
  String _chosenLabel(AssessmentQuestion question, int index) {
    final selected = _answers[index]!;
    if (index == 0 && selected == otherInterestIndex) {
      return 'Other: ${_customInterest.text.trim()}';
    }
    return question.options[selected];
  }

  Future<void> _openResults() async {
    setState(() => _saving = true);
    final questions = buildAdaptiveQuestions(
      _answers,
      customInterest: _customInterest.text,
    );

    final summary = <String>[
      for (var i = 0; i < questions.length; i++)
        if (_answers[i] != null)
          '${questions[i].category}: ${questions[i].prompt} -> ${_chosenLabel(questions[i], i)}',
    ];

    final metrics = await GeminiService.evaluateMarketMetrics(
      careerGoal: widget.careerGoal,
      completedPhasesCount: widget.completedPhasesCount,
      totalPhases: roadmapPhases.length,
      cvProfile: widget.cvProfile,
      assessmentSummary: summary,
    );

    final fit = _asInt(metrics['careerFitScore'], careerFitScore);
    final future = _asInt(metrics['futureProofIndex'], futureProofScore);
    final marketSummary = metrics['marketSummary']?.toString();

    final error = await UserDataService.saveScores(
      careerFit: fit,
      futureProof: future,
      marketSummary: marketSummary,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    await widget.onTargetGoal?.call(_quizTargetGoal());
    if (!mounted) return;
    await widget.onScoresSaved();
    if (!mounted) return;
    setState(() => _saving = false);

    final enrichedProfile = <String, dynamic>{
      ...?widget.cvProfile,
      if (metrics['skillGaps'] is List) 'skillGaps': metrics['skillGaps'],
      if (metrics['immediateActionItems'] is List)
        'immediateActionItems': metrics['immediateActionItems'],
      if (metrics['recommendedTracks'] is List)
        'recommendedTracks': metrics['recommendedTracks'],
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          careerFit: fit,
          futureProof: future,
          cvProfile: enrichedProfile.isNotEmpty ? enrichedProfile : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions = buildAdaptiveQuestions(
      _answers,
      customInterest: _customInterest.text,
    );
    final question = questions[_step];
    final lastStep = _step == questions.length - 1;
    final selectedIndex = _answers[_step];
    const letters = 'ABCDEFG';
    final otherNeedsText =
        _step == 0 &&
        selectedIndex == otherInterestIndex &&
        _customInterest.text.trim().isEmpty;
    final canAdvance = selectedIndex != null && !_saving && !otherNeedsText;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 108),
      children: [
        // 1. Calibration Header & Segmented Progress
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            StatusPill(
              label: question.category.toUpperCase(),
              backgroundColor: AppColors.primaryLight,
              textColor: AppColors.primary,
            ),
            Text(
              '0${_step + 1} / 0${questions.length}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < questions.length; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= _step ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              if (i < questions.length - 1) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 20),

        // 2. Question Prompt Panel
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question.prompt,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                  letterSpacing: -0.4,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                question.subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Option Tiles
        for (var i = 0; i < question.options.length; i++) ...[
          InkWell(
            onTap: () => setState(() {
              final changed = _answers[_step] != i;
              _answers[_step] = i;
              // Clear downstream answers when an earlier branching answer changes.
              if (changed && (_step == 0 || _step == 1 || _step == 6)) {
                for (var j = _step + 1; j < _answers.length; j++) {
                  _answers[j] = null;
                }
              }
            }),
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: selectedIndex == i
                    ? AppColors.primaryLight
                    : AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selectedIndex == i
                      ? AppColors.primary
                      : AppColors.border,
                  width: selectedIndex == i ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: selectedIndex == i
                          ? AppColors.primary
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letters[i % letters.length],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: selectedIndex == i
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          question.options[i],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: selectedIndex == i
                                ? FontWeight.w800
                                : FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        if (i < question.optionDescriptions.length) ...[
                          const SizedBox(height: 3),
                          Text(
                            question.optionDescriptions[i],
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (selectedIndex == i)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_step == 0 && selectedIndex == otherInterestIndex) ...[
          TextField(
            controller: _customInterest,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Your career interest',
              hintText: 'Example: Game design, robotics, or product management',
            ),
          ),
          const SizedBox(height: 14),
        ],
        const SizedBox(height: 14),

        // 4. Navigation Controls
        Row(
          children: [
            if (_step > 0) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => setState(() => _step--),
                  child: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: canAdvance
                    ? () {
                        if (lastStep) {
                          _openResults();
                        } else {
                          setState(() => _step++);
                        }
                      }
                    : null,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.primaryDark,
                        ),
                      )
                    : Text(lastStep ? 'Compute Fit Report' : 'Next Question'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
