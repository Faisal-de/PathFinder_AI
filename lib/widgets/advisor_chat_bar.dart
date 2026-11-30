import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pathfinder_ai/services/gemini_service.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';

/// Follow-up field with a "+" action that attaches a checked resume.
class AdvisorChatBar extends StatefulWidget {
  const AdvisorChatBar({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.onChecked,
    required this.onCleared,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSend;
  final void Function(ResumeInspection inspection) onChecked;
  final VoidCallback onCleared;

  @override
  State<AdvisorChatBar> createState() => _AdvisorChatBarState();
}

class _AdvisorChatBarState extends State<AdvisorChatBar> {
  String? _label;
  bool _checking = false;

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openMenu() async {
    if (!widget.enabled || _checking) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file_rounded),
                title: const Text('Upload CV File'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _uploadFile();
                },
              ),
              ListTile(
                leading: const Icon(Icons.notes_rounded),
                title: const Text('Paste CV Text'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pasteText();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _uploadFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'txt'],
        withData: true,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        _snack('This file is empty or unreadable.');
        return;
      }
      final isPdf = file.extension?.toLowerCase() == 'pdf';
      if (isPdf) {
        await _inspect(fileName: file.name, fileBytes: bytes);
        return;
      }
      final text = utf8.decode(bytes, allowMalformed: true).trim();
      if (text.isEmpty) {
        _snack('This file is empty or unreadable.');
        return;
      }
      await _inspect(fileName: file.name, text: text);
    } catch (_) {
      if (!mounted) return;
      _snack('This file is empty or unreadable.');
    }
  }

  Future<void> _pasteText() async {
    final pasted = await showDialog<String>(
      context: context,
      builder: (_) => const _PasteCvDialog(),
    );
    if (!mounted || pasted == null) return;
    if (pasted.trim().isEmpty) {
      _snack('Paste a resume before attaching it.');
      return;
    }
    await _inspect(fileName: 'Pasted Resume', text: pasted.trim());
  }

  Future<void> _inspect({
    required String fileName,
    String? text,
    Uint8List? fileBytes,
  }) async {
    setState(() => _checking = true);
    try {
      final inspection = await GeminiService.inspectResume(
        text: text,
        fileBytes: fileBytes,
        mimeType: fileBytes == null ? 'text/plain' : 'application/pdf',
        fileName: fileName,
      );
      if (!mounted) return;
      setState(() {
        _checking = false;
        _label = inspection.isResume ? fileName : null;
      });
      widget.onChecked(inspection);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _label = null;
      });
      _snack('Could not check this file. Try again.');
    }
  }

  void _remove() {
    setState(() => _label = null);
    widget.onCleared();
  }

  @override
  Widget build(BuildContext context) {
    final busy = !widget.enabled || _checking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InputChip(
              label: Text(_label!, overflow: TextOverflow.ellipsis),
              onDeleted: _remove,
            ),
          ),
        Row(
          children: [
            IconButton(
              tooltip: 'Attach CV',
              onPressed: busy ? null : _openMenu,
              icon: _checking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
            ),
            Expanded(
              child: TextField(
                controller: widget.controller,
                enabled: widget.enabled,
                decoration: const InputDecoration(
                  hintText: 'Ask a follow-up about this career track...',
                ),
                onSubmitted: widget.enabled ? widget.onSend : null,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: widget.enabled
                    ? () => widget.onSend(widget.controller.text)
                    : null,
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
    );
  }
}

class _PasteCvDialog extends StatefulWidget {
  const _PasteCvDialog();

  @override
  State<_PasteCvDialog> createState() => _PasteCvDialogState();
}

class _PasteCvDialogState extends State<_PasteCvDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Paste CV Text'),
      content: TextField(
        controller: _controller,
        minLines: 5,
        maxLines: 8,
        decoration: const InputDecoration(hintText: 'Paste your resume text'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Attach CV'),
        ),
      ],
    );
  }
}

String resumeGuidanceText(ResumeInspection inspection) {
  if (!inspection.isResume) {
    final reason = inspection.reason.trim();
    return 'This file is not a valid CV/resume. Upload or paste a resume with education, skills, experience, or projects.'
        '${reason.isEmpty ? '' : '\n\n$reason'}';
  }
  final skills = inspection.skills.isEmpty
      ? 'None listed'
      : inspection.skills.join(', ');
  final goal = inspection.suggestedGoal.trim().isEmpty
      ? 'None suggested'
      : inspection.suggestedGoal.trim();
  return '**Resume accepted**\n${inspection.summary.trim()}\n\n**Skills**\n$skills\n\n**Suggested goal**\n$goal';
}
