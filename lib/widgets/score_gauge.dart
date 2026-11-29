import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:pathfinder_ai/theme/app_theme.dart';

/// Precision segmented radial dial for Career Fit & AI Future-Proof scores.
class ScoreGauge extends StatelessWidget {
  const ScoreGauge({
    super.key,
    required this.score,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    this.size = 112,
  });

  final int? score;
  final String label;
  final String subtitle;
  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hasScore = score != null;
    final clamped = (score ?? 0).clamp(0, 100);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: hasScore ? clamped / 100 : 0.0),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _PrecisionDialPainter(
                  progress: value,
                  color: accentColor,
                  trackColor: AppColors.border,
                ),
                child: Center(
                  child: Container(
                    width: size * 0.68,
                    height: size * 0.68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surfaceMuted,
                      border: Border.all(
                        color: hasScore
                            ? accentColor.withValues(alpha: 0.25)
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          hasScore ? '${(value * 100).round()}' : '--',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: hasScore
                                ? AppColors.text
                                : AppColors.textSecondary,
                            letterSpacing: -0.8,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasScore ? 'PTS' : 'NONE',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                            color: hasScore
                                ? accentColor
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PrecisionDialPainter extends CustomPainter {
  _PrecisionDialPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 12) / 2;
    const segments = 24;
    const gapAngle = 0.08;
    const totalSweep = math.pi * 2;
    final segSweep = (totalSweep / segments) - gapAngle;
    final activeSegments = (progress * segments).round();

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < segments; i++) {
      final start = -math.pi / 2 + i * (segSweep + gapAngle);
      final isActive = i < activeSegments;
      paint.color = isActive ? color : trackColor.withValues(alpha: 0.6);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        segSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PrecisionDialPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// Compact uppercase micro-pill badge used across cards and headers.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: textColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
