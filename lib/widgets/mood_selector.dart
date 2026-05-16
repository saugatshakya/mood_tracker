import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/mood_entry.dart';
import '../painters/mood_face_painter.dart';
import '../providers/mood_provider.dart';
import '../theme/app_theme.dart';

class MoodSelector extends StatefulWidget {
  const MoodSelector({super.key});

  @override
  State<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends State<MoodSelector>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<MoodProvider>().entries;
    final today = DateTime.now();
    final todayEntry = entries.cast<MoodEntry?>().lastWhere(
          (e) =>
              e!.date.year == today.year &&
              e.date.month == today.month &&
              e.date.day == today.day,
          orElse: () => null,
        );
    final mood = todayEntry?.mood;
    final hasMood = mood != null;
    final color = hasMood ? moodColor(mood) : const Color(0xFFB0BEC5);

    return GestureDetector(
      onTap: () => _showMoodPicker(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => Transform.scale(
              scale: hasMood ? _pulse.value : 1.0,
              child: child,
            ),
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withAlpha(40),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(170, 170),
                    painter: MoodRingPainter(color: color, progress: hasMood ? 1.0 : 0.0),
                  ),
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: CustomPaint(
                      painter: MoodFacePainter(
                        mood: mood ?? Mood.neutral,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: hasMood ? color.withAlpha(18) : Colors.white.withAlpha(200),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: hasMood ? color.withAlpha(50) : Colors.black.withAlpha(16),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasMood ? Icons.edit : Icons.touch_app,
                  size: 15,
                  color: hasMood ? color : const Color(0xFF90A4AE),
                ),
                const SizedBox(width: 6),
                Text(
                  hasMood ? 'Tap to update' : 'How are you feeling?',
                  style: GoogleFonts.fredoka(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: hasMood ? color : const Color(0xFF90A4AE),
                  ),
                ),
              ],
            ),
          ),
          if (hasMood) ...[
            const SizedBox(height: 6),
            Text(
              moodLabel(mood).toUpperCase(),
              style: GoogleFonts.righteous(
                fontSize: 32,
                color: color,
                height: 1.1,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showMoodPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(25),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'How are you feeling?',
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3142),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap a mood to log your entry for today',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 20),
              for (final mood in Mood.values) ...[
                _MoodOptionCard(mood: mood),
                if (mood != Mood.values.last) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodOptionCard extends StatelessWidget {
  final Mood mood;

  const _MoodOptionCard({required this.mood});

  @override
  Widget build(BuildContext context) {
    final color = moodColor(mood);
    return Material(
      color: moodBackground(mood),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          context.read<MoodProvider>().addEntry(mood);
          Navigator.pop(context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withAlpha(25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: MoodFacePainter(mood: mood, color: color),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moodLabel(mood).toUpperCase(),
                      style: GoogleFonts.righteous(
                        fontSize: 16,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      moodDescription(mood),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_forward_ios, size: 12, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MoodRingPainter extends CustomPainter {
  final Color color;
  final double progress;

  MoodRingPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 3;

    final bgPaint = Paint()
      ..color = color.withAlpha(20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    canvas.drawCircle(center, radius, bgPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.57,
        6.28 * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant MoodRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}
