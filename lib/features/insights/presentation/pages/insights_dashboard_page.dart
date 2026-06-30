import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/insights_bloc.dart';
import '../bloc/insights_event.dart';
import '../bloc/insights_state.dart';

class InsightsDashboardPage extends StatefulWidget {
  final String userId;

  const InsightsDashboardPage({super.key, required this.userId});

  @override
  State<InsightsDashboardPage> createState() => _InsightsDashboardPageState();
}

class _InsightsDashboardPageState extends State<InsightsDashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<InsightsBloc>().add(LoadInsights(widget.userId));
  }

  Color _getEmotionColor(String emotion) {
    switch (emotion) {
      case 'Happy':
        return const Color(0xFF74A86A); // Sage Success Green
      case 'Sad':
        return const Color(0xFF8BA6C1); // Muted sky blue
      case 'Angry':
        return const Color(0xFFC97B7B); // Muted warm red
      case 'Stressed':
        return const Color(0xFFDCAE76); // Warm ochre
      case 'Anxious':
        return const Color(0xFFB4A6C5); // Cozy lavender
      case 'Neutral':
      default:
        return const Color(0xFFB9C98A); // Soft Olive
    }
  }

  IconData _getEmotionIcon(String emotion) {
    switch (emotion) {
      case 'Happy':
        return Icons.sentiment_very_satisfied_rounded;
      case 'Sad':
        return Icons.sentiment_very_dissatisfied_rounded;
      case 'Angry':
        return Icons.sentiment_dissatisfied_rounded;
      case 'Stressed':
        return Icons.blur_on_rounded;
      case 'Anxious':
        return Icons.psychology_rounded;
      case 'Neutral':
      default:
        return Icons.sentiment_neutral_rounded;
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
          'Insights & Analytics',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2F3437),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF6F746B)),
            onPressed: () {
              context.read<InsightsBloc>().add(LoadInsights(widget.userId));
            },
            tooltip: 'Refresh Insights',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<InsightsBloc, InsightsState>(
          builder: (context, state) {
            if (state is InsightsLoading || state is InsightsInitial) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFA7BC73)),
                ),
              );
            } else if (state is InsightsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Color(0xFFC97B7B), size: 48),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<InsightsBloc>().add(LoadInsights(widget.userId));
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA7BC73),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is InsightsLoaded) {
              final insights = state.insights;
              
              // Calculate completion rate
              final completionRate = insights.totalGoals > 0 
                  ? (insights.completedGoals / insights.totalGoals * 100).round()
                  : 0;

              // Total emotions recorded
              final totalEmotions = insights.emotionDistribution.values.fold(0, (sum, val) => sum + val);

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<InsightsBloc>().add(LoadInsights(widget.userId));
                },
                color: const Color(0xFFA7BC73),
                backgroundColor: const Color(0xFFFCFBF8),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Metrics grid Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Conversations',
                              value: '${insights.totalConversations}',
                              icon: Icons.chat_bubble_outline_rounded,
                              color: const Color(0xFFA7BC73),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Active Goals',
                              value: '${insights.totalGoals}',
                              icon: Icons.track_changes_rounded,
                              color: const Color(0xFFB9C98A),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Goal Success',
                              value: '$completionRate%',
                              icon: Icons.emoji_events_outlined,
                              color: const Color(0xFF74A86A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Emotion trends card
                      _buildEmotionTrendsCard(insights.emotionDistribution, totalEmotions),
                      const SizedBox(height: 24),

                      // Insights Title
                      Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: Text(
                          'MONTHLY INSIGHTS SUMMARY',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: const Color(0xFF6F746B),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Summary 1: Emotional Summary
                      _buildInsightSectionCard(
                        title: 'Monthly Emotional Summary',
                        content: insights.monthlyEmotionalSummary,
                        icon: Icons.favorite_border_rounded,
                        color: const Color(0xFFA7BC73),
                      ),
                      const SizedBox(height: 16),

                      // Summary 2: Goal Progress Summary
                      _buildInsightSectionCard(
                        title: 'Goal Achievement Summary',
                        content: insights.goalAchievementSummary,
                        icon: Icons.track_changes_outlined,
                        color: const Color(0xFFB9C98A),
                      ),
                      const SizedBox(height: 16),

                      // Summary 3: Stress Trigger Analysis
                      _buildInsightSectionCard(
                        title: 'Stress Trigger Analysis',
                        content: insights.stressTriggerAnalysis,
                        icon: Icons.psychology_outlined,
                        color: const Color(0xFFC97B7B),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.outfit(
              color: const Color(0xFF2F3437),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.outfit(
              color: const Color(0xFF6F746B),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionTrendsCard(Map<String, int> distribution, int totalEmotions) {
    final sortedEmotions = distribution.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Emotion Frequency Trends',
            style: GoogleFonts.outfit(
              color: const Color(0xFF2F3437),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Distribution of emotions detected across your conversations',
            style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 12),
          ),
          const SizedBox(height: 20),
          if (sortedEmotions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Text(
                  'Start chatting to view emotional breakdown trends.',
                  style: GoogleFonts.outfit(color: const Color(0xFF6F746B).withValues(alpha: 0.6), fontSize: 13),
                ),
              ),
            )
          else
            ...sortedEmotions.map((entry) {
              final emotion = entry.key;
              final count = entry.value;
              final percentage = totalEmotions > 0 ? (count / totalEmotions) : 0.0;
              final percentageString = (percentage * 100).round();
              final color = _getEmotionColor(emotion);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getEmotionIcon(emotion),
                          color: color,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          emotion,
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF2F3437),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$count ($percentageString%)',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF6F746B),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percentage,
                        backgroundColor: const Color(0xFFF8F6F1),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildInsightSectionCard({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF2F3437),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: GoogleFonts.outfit(
                color: const Color(0xFF2F3437),
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
