import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/gemini_service.dart';
import '../theme/app_theme.dart';

/// Opens the [ResumeUploadSheet] modal bottom sheet for CV upload and analysis.
Future<Map<String, dynamic>?> showResumeIngestionSheet(
  BuildContext context, {
  int? careerFit,
  int? futureProof,
  ValueChanged<String>? onResumeSelected,
  void Function(Map<String, dynamic> analysisResult)? onAnalysisComplete,
  void Function(String fileName, Map<String, dynamic> analysisResult)?
      onCvAnalyzed,
}) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => ResumeUploadSheet(
      onFileSelected: onResumeSelected,
      onAnalysisComplete: onAnalysisComplete,
      onCvAnalyzed: onCvAnalyzed,
    ),
  );
}

class ResumeUploadSheet extends StatefulWidget {
  final void Function(Map<String, dynamic> analysisResult)? onAnalysisComplete;
  final ValueChanged<String>? onFileSelected;
  final void Function(String fileName, Map<String, dynamic> analysisResult)?
      onCvAnalyzed;

  const ResumeUploadSheet({
    super.key,
    this.onAnalysisComplete,
    this.onFileSelected,
    this.onCvAnalyzed,
  });

  @override
  State<ResumeUploadSheet> createState() => _ResumeUploadSheetState();
}

class _ResumeUploadSheetState extends State<ResumeUploadSheet> {
  bool _isAnalyzing = false;
  String? _selectedFileName;
  String? _errorMessage;

  Future<void> _pickAndAnalyzeResume() async {
    setState(() {
      _errorMessage = null;
    });

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'txt'],
      withData: true, // Required so file bytes work on both Mobile and Web
    );

    if (result == null) return;

    final file = result.files.single;
    if (file.bytes == null || file.bytes!.isEmpty) {
      setState(() {
        _errorMessage = 'This file is empty or unreadable.';
      });
      return;
    }
    final mimeType = (file.extension?.toLowerCase() == 'pdf')
        ? 'application/pdf'
        : 'text/plain';

    setState(() {
      _selectedFileName = file.name;
      _isAnalyzing = true;
    });

    try {
      final analysis = await GeminiService.analyzeResume(
        fileBytes: file.bytes!,
        mimeType: mimeType,
        fileName: file.name,
      );

      if (!mounted) return;
      if (analysis['isResume'] != true) {
        setState(() {
          _isAnalyzing = false;
          _errorMessage =
              'This file is not a valid CV/resume. Upload a resume with education, skills, experience, or projects.';
        });
        return;
      }

      final saved = Map<String, dynamic>.from(analysis)
        ..remove('isResume')
        ..remove('rejectionReason');
      final goal = saved.remove('suggestedGoal')?.toString().trim() ?? '';
      final message = goal.isEmpty
          ? 'Resume accepted.'
          : 'Resume accepted. Suggested goal: $goal';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
      widget.onFileSelected?.call(file.name);
      widget.onAnalysisComplete?.call(saved);
      widget.onCvAnalyzed?.call(file.name, saved);
      Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _errorMessage =
            'Could not analyze CV. Check your API key or internet connection.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 26,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI CV Ingestion',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'PDF OR TXT RESUME PARSER',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Upload your resume to extract verified skills, detect gaps, and calibrate your Career Fit score.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          if (_isAnalyzing)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 14),
                  Text(
                    'Analyzing "${_selectedFileName ?? 'CV'}" with Gemini AI...',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            )
          else
            InkWell(
              onTap: _pickAndAnalyzeResume,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 26,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.45),
                    width: 1.4,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.upload_file_rounded,
                      color: AppColors.primary,
                      size: 32,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _selectedFileName == null
                          ? 'Select CV (PDF or TXT)'
                          : 'Selected: $_selectedFileName (Tap to replace)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Processed securely via Gemini AI',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
