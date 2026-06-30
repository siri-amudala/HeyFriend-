import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/goal.dart';
import '../bloc/goals_bloc.dart';
import '../bloc/goals_event.dart';
import '../bloc/goals_state.dart';
import '../widgets/create_edit_goal_dialog.dart';

class GoalsDashboardPage extends StatefulWidget {
  final String userId;

  const GoalsDashboardPage({super.key, required this.userId});

  @override
  State<GoalsDashboardPage> createState() => _GoalsDashboardPageState();
}

class _GoalsDashboardPageState extends State<GoalsDashboardPage> {
  String _selectedCategory = 'All';
  String _selectedStatusFilter = 'All'; // 'All', 'Active', 'Completed'

  final List<String> _categories = ['All', 'Academic', 'Career', 'Health', 'Personal Development', 'Other'];

  // Recommended nature/growth goals
  final List<Map<String, String>> _recommendedGoals = [
    {
      'title': 'Drink more water',
      'desc': 'Stay hydrated with at least 8 cups (64 oz) daily.',
      'cat': 'Health',
      'priority': 'Medium',
    },
    {
      'title': 'Sleep before 11 PM',
      'desc': 'Unwind early for deeper restorative rest.',
      'cat': 'Health',
      'priority': 'High',
    },
    {
      'title': 'Walk 20 minutes',
      'desc': 'Clear your thoughts with a daily outdoor stroll.',
      'cat': 'Health',
      'priority': 'Low',
    },
    {
      'title': 'Practice gratitude',
      'desc': 'Note three small warm moments every evening.',
      'cat': 'Personal Development',
      'priority': 'Medium',
    },
    {
      'title': 'Study 2 hours',
      'desc': 'Focused deep study sessions with no screen alerts.',
      'cat': 'Academic',
      'priority': 'Medium',
    },
  ];

  @override
  void initState() {
    super.initState();
    context.read<GoalsBloc>().add(LoadGoals(widget.userId));
  }

