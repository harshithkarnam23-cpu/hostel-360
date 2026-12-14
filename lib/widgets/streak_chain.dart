import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum StreakDayStatus {
  blank,
  done,
  missed,
  leave,
  todayOpen,
  todayDone,
  todayMissed,
}

/// Hairline UI `@hairline/streak-chain` inspired daily attendance chain:
/// connected stadium rings for past days + today's live ring at the end.
class HairlineStreakChain extends StatelessWidget {
  const HairlineStreakChain({
    super.key,
    required this.days,
    required this.streakCount,
    this.nextMilestone = 30,
  });

  final List<({String letter, StreakDayStatus status})> days;
  final int streakCount;
  final int nextMilestone;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    final trackColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$streakCount-day streak',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: foreground,
              ),
            ),
            Text(
              '${math.max(0, nextMilestone - streakCount)}d to $nextMilestone',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 54,
          width: double.infinity,
          child: CustomPaint(
            painter: _StreakChainPainter(
              days: days,
              trackColor: trackColor,
              muted: muted,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final d in days)
              Expanded(
                child: Text(
                  d.letter,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: (d.status == StreakDayStatus.todayOpen ||
                            d.status == StreakDayStatus.todayDone ||
                            d.status == StreakDayStatus.todayMissed)
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: d.status == StreakDayStatus.todayDone
                        ? const Color(0xFF16A34A)
                        : d.status == StreakDayStatus.todayMissed
                            ? const Color(0xFFDC2626)
                            : d.status == StreakDayStatus.todayOpen
                                ? foreground
                                : muted,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StreakChainPainter extends CustomPainter {
  const _StreakChainPainter({
    required this.days,
    required this.trackColor,
    required this.muted,
  });

  final List<({String letter, StreakDayStatus status})> days;
  final Color trackColor;
  final Color muted;

  static const Color _green = Color(0xFF16A34A);
  static const Color _amber = Color(0xFFD97706);
  static const Color _red = Color(0xFFDC2626);

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final slotW = size.width / days.length;
    final cy = size.height * 0.5;
    final ringW = (slotW * 0.72).clamp(20.0, 32.0);
    final ringH = 18.0;

    for (int i = 0; i < days.length; i++) {
      final d = days[i];
      final cx = slotW * (i + 0.5);

      // Connector joint to next ring
      if (i < days.length - 1) {
        final next = days[i + 1].status;
        final isBroken = d.status == StreakDayStatus.blank ||
            d.status == StreakDayStatus.todayOpen ||
            d.status == StreakDayStatus.missed ||
            d.status == StreakDayStatus.todayMissed ||
            next == StreakDayStatus.blank ||
            next == StreakDayStatus.missed ||
            next == StreakDayStatus.todayMissed ||
            next == StreakDayStatus.todayOpen;
        final jointPaint = Paint()
          ..color = isBroken ? trackColor : _green
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round;
        final nextCx = slotW * (i + 1.5);
        canvas.drawLine(
          Offset(cx + ringW * 0.36, cy),
          Offset(nextCx - ringW * 0.36, cy),
          jointPaint,
        );
      }

      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: ringW,
        height: ringH,
      );
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(ringH / 2));

      switch (d.status) {
        case StreakDayStatus.blank:
          // Upcoming or unrecorded blank day — no color
          canvas.drawRRect(
            rrect,
            Paint()
              ..color = trackColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6,
          );
        case StreakDayStatus.done:
        case StreakDayStatus.todayDone:
          canvas.drawRRect(
            rrect,
            Paint()
              ..color = _green
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4.2,
          );
          canvas.drawRRect(
            rrect,
            Paint()
              ..color = _green.withValues(alpha: 0.14)
              ..style = PaintingStyle.fill,
          );
        case StreakDayStatus.leave:
          canvas.drawRRect(
            rrect,
            Paint()
              ..color = _amber
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.6,
          );
        case StreakDayStatus.missed:
        case StreakDayStatus.todayMissed:
          // Dropped / broken ring
          canvas.save();
          canvas.translate(cx, cy + 5);
          canvas.rotate(0.18);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: ringW, height: ringH),
              Radius.circular(ringH / 2),
            ),
            Paint()
              ..color = _red.withValues(alpha: 0.75)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.4,
          );
          canvas.restore();
        case StreakDayStatus.todayOpen:
          // Open ring hanging at the end of the chain
          final openRect = Rect.fromCenter(
            center: Offset(cx, cy),
            width: ringW,
            height: ringH,
          );
          canvas.drawArc(
            openRect,
            0.45,
            math.pi * 2 - 0.9,
            false,
            Paint()
              ..color = muted
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.6
              ..strokeCap = StrokeCap.round,
          );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StreakChainPainter oldDelegate) =>
      oldDelegate.days != days || oldDelegate.trackColor != trackColor;
}
