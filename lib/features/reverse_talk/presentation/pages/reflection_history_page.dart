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
import 'package:heyfriend/features/chat/domain/repositories/conversation_repository.dart';
import 'package:heyfriend/features/chat/domain/entities/conversation.dart';
import 'package:heyfriend/features/life_events/domain/entities/life_event.dart';
import 'package:heyfriend/features/life_events/domain/usecases/get_life_events_usecase.dart';
import '../../../../core/services/injection_container.dart' as di;

class JournalSectionData {
  final String title;
  final String? mood;
  final String? keyEvent;
  final String? mainThought;

  JournalSectionData({
    required this.title,
    this.mood,
    this.keyEvent,
    this.mainThought,
  });

  bool get isEmpty =>
      (mood == null || mood!.trim().isEmpty || mood!.trim().toLowerCase() == 'neutral') &&
      (keyEvent == null || keyEvent!.trim().isEmpty) &&
      (mainThought == null || mainThought!.trim().isEmpty);
}

class DailyJournal {
  final DateTime date;
  final List<Conversation> conversations;
  final List<ReflectionSession> reflections;
  final List<LifeEvent> lifeEvents;

  DailyJournal({
    required this.date,
    this.conversations = const [],
    this.reflections = const [],
    this.lifeEvents = const [],
  });

  String get overallMood {
    for (final c in conversations) {
      if (c.id.contains('_summary') && c.overallEmotionalState != null) {
        return _getMoodEmoji(c.overallEmotionalState!);
      }
    }
    
    // Fallback: calculate from other conversations
    final moods = conversations
        .where((c) => c.overallEmotionalState != null)
        .map((c) => c.overallEmotionalState!)
        .toList();
    if (moods.isNotEmpty) {
      final counts = <String, int>{};
      for (final m in moods) {
        counts[m] = (counts[m] ?? 0) + 1;
      }
      var topMood = moods.first;
      var maxCount = 0;
      counts.forEach((mood, count) {
        if (count > maxCount) {
          maxCount = count;
          topMood = mood;
        }
      });
      return _getMoodEmoji(topMood);
    }
    return '☀️ Balanced';
  }

  JournalSectionData get morningSection => _getSectionForHours(5, 12, false, 'Morning');
  JournalSectionData get afternoonSection => _getSectionForHours(12, 17, false, 'Afternoon');
  JournalSectionData get eveningSection => _getSectionForHours(17, 24, true, 'Evening');

  JournalSectionData _getSectionForHours(int startHour, int endHour, bool isEvening, String title) {
    String? mood;
    String? keyEvent;
    String? mainThought;

    for (final c in conversations) {
      final hour = c.createdAt.hour;
      final match = isEvening 
          ? (hour >= startHour || hour < 5)
          : (hour >= startHour && hour < endHour);
      if (match && !c.id.contains('_summary')) {
        mood = c.overallEmotionalState;
        if (c.summary != null && c.summary!.startsWith('Main Thought: ')) {
          mainThought = c.summary!.substring('Main Thought: '.length);
        } else {
          mainThought = c.summary;
        }
        break;
      }
    }

    final List<String> eventTitles = [];
    for (final e in lifeEvents) {
      final hour = e.eventDate.hour;
      final match = isEvening
          ? (hour >= startHour || hour < 5)
          : (hour >= startHour && hour < endHour);
      if (match) {
        eventTitles.add(e.title);
      }
    }
    if (eventTitles.isNotEmpty) {
      keyEvent = eventTitles.join(', ');
    }

    return JournalSectionData(
      title: title,
      mood: mood,
      keyEvent: keyEvent,
      mainThought: mainThought,
    );
  }

  String? get dailySummary {
    for (final c in conversations) {
      if (c.id.contains('_summary')) {
        return c.summary;
      }
    }
    return null;
  }

