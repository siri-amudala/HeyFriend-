import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:google_fonts/google_fonts.dart';

import 'core/services/injection_container.dart' as di;
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/home_placeholder_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  String supabaseUrl = '';
  String supabaseAnonKey = '';
  bool isSupabaseInitialized = false;
  bool isGroqConfigured = false;
  bool isGeminiConfigured = false;
  bool isElevenLabsConfigured = false;
  bool isAppInitialized = false;
  String initErrorMessage = '';

  try {
    // Load .env file
    await dotenv.load(fileName: ".env");
    
    supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
    supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
    final groqApiKey = dotenv.env['GROQ_API_KEY'] ?? '';
    final geminiApiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    final elevenLabsApiKey = dotenv.env['ELEVEN_LABS_API_KEY'] ?? '';

    // Validate keys
    isGroqConfigured = groqApiKey.isNotEmpty && 
        !groqApiKey.toLowerCase().contains('your-') && 
        !groqApiKey.toLowerCase().contains('placeholder');
        
    isGeminiConfigured = geminiApiKey.isNotEmpty && 
        !geminiApiKey.toLowerCase().contains('your-') && 
        !geminiApiKey.toLowerCase().contains('placeholder');
        
    isElevenLabsConfigured = elevenLabsApiKey.isNotEmpty && 
        !elevenLabsApiKey.toLowerCase().contains('your-') && 
        !elevenLabsApiKey.toLowerCase().contains('placeholder');

    final List<String> missingItems = [];

    // Only initialize Supabase if keys are not the default placeholders
    if (supabaseUrl.isNotEmpty && 
        supabaseAnonKey.isNotEmpty && 
        !supabaseUrl.toLowerCase().contains('your-supabase') && 
        !supabaseUrl.toLowerCase().contains('placeholder') &&
        !supabaseAnonKey.toLowerCase().contains('your-supabase') &&
        !supabaseAnonKey.toLowerCase().contains('placeholder')) {
      
      await Supabase.initialize(
        url: supabaseUrl,
        // ignore: deprecated_member_use
        anonKey: supabaseAnonKey,
      );
      
      // Initialize dependency injection services
      await di.init();
      
      isSupabaseInitialized = true;
    } else {
      missingItems.add("Supabase (SUPABASE_URL and/or SUPABASE_ANON_KEY)");
    }

    if (!isGroqConfigured) {
      missingItems.add("Speech-to-Text (GROQ_API_KEY)");
    }
    if (!isGeminiConfigured) {
      missingItems.add("LLM Brain & Memory (GEMINI_API_KEY)");
    }
    if (!isElevenLabsConfigured) {
      missingItems.add("Text-to-Speech (ELEVEN_LABS_API_KEY)");
    }

    if (missingItems.isNotEmpty) {
      initErrorMessage = "Configuration issue. The following required settings are missing or contain placeholders in the .env file:\n${missingItems.map((item) => "• $item").join("\n")}";
      isAppInitialized = false;
    } else {
      isAppInitialized = true;
    }
  } catch (e) {
    initErrorMessage = e.toString();
    isAppInitialized = false;
  }

  runApp(
    isAppInitialized
        ? BlocProvider<AuthBloc>(
            create: (_) => di.sl<AuthBloc>()..add(AuthCheckRequested()),
            child: HeyFriendApp(
              isAppInitialized: isAppInitialized,
              isSupabaseInitialized: isSupabaseInitialized,
              isGroqConfigured: isGroqConfigured,
              isGeminiConfigured: isGeminiConfigured,
              isElevenLabsConfigured: isElevenLabsConfigured,
              initErrorMessage: initErrorMessage,
              supabaseUrl: supabaseUrl,
            ),
          )
        : HeyFriendApp(
            isAppInitialized: isAppInitialized,
            isSupabaseInitialized: isSupabaseInitialized,
            isGroqConfigured: isGroqConfigured,
            isGeminiConfigured: isGeminiConfigured,
            isElevenLabsConfigured: isElevenLabsConfigured,
            initErrorMessage: initErrorMessage,
            supabaseUrl: supabaseUrl,
          ),
  );
}

class HeyFriendApp extends StatelessWidget {
  final bool isAppInitialized;
  final bool isSupabaseInitialized;
  final bool isGroqConfigured;
  final bool isGeminiConfigured;
  final bool isElevenLabsConfigured;
  final String initErrorMessage;
  final String supabaseUrl;

  const HeyFriendApp({
    super.key,
    required this.isAppInitialized,
    required this.isSupabaseInitialized,
    required this.isGroqConfigured,
    required this.isGeminiConfigured,
    required this.isElevenLabsConfigured,
    required this.initErrorMessage,
    required this.supabaseUrl,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HeyFriend',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6C63FF),
          secondary: Color(0xFF00D2FF),
          surface: Color(0xFF1E1E2F),
          error: Color(0xFFFF4E64),
        ),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      home: !isAppInitialized
          ? SetupDashboardPage(
              isSupabaseInitialized: isSupabaseInitialized,
              isGroqConfigured: isGroqConfigured,
              isGeminiConfigured: isGeminiConfigured,
              isElevenLabsConfigured: isElevenLabsConfigured,
              initErrorMessage: initErrorMessage,
              supabaseUrl: supabaseUrl,
            )
          : BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is Authenticated) {
                  return HomePlaceholderPage(user: state.user);
                } else if (state is AuthLoading || state is AuthInitial) {
                  return const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6C63FF),
                      ),
                    ),
                  );
                } else {
                  return const LoginPage();
                }
              },
            ),
    );
  }
}

