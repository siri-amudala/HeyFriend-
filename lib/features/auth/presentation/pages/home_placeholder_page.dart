import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:heyfriend/core/widgets/hey_friend_logo.dart';
import '../../domain/entities/user_profile.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';

import 'package:heyfriend/features/chat/presentation/pages/chat_page.dart';
import 'package:heyfriend/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:heyfriend/features/goals/presentation/pages/goals_dashboard_page.dart';
import 'package:heyfriend/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:heyfriend/features/reverse_talk/presentation/pages/reflection_history_page.dart';
import 'package:heyfriend/features/reverse_talk/presentation/bloc/reverse_talk_bloc.dart';
import 'package:heyfriend/features/insights/presentation/pages/insights_dashboard_page.dart';
import 'package:heyfriend/features/insights/presentation/bloc/insights_bloc.dart';
import 'package:heyfriend/features/insights/presentation/pages/mood_check_in_page.dart';
import 'package:heyfriend/features/auth/presentation/pages/settings_subpage.dart';
import 'package:heyfriend/features/notifications/presentation/widgets/notification_settings_dialog.dart';
import '../../../../core/services/injection_container.dart' as di;


class HomePlaceholderPage extends StatefulWidget {
  final UserProfile user;

  const HomePlaceholderPage({super.key, required this.user});

  @override
  State<HomePlaceholderPage> createState() => _HomePlaceholderPageState();
}

