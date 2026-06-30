import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/life_event.dart';
import '../bloc/life_events_bloc.dart';
import '../bloc/life_events_event.dart';
import '../bloc/life_events_state.dart';
import '../widgets/create_edit_life_event_dialog.dart';

class LifeEventsTimelinePage extends StatefulWidget {
  final String userId;

  const LifeEventsTimelinePage({super.key, required this.userId});

  @override
  State<LifeEventsTimelinePage> createState() => _LifeEventsTimelinePageState();
}

class _LifeEventsTimelinePageState extends State<LifeEventsTimelinePage> {
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', 'Education', 'Career', 'Relationship', 'Health', 'Personal Achievement', 'Other'];

  @override
  void initState() {
    super.initState();
    context.read<LifeEventsBloc>().add(LoadLifeEvents(widget.userId));
  }

  void _openCreateDialog() async {
    final result = await showDialog<LifeEvent>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => CreateEditLifeEventDialog(userId: widget.userId),
    );
    if (result != null && mounted) {
      context.read<LifeEventsBloc>().add(AddLifeEvent(result));
    }
  }

  void _openEditDialog(LifeEvent event) async {
    final result = await showDialog<LifeEvent>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => CreateEditLifeEventDialog(event: event, userId: widget.userId),
    );
    if (result != null && mounted) {
      context.read<LifeEventsBloc>().add(UpdateLifeEventEvent(result));
    }
  }

  void _deleteEvent(String eventId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2F),
        title: Text('Delete Milestone', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
        content: const Text('Are you sure you want to delete this life milestone from your timeline?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<LifeEventsBloc>().add(DeleteLifeEventEvent(eventId: eventId, userId: widget.userId));
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  List<LifeEvent> _filterEvents(List<LifeEvent> events) {
    if (_selectedCategory == 'All') return events;
    return events.where((e) => e.category == _selectedCategory).toList();
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Education':
        return Icons.school_outlined;
      case 'Career':
        return Icons.work_outline;
      case 'Relationship':
        return Icons.favorite_border;
      case 'Health':
        return Icons.healing_outlined;
      case 'Personal Achievement':
        return Icons.emoji_events_outlined;
      case 'Other':
      default:
        return Icons.star_border;
    }
  }

  Color _getImpactColor(String impact) {
    switch (impact) {
      case 'Positive':
        return const Color(0xFF00E676);
      case 'Negative':
        return const Color(0xFFFF5252);
      case 'Neutral':
      default:
        return Colors.white54;
    }
  }

  String _getImpactEmoji(String impact) {
    switch (impact) {
      case 'Positive':
        return '🌱 Positive';
      case 'Negative':
        return '⛈️ Negative';
      case 'Neutral':
      default:
        return '🌤️ Neutral';
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0F1A), Color(0xFF13132B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Life Timeline',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFF6C63FF), size: 30),
                      onPressed: _openCreateDialog,
                    ),
                  ],
                ),
              ),

              // Categories Selector list
              SizedBox(
                height: 40,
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
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white60,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFF6C63FF),
                        backgroundColor: const Color(0xFF1E1E2F),
                        checkmarkColor: Colors.white,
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
              const SizedBox(height: 20),

              // Timeline List view
              Expanded(
                child: BlocBuilder<LifeEventsBloc, LifeEventsState>(
                  builder: (context, state) {
                    if (state is LifeEventsLoading) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
                    } else if (state is LifeEventsError) {
                      return Center(child: Text(state.message, style: const TextStyle(color: Colors.redAccent)));
                    } else if (state is LifeEventsLoaded) {
                      final filtered = _filterEvents(state.lifeEvents);
                      if (filtered.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.auto_stories, size: 64, color: Colors.white.withValues(alpha: 0.15)),
                                const SizedBox(height: 16),
                                Text(
                                  'Timeline is empty',
                                  style: GoogleFonts.outfit(fontSize: 18, color: Colors.white38, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Add major life milestones like graduation, promotions, relationships, or health milestones to customize companion support.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white24, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Stack(
                        children: [
                          // Vertical timeline line
                          Position(
                            left: 36,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              width: 2,
                              color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                            ),
                          ),
                          
                          // Timeline list builder
                          ListView.builder(
                            itemCount: filtered.length,
                            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
                            itemBuilder: (context, index) {
                              final event = filtered[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Timeline Node Icon bubble
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E1E2F),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFF6C63FF),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF6C63FF).withValues(alpha: 0.25),
                                            blurRadius: 8,
                                          )
                                        ],
                                      ),
                                      child: Icon(
                                        _getCategoryIcon(event.category),
                                        size: 16,
                                        color: const Color(0xFF6C63FF),
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    // Timeline card details
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1E1E2F).withValues(alpha: 0.7),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        event.title,
                                                        style: GoogleFonts.outfit(
                                                          fontSize: 16,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        _formatDate(event.eventDate),
                                                        style: const TextStyle(
                                                          color: Colors.white38,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                _buildImpactBadge(event.emotionalImpact),
                                              ],
                                            ),
                                            if (event.description != null && event.description!.isNotEmpty) ...[
                                              const SizedBox(height: 12),
                                              Text(
                                                event.description!,
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 13,
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                            const SizedBox(height: 12),
                                            const Divider(color: Colors.white10, height: 1),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    event.category,
                                                    style: const TextStyle(
                                                      color: Color(0xFF8C86FF),
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                Row(
                                                  children: [
                                                    IconButton(
                                                      icon: const Icon(Icons.edit, color: Colors.white54, size: 18),
                                                      padding: EdgeInsets.zero,
                                                      constraints: const BoxConstraints(),
                                                      onPressed: () => _openEditDialog(event),
                                                    ),
                                                    const SizedBox(width: 16),
                                                    IconButton(
                                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                                                      padding: EdgeInsets.zero,
                                                      constraints: const BoxConstraints(),
                                                      onPressed: () => _deleteEvent(event.id),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImpactBadge(String emotionalImpact) {
    final impactColor = _getImpactColor(emotionalImpact);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: impactColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: impactColor.withValues(alpha: 0.25)),
      ),
      child: Text(
        _getImpactEmoji(emotionalImpact),
        style: TextStyle(
          color: impactColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// Simple Helper Positioning wrapper to fix standard Row overlay matching
class Position extends StatelessWidget {
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
  final Widget child;

  const Position({super.key, this.left, this.top, this.right, this.bottom, required this.child});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      child: child,
    );
  }
}
