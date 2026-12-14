import 'package:material_ui/material_ui.dart';

/// Identifies each handcrafted multi-color service illustration.
enum ServiceArtKind {
  messMenu,
  mealToken,
  laundry,
  applyLeave,
  gatePass,
  attendance,
}

/// Renders a handcrafted, multi-color vector app icon with micro-detailing
/// directly on the canvas (without any outer box or background).
class ServiceArtIcon extends StatelessWidget {
  const ServiceArtIcon(
    this.kind, {
    super.key,
    this.size = 38,
  });

  final ServiceArtKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _ServiceArtPainter(kind),
      ),
    );
  }
}

class _ServiceArtPainter extends CustomPainter {
  _ServiceArtPainter(this.kind);

  final ServiceArtKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48.0, size.height / 48.0);

    switch (kind) {
      case ServiceArtKind.messMenu:
        _paintMessMenu(canvas);
      case ServiceArtKind.mealToken:
        _paintMealToken(canvas);
      case ServiceArtKind.laundry:
        _paintLaundry(canvas);
      case ServiceArtKind.applyLeave:
        _paintApplyLeave(canvas);
      case ServiceArtKind.gatePass:
        _paintGatePass(canvas);
      case ServiceArtKind.attendance:
        _paintAttendance(canvas);
    }

    canvas.restore();
  }

  void _paintMessMenu(Canvas canvas) {
    // Soft shadow under serving tray
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6, 33, 36, 6),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0x22000000),
    );

    // Apple-style glossy domed cloche
    final dome = Path()
      ..moveTo(9, 32)
      ..cubicTo(9, 17, 16, 12, 24, 12)
      ..cubicTo(32, 12, 39, 17, 39, 32)
      ..close();

    // Top handle knob
    canvas.drawCircle(
      const Offset(24, 10),
      3.2,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: const Offset(24, 10), radius: 3.2)),
    );

    canvas.drawPath(
      dome,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFB923C), Color(0xFFEA580C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTRB(9, 12, 39, 32)),
    );

    // Specular Apple-style curved highlight on dome
    final highlight = Path()
      ..moveTo(14.5, 26)
      ..cubicTo(15, 19, 18.5, 15.5, 22.5, 15);
    canvas.drawPath(
      highlight,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Serving platter base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 31.5, 38, 5.5),
        const Radius.circular(2.75),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(5, 31.5, 38, 5.5)),
    );

    // Warm golden steam wisps above
    final steamPaint = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: 0.75)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(17, 9)
        ..quadraticBezierTo(15.5, 6.5, 17.5, 4.5),
      steamPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(31, 9)
        ..quadraticBezierTo(32.5, 6.5, 30.5, 4.5),
      steamPaint,
    );
  }

  void _paintMealToken(Canvas canvas) {
    // Ticket silhouette with side notches
    final ticket = Path()
      ..moveTo(8, 12)
      ..lineTo(40, 12)
      ..quadraticBezierTo(43, 12, 43, 15)
      ..lineTo(43, 20.5)
      ..arcToPoint(
        const Offset(43, 27.5),
        radius: const Radius.circular(3.5),
        clockwise: false,
      )
      ..lineTo(43, 33)
      ..quadraticBezierTo(43, 36, 40, 36)
      ..lineTo(8, 36)
      ..quadraticBezierTo(5, 36, 5, 33)
      ..lineTo(5, 27.5)
      ..arcToPoint(
        const Offset(5, 20.5),
        radius: const Radius.circular(3.5),
        clockwise: false,
      )
      ..lineTo(5, 15)
      ..quadraticBezierTo(5, 12, 8, 12)
      ..close();

    canvas.drawPath(
      ticket.shift(const Offset(0, 1.5)),
      Paint()..color = const Color(0x24000000),
    );
    canvas.drawPath(
      ticket,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF34D399), Color(0xFF059669)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTRB(5, 12, 43, 36)),
    );

    // Perforation dashed divider
    final dashPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (double y = 15; y <= 33; y += 4.5) {
      canvas.drawLine(Offset(17, y), Offset(17, y + 2), dashPaint);
    }

    // Mini QR micro-squares on right
    final qrPaint = Paint()..color = Colors.white;
    for (final rect in const [
      Rect.fromLTWH(22, 17, 5, 5),
      Rect.fromLTWH(31, 17, 5, 5),
      Rect.fromLTWH(22, 26, 5, 5),
      Rect.fromLTWH(28.5, 23, 2.5, 2.5),
      Rect.fromLTWH(32.5, 27.5, 3.5, 3.5),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1)),
        qrPaint,
      );
    }

    // Gold seal dot on left stub
    canvas.drawCircle(
      const Offset(11, 24),
      2.8,
      Paint()..color = const Color(0xFFFBBF24),
    );
  }

  void _paintLaundry(Canvas canvas) {
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(7, 5, 34, 38),
      const Radius.circular(9),
    );
    // Soft drop shadow
    canvas.drawRRect(
      body.shift(const Offset(0, 1.8)),
      Paint()..color = const Color(0x26000000),
    );

    // Pearl-silver machine body
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFE2E8F0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(7, 5, 34, 38)),
    );

    // Vibrant cobalt-blue top control header clipped to body
    canvas.save();
    canvas.clipRRect(body);
    canvas.drawRect(
      const Rect.fromLTWH(7, 5, 34, 10),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(7, 5, 34, 10)),
    );
    canvas.restore();

    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFCBD5E1),
    );

    // Detergent drawer pill + glowing LEDs
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(11.5, 8.6, 8, 2.8),
        const Radius.circular(1.4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      const Offset(29.5, 10),
      1.6,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.drawCircle(
      const Offset(34.5, 10),
      1.6,
      Paint()..color = const Color(0xFF4ADE80),
    );

    // Chrome drum porthole ring
    const center = Offset(24, 28.5);
    canvas.drawCircle(
      center,
      10.8,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF475569), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: center, radius: 10.8)),
    );
    canvas.drawCircle(
      center,
      8.6,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF67E8F9), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: center, radius: 8.6)),
    );

    // Swirling ocean-blue wave + bubbles inside drum
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: 8.6)),
    );
    final wave = Path()
      ..moveTo(14, 29)
      ..quadraticBezierTo(19, 25.5, 24, 29)
      ..quadraticBezierTo(29, 32.5, 34, 29)
      ..lineTo(34, 39)
      ..lineTo(14, 39)
      ..close();
    canvas.drawPath(wave, Paint()..color = const Color(0xFF1D4ED8));

    // Soap bubbles
    canvas.drawCircle(
      const Offset(20, 24.5),
      1.7,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      const Offset(27, 23.5),
      1.3,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      const Offset(24.5, 32.5),
      1.4,
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );

    // Specular glass reflection arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 6.4),
      -2.55,
      1.2,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    canvas.restore();
  }

  void _paintApplyLeave(Canvas canvas) {
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(7, 9, 32, 32),
      const Radius.circular(6.5),
    );
    canvas.drawRRect(
      card.shift(const Offset(0, 1.5)),
      Paint()..color = const Color(0x22000000),
    );
    canvas.drawRRect(card, Paint()..color = Colors.white);
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0xFFDDD6FE),
    );

    // Violet header
    canvas.save();
    canvas.clipRRect(card);
    canvas.drawRect(
      const Rect.fromLTWH(7, 9, 32, 10),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(7, 9, 32, 10)),
    );
    canvas.restore();

    // Metallic binder rings
    final ringPaint = Paint()
      ..color = const Color(0xFF6D28D9)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(15, 6), const Offset(15, 11.5), ringPaint);
    canvas.drawLine(const Offset(31, 6), const Offset(31, 11.5), ringPaint);

    // Mini date blocks
    final dotPaint = Paint()..color = const Color(0xFFC4B5FD);
    for (final pos in const [
      Offset(12.5, 24),
      Offset(19.5, 24),
      Offset(26.5, 24),
      Offset(12.5, 31),
      Offset(19.5, 31),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(pos.dx, pos.dy, 4.5, 4),
          const Radius.circular(1),
        ),
        dotPaint,
      );
    }

    // Green approval checkmark badge at bottom-right
    const badgeCenter = Offset(36, 36);
    canvas.drawCircle(badgeCenter, 8, Paint()..color = const Color(0xFF16A34A));
    canvas.drawCircle(
      badgeCenter,
      8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white,
    );
    final check = Path()
      ..moveTo(32.5, 36.2)
      ..lineTo(35, 38.6)
      ..lineTo(39.8, 33.6);
    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _paintGatePass(Canvas canvas) {
    // Top lanyard clip
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(19, 4, 10, 6),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFF64748B),
    );

    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6, 9, 36, 32),
      const Radius.circular(6.5),
    );
    canvas.drawRRect(
      card.shift(const Offset(0, 1.5)),
      Paint()..color = const Color(0x22000000),
    );
    canvas.drawRRect(card, Paint()..color = Colors.white);
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0xFFC7D2FE),
    );

    // Indigo header bar
    canvas.save();
    canvas.clipRRect(card);
    canvas.drawRect(
      const Rect.fromLTWH(6, 9, 36, 8),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF4338CA)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(const Rect.fromLTWH(6, 9, 36, 8)),
    );
    canvas.restore();

    // Avatar silhouette on left
    canvas.drawCircle(
      const Offset(15.5, 24.5),
      3.3,
      Paint()..color = const Color(0xFF4F46E5),
    );
    final shoulders = Path()
      ..moveTo(10.5, 34.5)
      ..quadraticBezierTo(15.5, 28.5, 20.5, 34.5)
      ..close();
    canvas.drawPath(shoulders, Paint()..color = const Color(0xFF6366F1));

    // Gold smart chip + ID lines on right
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(25, 21, 7, 5),
        const Radius.circular(1.2),
      ),
      Paint()..color = const Color(0xFFF59E0B),
    );
    final linePaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(25, 30), const Offset(37, 30), linePaint);
    canvas.drawLine(const Offset(25, 34), const Offset(33, 34), linePaint);
  }

  void _paintAttendance(Canvas canvas) {
    final shield = Path()
      ..moveTo(24, 5)
      ..lineTo(40, 11)
      ..lineTo(40, 23)
      ..cubicTo(40, 33.5, 32, 40, 24, 43)
      ..cubicTo(16, 40, 8, 33.5, 8, 23)
      ..lineTo(8, 11)
      ..close();

    canvas.drawPath(
      shield.shift(const Offset(0, 1.5)),
      Paint()..color = const Color(0x24000000),
    );
    canvas.drawPath(
      shield,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF34D399), Color(0xFF059669)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTRB(8, 5, 40, 43)),
    );

    // Subtle left-half glossy highlight
    final highlight = Path()
      ..moveTo(24, 6.5)
      ..lineTo(9.5, 12)
      ..lineTo(9.5, 23)
      ..cubicTo(9.5, 32.5, 16.5, 38.5, 24, 41.3)
      ..close();
    canvas.drawPath(
      highlight,
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );

    // Crisp white checkmark
    final check = Path()
      ..moveTo(16.5, 24.5)
      ..lineTo(21.5, 29.5)
      ..lineTo(32, 18.5);
    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ServiceArtPainter oldDelegate) {
    return oldDelegate.kind != kind;
  }
}
