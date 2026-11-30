import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';

/// Advisor reply card. Bold markers and bullet markers render as text, not asterisks.
class AdvisorGuidancePanel extends StatelessWidget {
  const AdvisorGuidancePanel({
    super.key,
    required this.response,
    required this.isLoading,
    required this.onClear,
  });

  final String response;
  final bool isLoading;
  final VoidCallback onClear;

  bool get _canAct => !isLoading && response.trim().isNotEmpty;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: cleanAdvisorText(response)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Guidance copied.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _download() async {
    final text = cleanAdvisorText(response);
    await FilePicker.platform.saveFile(
      dialogTitle: 'Save advisor guidance',
      fileName: 'advisor-guidance.txt',
      bytes: Uint8List.fromList(utf8.encode(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tips_and_updates_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Advisor Guidance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                onPressed: _canAct ? onClear : null,
                child: const Text('Clear'),
              ),
              TextButton(
                onPressed: _canAct ? () => _copy(context) : null,
                child: const Text('Copy'),
              ),
              TextButton(
                onPressed: _canAct ? _download : null,
                child: const Text('Download'),
              ),
            ],
          ),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (response.trim().isNotEmpty)
            AdvisorGuidanceText(text: response),
        ],
      ),
    );
  }
}

/// Renders `**bold**` titles and `* ` / `- ` bullets without showing asterisks.
class AdvisorGuidanceText extends StatelessWidget {
  const AdvisorGuidanceText({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          if (line.trim().isNotEmpty) _GuidanceLine(line: line),
      ],
    );
  }
}

class _GuidanceLine extends StatelessWidget {
  const _GuidanceLine({required this.line});

  final String line;

  static final _bullet = RegExp(r'^\s*(?:[-*]|\u2022)\s+');

  @override
  Widget build(BuildContext context) {
    final isBullet = _bullet.hasMatch(line);
    final body = isBullet ? line.replaceFirst(_bullet, '') : line;
    final style = const TextStyle(
      fontSize: 13,
      height: 1.45,
      color: AppColors.text,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isBullet)
            const Padding(
              padding: EdgeInsets.only(top: 6, right: 8),
              child: Icon(Icons.circle, size: 6, color: AppColors.primary),
            ),
          Expanded(
            child: Text.rich(
              TextSpan(children: _spans(body, style)),
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _spans(String input, TextStyle style) {
    final spans = <InlineSpan>[];
    final bold = RegExp(r'\*\*(.+?)\*\*');
    var start = 0;
    for (final match in bold.allMatches(input)) {
      if (match.start > start) {
        spans.add(TextSpan(text: _plain(input.substring(start, match.start))));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: style.copyWith(fontWeight: FontWeight.w800),
        ),
      );
      start = match.end;
    }
    if (start < input.length) {
      spans.add(TextSpan(text: _plain(input.substring(start))));
    }
    if (spans.isEmpty) {
      spans.add(const TextSpan(text: ''));
    }
    return spans;
  }

  String _plain(String value) => value.replaceAll('*', '');
}

/// Plain text used for copy and download. Bullets stay as "- " lines.
String cleanAdvisorText(String raw) {
  final bullet = RegExp(r'^\s*(?:[-*]|\u2022)\s+');
  final lines = <String>[];
  for (final line in raw.split('\n')) {
    final isBullet = bullet.hasMatch(line);
    var text = isBullet ? line.replaceFirst(bullet, '') : line;
    text = text.replaceAllMapped(
      RegExp(r'\*\*(.+?)\*\*'),
      (match) => match.group(1) ?? '',
    );
    text = text.replaceAll('*', '').trim();
    if (text.isEmpty) {
      lines.add('');
      continue;
    }
    lines.add(isBullet ? '- $text' : text);
  }
  return lines.join('\n').trim();
}
