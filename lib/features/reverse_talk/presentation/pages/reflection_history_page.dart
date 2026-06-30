import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heyfriend/core/widgets/hey_friend_logo.dart';
import '../../domain/entities/reflection_session.dart';
import '../bloc/reverse_talk_bloc.dart';
import '../bloc/reverse_talk_event.dart';
import '../bloc/reverse_talk_state.dart';
import 'package:heyfriend/features/chat/presentation/pages/chat_page.dart';
import 'package:heyfriend/features/chat/presentation/bloc/chat_bloc.dart';
import '../../../../core/services/injection_container.dart' as di;

class ReflectionHistoryPage extends StatefulWidget {
  final String userId;

  const ReflectionHistoryPage({super.key, required this.userId});

  @override
  State<ReflectionHistoryPage> createState() => _ReflectionHistoryPageState();
}

class _ReflectionHistoryPageState extends State<ReflectionHistoryPage> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> _categories = [
    'All',
    'Academic',
    'Career',
    'Health',
    'Personal Growth',
    'Relationship',
    'Emotional Well-being',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    context.read<ReverseTalkBloc>().add(LoadReflectionSessions(widget.userId));
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final month = months[dt.month - 1];
    final day = dt.day;
    final year = dt.year;
    
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    
    return '$month $day, $year • $hour:$minute $period';
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Academic':
        return const Color(0xFFA7BC73);
      case 'Career':
        return const Color(0xFFB9C98A);
      case 'Health':
        return const Color(0xFF74A86A);
      case 'Personal Growth':
        return const Color(0xFFE8C36A);
      case 'Relationship':
        return const Color(0xFFD97A7A);
      case 'Emotional Well-being':
        return const Color(0xFFA7BC73);
      case 'Other':
      default:
        return const Color(0xFF6F746B);
    }
  }

  List<ReflectionSession> _filterSessions(List<ReflectionSession> sessions) {
    return sessions.where((s) {
      final matchesCategory = _selectedCategory == 'All' || s.topicCategory.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          (s.questionText.toLowerCase().contains(_searchQuery) ||
           s.userResponse.toLowerCase().contains(_searchQuery) ||
           s.topicCategory.toLowerCase().contains(_searchQuery));
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F1),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (_) => di.sl<ChatBloc>(),
                child: const ChatPage(),
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFFA7BC73),
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.mic),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
                style: const TextStyle(color: Color(0xFF2F3437)),
                decoration: InputDecoration(
                  hintText: 'Search reflections...',
                  hintStyle: const TextStyle(color: Color(0xFF6F746B)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF6F746B)),
                  filled: true,
                  fillColor: const Color(0xFFFCFBF8),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Color(0xFFEAE4D8)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Color(0xFFA7BC73)),
                  ),
                ),
              ),
            ),

            // Category Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        category,
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF2F3437),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        }
                      },
                      selectedColor: const Color(0xFFA7BC73),
                      backgroundColor: const Color(0xFFFCFBF8),
                      side: BorderSide(
                        color: isSelected 
                            ? const Color(0xFFA7BC73) 
                            : const Color(0xFFEAE4D8),
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 8),

            // Sessions List
            Expanded(
              child: BlocBuilder<ReverseTalkBloc, ReverseTalkState>(
                builder: (context, state) {
                  if (state is ReverseTalkLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFA7BC73)),
                      ),
                    );
                  } else if (state is ReverseTalkError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFD97A7A), fontSize: 14),
                        ),
                      ),
                    );
                  } else if (state is ReverseTalkLoaded) {
                    final filteredList = _filterSessions(state.sessions);
                    if (filteredList.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            HeyFriendLogo(
                              size: 64,
                              color: const Color(0xFF6F746B).withValues(alpha: 0.2),
                              heartColor: const Color(0xFFF8F6F1),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _selectedCategory == 'All'
                                  ? 'No reflections logged yet.'
                                  : 'No reflections in $_selectedCategory.',
                              style: const TextStyle(color: Color(0xFF6F746B), fontSize: 15),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final session = filteredList[index];
                        final categoryColor = _getCategoryColor(session.topicCategory);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCFBF8),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2F3437).withValues(alpha: 0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Category tag & Date
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: categoryColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        session.topicCategory,
                                        style: GoogleFonts.outfit(
                                          color: categoryColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _formatDateTime(session.createdAt),
                                      style: const TextStyle(
                                        color: Color(0xFF6F746B),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                
                                // AI Socratic Question section
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 2),
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFA7BC73).withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.help_outline_rounded,
                                        size: 14,
                                        color: Color(0xFFA7BC73),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        session.questionText,
                                        style: GoogleFonts.outfit(
                                          color: const Color(0xFF2F3437),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
                                  child: Divider(color: Color(0xFFEAE4D8), height: 1),
                                ),

                                // User Response section
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 2),
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFB9C98A).withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.forum_outlined,
                                        size: 14,
                                        color: Color(0xFFB9C98A),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        session.userResponse,
                                        style: const TextStyle(
                                          color: Color(0xFF6F746B),
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
}