  String? get aiReflection {
    for (final r in reflections) {
      if (r.id.contains('_reflection')) {
        return r.userResponse;
      }
    }
    return null;
  }
}

String _getMoodEmoji(String mood) {
  switch (mood.trim()) {
    case 'Happy': return '😊 Happy';
    case 'Sad': return '😢 Sad';
    case 'Angry': return '😡 Angry';
    case 'Stressed': return '😰 Stressed';
    case 'Anxious': return '😟 Anxious';
    case 'Neutral':
    default:
      return '☀️ Balanced';
  }
}

class ReflectionHistoryPage extends StatefulWidget {
  final String userId;

  const ReflectionHistoryPage({super.key, required this.userId});

  @override
  State<ReflectionHistoryPage> createState() => _ReflectionHistoryPageState();
}

class _ReflectionHistoryPageState extends State<ReflectionHistoryPage> {
  List<Conversation> _conversations = [];
  List<LifeEvent> _lifeEvents = [];
  bool _loadingOthers = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    context.read<ReverseTalkBloc>().add(LoadReflectionSessions(widget.userId));
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _loadingOthers = true;
      _errorMessage = null;
    });

    try {
      final conversationRepo = di.sl<ConversationRepository>();
      final getLifeEventsUseCase = di.sl<GetLifeEventsUseCase>();

      final convResult = await conversationRepo.getUserConversations(widget.userId);
      final eventsResult = await getLifeEventsUseCase(widget.userId);

      convResult.fold(
        (failure) => _errorMessage = failure.message,
        (conversations) => _conversations = conversations,
      );

      eventsResult.fold(
        (failure) => _errorMessage = failure.message,
        (events) => _lifeEvents = events,
      );
    } catch (e) {
      _errorMessage = 'Failed to load journal details: ${e.toString()}';
    } finally {
      if (mounted) {
        setState(() {
          _loadingOthers = false;
        });
      }
    }
  }

  String _formatDate(DateTime dt) {
    final weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final weekday = weekdayNames[dt.weekday - 1];
    final month = months[dt.month - 1];
    return '$weekday, $month ${dt.day}, ${dt.year}';
  }

  List<DailyJournal> _groupEntries(
    List<ReflectionSession> reflections,
    List<Conversation> conversations,
    List<LifeEvent> lifeEvents,
  ) {
    final Map<String, List<ReflectionSession>> groupedReflections = {};
    final Map<String, List<Conversation>> groupedConversations = {};
    final Map<String, List<LifeEvent>> groupedEvents = {};
    final Set<String> dates = {};

    String formatDateKey(DateTime dt) {
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    }

    for (final r in reflections) {
      if (r.createdAt != null) {
        final key = formatDateKey(r.createdAt!);
        groupedReflections.putIfAbsent(key, () => []).add(r);
        dates.add(key);
      }
    }

    for (final c in conversations) {
      final key = formatDateKey(c.createdAt);
      groupedConversations.putIfAbsent(key, () => []).add(c);
      dates.add(key);
    }

    for (final e in lifeEvents) {
      final key = formatDateKey(e.eventDate);
      groupedEvents.putIfAbsent(key, () => []).add(e);
      dates.add(key);
    }

    final List<DailyJournal> journalList = [];
    for (final dateStr in dates) {
      final parts = dateStr.split('-');
      final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      
      journalList.add(DailyJournal(
        date: date,
        reflections: groupedReflections[dateStr] ?? [],
        conversations: groupedConversations[dateStr] ?? [],
        lifeEvents: groupedEvents[dateStr] ?? [],
      ));
    }

    journalList.sort((a, b) => b.date.compareTo(a.date));
    return journalList;
  }

  Widget _buildTimelineSection(JournalSectionData section, IconData icon, Color color, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: const Color(0xFFEAE4D8),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${section.title} Check-in',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2F3437),
                        ),
                      ),
                      if (section.mood != null && section.mood!.isNotEmpty && section.mood!.trim().toLowerCase() != 'neutral')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getMoodEmoji(section.mood!),
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (section.isEmpty)
                    Text(
                      'No entry logged for this period.',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: const Color(0xFF6F746B),
                        fontStyle: FontStyle.italic,
                      ),
                    )
                  else ...[
                    if (section.mainThought != null && section.mainThought!.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(12),
                          border: Border(
                            left: BorderSide(color: color, width: 3),
                          ),
                        ),
                        child: Text(
                          '"${section.mainThought}"',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: const Color(0xFF2F3437),
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (section.keyEvent != null && section.keyEvent!.isNotEmpty)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.star_rounded, size: 14, color: color),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              section.keyEvent!,
                              style: GoogleFonts.outfit(
                                fontSize: 13,
                                color: const Color(0xFF6F746B),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(DailyJournal journal) {
    final summary = journal.dailySummary;
    final reflection = journal.aiReflection;

    if ((summary == null || summary.isEmpty) && (reflection == null || reflection.isEmpty)) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFA7BC73).withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFA7BC73).withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, size: 16, color: Color(0xFFA7BC73)),
              const SizedBox(width: 8),
              Text(
                'DAILY SUMMARY & REFLECTION',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: const Color(0xFFA7BC73),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (summary != null && summary.isNotEmpty) ...[
            Text(
              summary,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2F3437),
                height: 1.4,
              ),
            ),
          ],
          if (reflection != null && reflection.isNotEmpty) ...[
            if (summary != null && summary.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Divider(color: const Color(0xFFA7BC73).withOpacity(0.2)),
              ),
            Text(
              reflection,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: const Color(0xFF6F746B),
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDayCard(DailyJournal journal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFCFBF8),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEAE4D8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F3437).withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card Header: Date & Mood
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _formatDate(journal.date),
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2F3437),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFA7BC73).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  journal.overallMood,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFA7BC73),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Timeline Sections
          _buildTimelineSection(journal.morningSection, Icons.brightness_5_rounded, const Color(0xFFE29B69), false),
          _buildTimelineSection(journal.afternoonSection, Icons.wb_sunny_rounded, const Color(0xFFDCA73E), false),
          _buildTimelineSection(journal.eveningSection, Icons.nights_stay_rounded, const Color(0xFF5D6CAE), true),

          const SizedBox(height: 8),
          
          // Summary & Reflection Card
          _buildSummaryCard(journal),
        ],
      ),
    );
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
          ).then((_) {
            // Reload on return
            context.read<ReverseTalkBloc>().add(LoadReflectionSessions(widget.userId));
            _loadAllData();
          });
        },
        backgroundColor: const Color(0xFFA7BC73),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  HeyFriendLogo(size: 36, color: const Color(0xFFA7BC73)),
                  const SizedBox(width: 12),
                  Text(
                    'HeyFriend',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2F3437),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'Daily Journal',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2F3437),
                ),
              ),
            ),
            const SizedBox(height: 8),
            
            // Journal Feed List
            Expanded(
              child: _loadingOthers
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFA7BC73)),
                      ),
                    )
                  : BlocBuilder<ReverseTalkBloc, ReverseTalkState>(
                      builder: (context, state) {
                        if (state is ReverseTalkLoading) {
                          return const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFA7BC73)),
                            ),
                          );
                        } else if (state is ReverseTalkError || _errorMessage != null) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Text(
                                _errorMessage ?? (state as ReverseTalkError).message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Color(0xFFD97A7A), fontSize: 14),
                              ),
                            ),
                          );
                        } else if (state is ReverseTalkLoaded) {
                          final journals = _groupEntries(state.sessions, _conversations, _lifeEvents);
                          if (journals.isEmpty) {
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
                                    'Start speaking with HeyFriend to log your first journal entry.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 14),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            itemCount: journals.length,
                            itemBuilder: (context, index) {
                              return _buildDayCard(journals[index]);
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