class SetupDashboardPage extends StatefulWidget {
  final bool isSupabaseInitialized;
  final bool isGroqConfigured;
  final bool isGeminiConfigured;
  final bool isElevenLabsConfigured;
  final String initErrorMessage;
  final String supabaseUrl;

  const SetupDashboardPage({
    super.key,
    required this.isSupabaseInitialized,
    required this.isGroqConfigured,
    required this.isGeminiConfigured,
    required this.isElevenLabsConfigured,
    required this.initErrorMessage,
    required this.supabaseUrl,
  });

  @override
  State<SetupDashboardPage> createState() => _SetupDashboardPageState();
}

class _SetupDashboardPageState extends State<SetupDashboardPage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0F1A), Color(0xFF1A1535)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                // Premium Header / Branding
                Center(
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6C63FF).withValues(alpha: 0.2 + (_pulseController.value * 0.15)),
                                  blurRadius: 15 + (_pulseController.value * 10),
                                  spreadRadius: 2 + (_pulseController.value * 4),
                                )
                              ],
                            ),
                            child: const CircleAvatar(
                              radius: 40,
                              backgroundColor: Color(0xFF6C63FF),
                              child: Icon(
                                Icons.sentiment_satisfied_alt,
                                size: 45,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'HeyFriend',
                        style: GoogleFonts.outfit(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          foreground: Paint()
                            ..shader = const LinearGradient(
                              colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                            ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your Multilingual AI Voice Companion',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                
                // Status Dashboard
                Text(
                  'PHASE 1: SYSTEM SETUP STATUS',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: const Color(0xFF00D2FF),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Project Setup Status Card
                Card(
                  elevation: 8,
                  shadowColor: Colors.black38,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: const Color(0xFF1E1E2F),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              widget.isSupabaseInitialized ? Icons.check_circle : Icons.warning_rounded,
                              color: widget.isSupabaseInitialized ? const Color(0xFF00FF87) : const Color(0xFFFF4E64),
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              widget.isSupabaseInitialized ? 'Supabase Connected' : 'Supabase Not Configured',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (widget.isSupabaseInitialized) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Endpoint: ${widget.supabaseUrl}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white54,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Status: Active & ready for authentication integration.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white54,
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Please verify your SUPABASE_URL and SUPABASE_ANON_KEY in the .env file.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFFF8B99),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Configuration Error Card (if any required keys are missing)
                if (widget.initErrorMessage.isNotEmpty) ...[
                  Card(
                    elevation: 8,
                    shadowColor: Colors.black38,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFFF4E64), width: 1.5),
                    ),
                    color: const Color(0xFF2D1E24),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Color(0xFFFF4E64),
                                size: 24,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Configuration Error',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF4E64),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.initErrorMessage,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFFFF8B99),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                
                // Core Targets & Language Card
                Text(
                  'TARGET LANGUAGES & CONFIG',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: const Color(0xFF00D2FF),
                  ),
                ),
                const SizedBox(height: 12),
                
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildConfigItem(
                        icon: Icons.language,
                        title: 'Supported Languages',
                        subtitle: 'English, Telugu, Hindi (Multilingual Support)',
                        isActive: true,
                      ),
                      _buildConfigItem(
                        icon: Icons.mic,
                        title: 'Speech To Text (STT)',
                        subtitle: 'Whisper Large V3 API integration ready',
                        isActive: widget.isGroqConfigured,
                      ),
                      _buildConfigItem(
                        icon: Icons.psychology,
                        title: 'LLM Brain',
                        subtitle: 'Gemini 2.5 Flash API connector configured',
                        isActive: widget.isGeminiConfigured,
                      ),
                      _buildConfigItem(
                        icon: Icons.volume_up,
                        title: 'Text To Speech (TTS)',
                        subtitle: 'ElevenLabs Voice generator configured',
                        isActive: widget.isElevenLabsConfigured,
                      ),
                      _buildConfigItem(
                        icon: Icons.memory,
                        title: 'Cognitive Memory Strategy',
                        subtitle: 'Context, goals, relationships, and events logs',
                        isActive: widget.isGeminiConfigured,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Footer
                const Center(
                  child: Text(
                    'HeyFriend v1.0.0 • Clean Architecture MVP',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConfigItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isActive,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2F).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF6C63FF).withValues(alpha: 0.3) : Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isActive ? const Color(0xFF6C63FF) : Colors.white38,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : Colors.white60,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            const Icon(
              Icons.check_circle_outline,
              color: Color(0xFF00FF87),
              size: 18,
            ),
        ],
      ),
    );
  }
}
