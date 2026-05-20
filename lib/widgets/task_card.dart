import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/routine_task.dart';
import '../providers/theme_provider.dart';
import 'glassmorphic_container.dart';

class TaskCard extends StatefulWidget {
  final RoutineTask task;
  final bool isCompleted;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.isCompleted,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> with SingleTickerProviderStateMixin {
  late AnimationController _checkController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.25), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _checkController, curve: Curves.easeInOut));

    if (widget.isCompleted) {
      _checkController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCompleted != widget.isCompleted) {
      if (widget.isCompleted) {
        _checkController.forward();
      } else {
        _checkController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: widget.isCompleted ? 0.65 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        child: GlassmorphicContainer(
          borderRadius: 20.0,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              // 1. Spring-loaded Checkmark Button
              GestureDetector(
                onTap: widget.onToggle,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.isCompleted
                            ? Colors.transparent
                            : themeProvider.textColor.withOpacity(0.35),
                        width: 2.0,
                      ),
                      gradient: widget.isCompleted
                          ? LinearGradient(
                              colors: themeProvider.accentGradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      boxShadow: widget.isCompleted
                          ? [
                              BoxShadow(
                                color: themeProvider.accentGradient[0].withOpacity(0.4),
                                blurRadius: 10,
                                spreadRadius: 1,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    child: widget.isCompleted
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 18,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 16.0),

              // 2. Task Details (Title & Time)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                        color: widget.isCompleted
                            ? themeProvider.textColor.withOpacity(0.5)
                            : themeProvider.textColor,
                        decoration: widget.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                      child: Text(
                        widget.task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_filled,
                          size: 14,
                          color: themeProvider.textSubtitleColor.withOpacity(0.6),
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          widget.task.time,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.0,
                            color: themeProvider.textSubtitleColor,
                          ),
                        ),
                        if (widget.task.hasReminder) ...[
                          const SizedBox(width: 8.0),
                          Icon(
                            Icons.notifications_active,
                            size: 13,
                            color: themeProvider.primaryGradient[0].withOpacity(0.8),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // 3. Edit & Delete Actions (Custom Glass Button)
              Theme(
                data: Theme.of(context).copyWith(
                  cardColor: themeProvider.scaffoldBackground.withOpacity(0.95),
                ),
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: themeProvider.textColor.withOpacity(0.6),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: themeProvider.glassBorder, width: 1),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      widget.onEdit();
                    } else if (value == 'delete') {
                      widget.onDelete();
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_rounded, color: themeProvider.textColor, size: 18),
                          const SizedBox(width: 10),
                          Text(
                            'Edit Task',
                            style: TextStyle(color: themeProvider.textColor, fontFamily: 'Outfit'),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 18),
                          const SizedBox(width: 10),
                          const Text(
                            'Delete Task',
                            style: TextStyle(color: Colors.redAccent, fontFamily: 'Outfit'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