  void _openCreateDialog() async {
    final result = await showDialog<Goal>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => CreateEditGoalDialog(userId: widget.userId),
    );
    if (result != null && mounted) {
      context.read<GoalsBloc>().add(AddGoal(result));
    }
  }

  void _openEditDialog(Goal goal) async {
    final result = await showDialog<Goal>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => CreateEditGoalDialog(goal: goal, userId: widget.userId),
    );
    if (result != null && mounted) {
      context.read<GoalsBloc>().add(UpdateGoalEvent(result));
    }
  }

  void _addRecommendedGoal(Map<String, String> rec) {
    final newGoal = Goal(
      id: const Uuid().v4(),
      userId: widget.userId,
      title: rec['title']!,
      description: rec['desc']!,
      category: rec['cat']!,
      type: 'Short-Term',
      startDate: DateTime.now(),
      targetDate: DateTime.now().add(const Duration(days: 7)),
      priority: rec['priority']!,
      progressPercentage: 0,
      status: 'Not Started',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    context.read<GoalsBloc>().add(AddGoal(newGoal));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${rec['title']}" to your active goals!', style: GoogleFonts.outfit(color: Colors.white)),
        backgroundColor: const Color(0xFF74A86A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _deleteGoal(String goalId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFCFBF8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Delete Goal',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF2F3437)),
        ),
        content: Text(
          'Are you sure you want to delete this goal?',
          style: GoogleFonts.outfit(color: const Color(0xFF6F746B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF6F746B))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<GoalsBloc>().add(DeleteGoalEvent(goalId: goalId, userId: widget.userId));
            },
            child: Text('Delete', style: GoogleFonts.outfit(color: const Color(0xFFC97B7B), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _toggleGoalCompletion(Goal goal) {
    final isCompleted = goal.status == 'Completed';
    final updatedGoal = goal.copyWith(
      status: isCompleted ? 'In Progress' : 'Completed',
      progressPercentage: isCompleted ? 50 : 100,
      updatedAt: DateTime.now(),
    );
    context.read<GoalsBloc>().add(UpdateGoalEvent(updatedGoal));
  }

  List<Goal> _filterGoals(List<Goal> goals) {
    return goals.where((g) {
      final matchesCategory = _selectedCategory == 'All' || g.category == _selectedCategory;
      bool matchesStatus = true;
      if (_selectedStatusFilter == 'Active') {
        matchesStatus = g.status != 'Completed';
      } else if (_selectedStatusFilter == 'Completed') {
        matchesStatus = g.status == 'Completed';
      }
      return matchesCategory && matchesStatus;
    }).toList();
  }

  int _getRemainingDays(DateTime targetDate) {
    final today = DateTime.now();
    final cleanToday = DateTime(today.year, today.month, today.day);
    final cleanTarget = DateTime(targetDate.year, targetDate.month, targetDate.day);
    return cleanTarget.difference(cleanToday).inDays;
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFC97B7B); // Muted Red
      case 'medium':
        return const Color(0xFFDCAE76); // Warm ochre
      case 'low':
      default:
        return const Color(0xFFA7BC73); // Sage Green
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2F3437), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Goals & Growth',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2F3437),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Color(0xFFA7BC73), size: 28),
            onPressed: _openCreateDialog,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Recommended quick goals block
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Text(
                'RECOMMENDED FOR WELLNESS',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: const Color(0xFF6F746B),
                ),
              ),
            ),
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _recommendedGoals.length,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemBuilder: (context, index) {
                  final rec = _recommendedGoals[index];
                  return Container(
                    width: 200,
                    margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCFBF8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEAE4D8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rec['title']!,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2F3437),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Expanded(
                                child: Text(
                                  rec['desc']!,
                                  style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    color: const Color(0xFF6F746B),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => _addRecommendedGoal(rec),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'Add',
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFA7BC73),
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(Icons.add, size: 12, color: Color(0xFFA7BC73)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Filter Segment
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  _buildStatusFilterButton('All'),
                  const SizedBox(width: 8),
                  _buildStatusFilterButton('Active'),
                  const SizedBox(width: 8),
                  _buildStatusFilterButton('Completed'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Horizontal Categories scroll
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(
                        cat,
                        style: GoogleFonts.outfit(
                          color: isSelected ? Colors.white : const Color(0xFF6F746B),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFFA7BC73),
                      backgroundColor: const Color(0xFFFCFBF8),
                      checkmarkColor: Colors.white,
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : const Color(0xFFEAE4D8),
                      ),
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            _selectedCategory = cat;
                          });
                        }
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Goals List Block
            Expanded(
              child: BlocBuilder<GoalsBloc, GoalsState>(
                builder: (context, state) {
                  if (state is GoalsLoading) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFA7BC73)));
                  } else if (state is GoalsError) {
                    return Center(
                      child: Text(
                        state.message,
                        style: GoogleFonts.outfit(color: const Color(0xFFC97B7B)),
                      ),
                    );
                  } else if (state is GoalsLoaded) {
                    final filtered = _filterGoals(state.goals);
                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.track_changes, size: 64, color: const Color(0xFF6F746B).withValues(alpha: 0.15)),
                              const SizedBox(height: 16),
                              Text(
                                'No goals found',
                                style: GoogleFonts.outfit(fontSize: 18, color: const Color(0xFF6F746B), fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Let's create a new goal or select a recommended one to start mapping your personal growth companions!",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(color: const Color(0xFF6F746B).withValues(alpha: 0.7), fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filtered.length,
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                      itemBuilder: (context, index) {
                        final goal = filtered[index];
                        final remainingDays = _getRemainingDays(goal.targetDate);
                        String remainingDaysText;
                        Color remainingColor = const Color(0xFF6F746B);
                        if (remainingDays < 0) {
                          remainingDaysText = 'Overdue by ${remainingDays.abs()} days';
                          remainingColor = const Color(0xFFC97B7B);
                        } else if (remainingDays == 0) {
                          remainingDaysText = 'Due today';
                          remainingColor = const Color(0xFFDCAE76);
                        } else {
                          remainingDaysText = '$remainingDays days remaining';
                        }

                        final isCompleted = goal.status == 'Completed';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCFBF8),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isCompleted ? const Color(0xFFA7BC73).withValues(alpha: 0.4) : const Color(0xFFEAE4D8),
                              width: isCompleted ? 2.0 : 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2F3437).withValues(alpha: 0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Complete Checkbox Action
                                  GestureDetector(
                                    onTap: () => _toggleGoalCompletion(goal),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 250),
                                      margin: const EdgeInsets.only(top: 2, right: 12),
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isCompleted ? const Color(0xFFA7BC73) : Colors.transparent,
                                        border: Border.all(
                                          color: isCompleted ? const Color(0xFFA7BC73) : const Color(0xFF6F746B).withValues(alpha: 0.6),
                                          width: 2,
                                        ),
                                      ),
                                      child: isCompleted
                                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                                          : null,
                                    ),
                                  ),

                                  // Title & Category
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          goal.title,
                                          style: GoogleFonts.outfit(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF2F3437),
                                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            _buildBadge(goal.category, const Color(0xFFA7BC73).withValues(alpha: 0.12), const Color(0xFFA7BC73)),
                                            _buildBadge(goal.type, const Color(0xFFEAE4D8).withValues(alpha: 0.4), const Color(0xFF6F746B)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Edit & Delete Options
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, color: Color(0xFF6F746B), size: 18),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () => _openEditDialog(goal),
                                      ),
                                      const SizedBox(width: 12),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFC97B7B), size: 18),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () => _deleteGoal(goal.id),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (goal.description != null && goal.description!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.only(left: 36.0),
                                  child: Text(
                                    goal.description!,
                                    style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 13),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),

                              // Progress Slider Indicator
                              Padding(
                                padding: const EdgeInsets.only(left: 36.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: goal.progressPercentage / 100,
                                          backgroundColor: const Color(0xFFF8F6F1),
                                          valueColor: AlwaysStoppedAnimation<Color>(_getPriorityColor(goal.priority)),
                                          minHeight: 6,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      '${goal.progressPercentage}%',
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _getPriorityColor(goal.priority),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Remaining days & Priority
                              Padding(
                                padding: const EdgeInsets.only(left: 36.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.schedule, size: 14, color: remainingColor),
                                        const SizedBox(width: 4),
                                        Text(
                                          remainingDaysText,
                                          style: GoogleFonts.outfit(color: remainingColor, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Icon(Icons.flag_outlined, size: 14, color: _getPriorityColor(goal.priority)),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${goal.priority} Priority',
                                          style: GoogleFonts.outfit(color: _getPriorityColor(goal.priority), fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFilterButton(String filter) {
    final isSelected = _selectedStatusFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStatusFilter = filter;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFA7BC73) : const Color(0xFFFCFBF8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFEAE4D8),
          ),
        ),
        child: Text(
          filter,
          style: GoogleFonts.outfit(
            color: isSelected ? Colors.white : const Color(0xFF6F746B),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.outfit(color: textColor, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
