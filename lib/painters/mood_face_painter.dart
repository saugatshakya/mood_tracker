import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';

class MoodFacePainter extends CustomPainter {
  final Mood mood;
  final Color color;

  MoodFacePainter({required this.mood, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final s = side / 100;
    final cx = size.width / 2;
    final cy = size.height / 2;

    final bgPaint = Paint()
      ..color = color.withAlpha(25)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(cx, cy), 42 * s, bgPaint);
    canvas.drawCircle(Offset(cx, cy), 42 * s, strokePaint);

    switch (mood) {
      case Mood.happy:
        _drawHappy(canvas, cx, cy, s, strokePaint, fillPaint);
      case Mood.neutral:
        _drawNeutral(canvas, cx, cy, s, strokePaint);
      case Mood.sad:
        _drawSad(canvas, cx, cy, s, strokePaint, fillPaint);
    }
  }

  void _drawHappy(Canvas canvas, double cx, double cy, double s, Paint stroke, Paint fill) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * s
      ..strokeCap = StrokeCap.round;

    // Eyes — happy closed arcs (^_^)
    final eyeSize = 7 * s;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx - 14 * s, cy - 8 * s), radius: eyeSize),
      math.pi,
      -math.pi,
      false,
      p,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx + 14 * s, cy - 8 * s), radius: eyeSize),
      math.pi,
      -math.pi,
      false,
      p,
    );

    // Eyebrows — lifted and angled
    canvas.drawLine(
      Offset(cx - 24 * s, cy - 24 * s),
      Offset(cx - 10 * s, cy - 28 * s),
      p..strokeWidth = 2.5 * s,
    );
    canvas.drawLine(
      Offset(cx + 10 * s, cy - 28 * s),
      Offset(cx + 24 * s, cy - 24 * s),
      p..strokeWidth = 2.5 * s,
    );

    // Cheeks — rosy circles
    canvas.drawCircle(
      Offset(cx - 24 * s, cy + 4 * s),
      5 * s,
      Paint()..color = color.withAlpha(40)..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(cx + 24 * s, cy + 4 * s),
      5 * s,
      Paint()..color = color.withAlpha(40)..style = PaintingStyle.fill,
    );

    // Mouth — wide warm smile
    canvas.drawArc(
      Rect.fromLTWH(cx - 20 * s, cy + 2 * s, 40 * s, 28 * s),
      0.2,
      math.pi - 0.4,
      false,
      p..strokeWidth = 3.0 * s,
    );
  }

  void _drawNeutral(Canvas canvas, double cx, double cy, double s, Paint stroke) {
    // Eyes — open dots
    canvas.drawCircle(Offset(cx - 14 * s, cy - 8 * s), 4.5 * s, stroke);
    canvas.drawCircle(Offset(cx + 14 * s, cy - 8 * s), 4.5 * s, stroke);

    // Eyebrows — flat, relaxed
    canvas.drawLine(
      Offset(cx - 24 * s, cy - 24 * s),
      Offset(cx - 5 * s, cy - 24 * s),
      stroke..strokeWidth = 2.5 * s,
    );
    canvas.drawLine(
      Offset(cx + 5 * s, cy - 24 * s),
      Offset(cx + 24 * s, cy - 24 * s),
      stroke..strokeWidth = 2.5 * s,
    );

    // Mouth — small straight line
    canvas.drawLine(
      Offset(cx - 12 * s, cy + 16 * s),
      Offset(cx + 12 * s, cy + 16 * s),
      stroke,
    );
  }

  void _drawSad(Canvas canvas, double cx, double cy, double s, Paint stroke, Paint fill) {
    // Eyes — droopy half-closed
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx - 14 * s, cy - 6 * s), radius: 5 * s),
      0.1,
      math.pi - 0.2,
      false,
      stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx + 14 * s, cy - 6 * s), radius: 5 * s),
      0.1,
      math.pi - 0.2,
      false,
      stroke,
    );

    // Eyebrows — angled inward-up (worried)
    canvas.drawLine(
      Offset(cx - 24 * s, cy - 22 * s),
      Offset(cx - 10 * s, cy - 28 * s),
      stroke..strokeWidth = 2.5 * s,
    );
    canvas.drawLine(
      Offset(cx + 10 * s, cy - 28 * s),
      Offset(cx + 24 * s, cy - 22 * s),
      stroke..strokeWidth = 2.5 * s,
    );

    // Mouth — downward arc
    canvas.drawArc(
      Rect.fromLTWH(cx - 16 * s, cy + 8 * s, 32 * s, 20 * s),
      math.pi + 0.3,
      math.pi - 0.6,
      false,
      stroke..strokeWidth = 3.0 * s,
    );

    // Single tear
    final tearPath = Path()
      ..moveTo(cx + 24 * s, cy - 2 * s)
      ..quadraticBezierTo(cx + 28 * s, cy + 4 * s, cx + 24 * s, cy + 7 * s)
      ..close();
    canvas.drawPath(tearPath, fill);
  }

  @override
  bool shouldRepaint(covariant MoodFacePainter oldDelegate) =>
      oldDelegate.mood != mood || oldDelegate.color != color;
}