class _HomePlaceholderPageState extends State<HomePlaceholderPage> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _micController;
  late Animation<double> _micScaleAnimation;
  late Animation<double> _micTranslateAnimation;

  String _currentMood = '☀️ Calm';
  String _preferredLanguage = 'English';

  // Alerts activity feed data
  final List<Map<String, String>> _alerts = [
    {
      'id': '1',
      'title': 'Daily Spirit Check-in',
      'message': 'Take 30 seconds to log your daily mood, sleep quality, and water intake goals.',
      'type': 'checkin',
      'time': 'Just now',
    },
    {
      'id': '2',
      'title': 'Hydration Check',
      'message': 'Keep your energy high! Have you had a glass of water recently?',
      'type': 'water',
      'time': '1 hour ago',
    },
    {
      'id': '3',
      'title': 'AI Reflection Summary',
      'message': 'Your weekly growth patterns and emotional balances have been updated.',
      'type': 'summary',
      'time': 'Yesterday',
    },
    {
      'id': '4',
      'title': 'Wind Down Alert',
      'message': 'Preparing for sleep before 11 PM is associated with better emotional regulation.',
      'type': 'sleep',
      'time': '2 days ago',
    },
  ];

  @override
  void initState() {
    super.initState();
    _micController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _micScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _micController, curve: Curves.easeInOut),
    );

    _micTranslateAnimation = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _micController, curve: Curves.easeInOut),
    );

    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentMood = prefs.getString('last_mood') ?? '☀️ Calm';
      _preferredLanguage = prefs.getString('preferred_language') ?? 'English';
    });
  }

  @override
  void dispose() {
    _micController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openMoodCheckIn() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const MoodCheckInPage(),
      ),
    );
    if (updated == true) {
      _loadPreferences();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F1),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HeyFriendLogo(
              size: 26,
              color: Color(0xFFA7BC73),
              heartColor: Color(0xFFFCFBF8),
            ),
            const SizedBox(width: 8),
            Text(
              'HeyFriend',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2F3437),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Color(0xFF6F746B)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const NotificationSettingsDialog(),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _changeTab,
        selectedItemColor: const Color(0xFFA7BC73),
        unselectedItemColor: const Color(0xFF6F746B).withValues(alpha: 0.6),
        backgroundColor: const Color(0xFFFCFBF8),
        elevation: 16,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.normal, fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_stories_rounded),
            label: 'Journal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_rounded),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active_rounded),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return BlocProvider(
          create: (_) => di.sl<ReverseTalkBloc>(),
          child: ReflectionHistoryPage(userId: widget.user.id),
        );
      case 2:
        return BlocProvider(
          create: (_) => di.sl<InsightsBloc>(),
          child: InsightsDashboardPage(userId: widget.user.id),
        );
      case 3:
        return _buildNotificationsTab();
      case 4:
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Greeting & Profile Quick Access Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2F3437),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Let's reflect on your day together.",
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: const Color(0xFF6F746B),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _changeTab(4), // Go to Profile
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFCFBF8),
                  ),
                  child: const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFFA7BC73),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Mood Check-in Component
          GestureDetector(
            onTap: _openMoodCheckIn,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFCFBF8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFEAE4D8)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2F3437).withValues(alpha: 0.02),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How is your spirit today?',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2F3437),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Current Mood: $_currentMood',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: const Color(0xFF6F746B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFA7BC73).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Log Check-in',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFA7BC73),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios, size: 10, color: Color(0xFFA7BC73)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 36),

          // Breathing Centerpiece Microphone Hero
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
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
                  child: AnimatedBuilder(
                    animation: _micController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _micTranslateAnimation.value),
                        child: Transform.scale(
                          scale: _micScaleAnimation.value,
                          child: Container(
                            height: 150,
                            width: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFCFBF8),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFA7BC73).withValues(alpha: 0.2),
                                  blurRadius: 40,
                                  spreadRadius: 8,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Container(
                                height: 110,
                                width: 110,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFA7BC73),
                                ),
                                child: const Icon(
                                  Icons.mic,
                                  size: 48,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Tap to Talk',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2F3437),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Start an emotional reflection session',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: const Color(0xFF6F746B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),

          // Quick Actions Row
          Text(
            'QUICK ACTIONS',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: const Color(0xFF6F746B),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.track_changes_rounded,
                  label: 'Goals',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider(
                          create: (_) => di.sl<GoalsBloc>(),
                          child: GoalsDashboardPage(userId: widget.user.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.auto_stories_rounded,
                  label: 'Journal',
                  onTap: () => _changeTab(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.analytics_outlined,
                  label: 'Insights',
                  onTap: () => _changeTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFCFBF8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEAE4D8)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2F3437).withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFA7BC73), size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2F3437),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Activity Alerts',
                      style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFF2F3437)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your quiet reflections and companion log.',
                      style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF6F746B)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Color(0xFF6F746B)),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const NotificationSettingsDialog(),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (_alerts.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48.0),
                child: Column(
                  children: [
                    HeyFriendLogo(
                      size: 64,
                      color: const Color(0xFFA7BC73).withValues(alpha: 0.3),
                      heartColor: const Color(0xFFF8F6F1),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'All quiet here.',
                      style: GoogleFonts.outfit(fontSize: 16, color: const Color(0xFF6F746B), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._alerts.map((alert) {
              IconData icon;
              Color iconColor;
              VoidCallback? onTapAction;

              switch (alert['type']) {
                case 'checkin':
                  icon = Icons.spa_rounded;
                  iconColor = const Color(0xFFA7BC73);
                  onTapAction = _openMoodCheckIn;
                  break;
                case 'water':
                  icon = Icons.local_drink_rounded;
                  iconColor = const Color(0xFF8BA6C1);
                  onTapAction = () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider(
                          create: (_) => di.sl<GoalsBloc>(),
                          child: GoalsDashboardPage(userId: widget.user.id),
                        ),
                      ),
                    );
                  };
                  break;
                case 'summary':
                  icon = Icons.insights_rounded;
                  iconColor = const Color(0xFFB4A6C5);
                  onTapAction = () => _changeTab(2); // Insights tab
                  break;
                case 'sleep':
                default:
                  icon = Icons.bedtime_rounded;
                  iconColor = const Color(0xFFDCAE76);
                  break;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCFBF8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEAE4D8)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2F3437).withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: icon == Icons.spa_rounded
                          ? HeyFriendLogo(
                              size: 20,
                              color: iconColor,
                              heartColor: const Color(0xFFFCFBF8),
                            )
                          : Icon(icon, color: iconColor, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  alert['title']!,
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2F3437),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                alert['time']!,
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  color: const Color(0xFF6F746B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            alert['message']!,
                            style: GoogleFonts.outfit(
                              fontSize: 12.5,
                              color: const Color(0xFF2F3437).withValues(alpha: 0.85),
                            ),
                          ),
                          if (onTapAction != null) ...[
                            const SizedBox(height: 10),
                            InkWell(
                              onTap: onTapAction,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Action',
                                    style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFA7BC73),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.arrow_forward_rounded, size: 12, color: Color(0xFFA7BC73)),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF6F746B)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        setState(() {
                          _alerts.removeWhere((item) => item['id'] == alert['id']);
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Profile',
                style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold, color: const Color(0xFF2F3437)),
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Color(0xFF6F746B)),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsSubpage(),
                    ),
                  );
                  _loadPreferences();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // User Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFCFBF8),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFEAE4D8)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2F3437).withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFA7BC73),
                  child: Icon(Icons.person, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.fullName,
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2F3437)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.user.email,
                        style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF6F746B)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text(
            'WELLNESS SUMMARY',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: const Color(0xFF6F746B),
            ),
          ),
          const SizedBox(height: 12),

          // Detail list
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFCFBF8),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFEAE4D8)),
            ),
            child: Column(
              children: [
                _buildProfileItem('Aspirations', widget.user.careerAspirations ?? 'Not specified'),
                const Divider(height: 28, color: Color(0xFFEAE4D8)),
                _buildProfileItem('Occupation', widget.user.occupation ?? 'Not specified'),
                const Divider(height: 28, color: Color(0xFFEAE4D8)),
                _buildProfileItem('Preferred Language', _preferredLanguage),
                const Divider(height: 28, color: Color(0xFFEAE4D8)),
                _buildTagsSection('Interests', widget.user.interests),
              ],
            ),
          ),
          const SizedBox(height: 36),

          ElevatedButton.icon(
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(
              'Log Out',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC97B7B),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection(String label, List<String>? tags) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: tags == null || tags.isEmpty
              ? Text('None listed', style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 13))
              : Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA7BC73).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFA7BC73).withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        tag,
                        style: GoogleFonts.outfit(color: const Color(0xFFA7BC73), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
