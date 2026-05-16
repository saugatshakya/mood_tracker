import 'dart:math';
import 'package:flutter/material.dart';
import '../models/mood_entry.dart';
import '../painters/mood_face_painter.dart';
import '../theme/app_theme.dart';

class TimelineTile extends StatefulWidget {
  final MoodEntry? entry;
  final DateTime date;

  const TimelineTile({super.key, required this.entry, required this.date});

  @override
  State<TimelineTile> createState() => _TimelineTileState();
}

class _TimelineTileState extends State<TimelineTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _spin;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _spin = Tween(begin: 0.0, end: 2 * pi)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _dayAbbr {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[widget.date.weekday - 1];
  }

  bool get _isToday {
    final now = DateTime.now();
    return widget.date.year == now.year &&
        widget.date.month == now.month &&
        widget.date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final hasEntry = widget.entry != null;
    final color = hasEntry ? moodColor(widget.entry!.mood) : Colors.grey.shade300;

    return GestureDetector(
      onTap: hasEntry ? () => _controller.forward(from: 0) : null,
      child: AnimatedBuilder(
        animation: _spin,
        builder: (context, child) {
          final glowIntensity = sin(_controller.value * pi);
          final glowAlpha = 18 + (glowIntensity * 80).round();
          final glowBlur = 6 + glowIntensity * 16;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _dayAbbr,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: hasEntry ? color : Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 1),
              Container(
                width: _isToday ? 20 : 18,
                height: _isToday ? 20 : 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasEntry ? color : Colors.grey.shade200,
                ),
                child: Center(
                  child: Text(
                    '${widget.date.day}',
                    style: TextStyle(
                      fontSize: _isToday ? 10 : 9,
                      fontWeight: FontWeight.w700,
                      color: hasEntry || _isToday ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Transform.rotate(
                angle: _spin.value,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasEntry ? color.withAlpha(18) : Colors.grey.shade50,
                    border: Border.all(
                      color: hasEntry ? color.withAlpha(80) : Colors.grey.shade200,
                      width: _isToday ? 2.5 : 1.5,
                    ),
                    boxShadow: hasEntry
                        ? [
                            BoxShadow(
                              color: color.withAlpha(glowAlpha),
                              blurRadius: glowBlur,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: hasEntry
                      ? Padding(
                          padding: const EdgeInsets.all(5),
                          child: CustomPaint(
                            painter: MoodFacePainter(mood: widget.entry!.mood, color: color),
                          ),
                        )
                      : Icon(Icons.remove, color: Colors.grey.shade300, size: 14),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
