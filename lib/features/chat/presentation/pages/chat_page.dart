import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../domain/entities/message.dart';
import '../../../../core/services/injection_container.dart';
import '../../../../core/services/audio_player_manager.dart';
import 'package:audioplayers/audioplayers.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    // Start conversation based on logged in user
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId != null) {
      context.read<ChatBloc>().add(StartConversation(userId: userId));
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'HeyFriend',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<ChatBloc, ChatState>(
        listener: (context, state) {
          if (state is ChatError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ChatLoading || state is ChatInitial) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
          }

          List<Message> messages = [];
          if (state is ChatLoaded) {
            messages = state.messages;
          } else if (state is ChatRecording) {
            messages = state.messages;
          } else if (state is ChatSending) {
            messages = state.messages;
          } else if (state is ChatTranscribing) {
            messages = state.messages;
          } else if (state is ChatGenerating) {
            messages = state.messages;
          } else if (state is ChatError && state.messages != null) {
            messages = state.messages!;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  reverse: true, // Show newest at bottom
                  padding: const EdgeInsets.all(16.0),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index]; // reversed index
                    return _buildMessageItem(message);
                  },
                ),
              ),
              _buildRecordingIndicator(state),
              _buildMicrophoneArea(state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageItem(Message message) {
    final isUser = message.sender == SenderType.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF6C63FF) : const Color(0xFF2A2A3C),
          borderRadius: BorderRadius.circular(20).copyWith(
            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(20),
            bottomLeft: !isUser ? const Radius.circular(0) : const Radius.circular(20),
          ),
        ),
        child: isUser && message.audioUrl != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.play_arrow, color: Colors.white),
                        onPressed: () {
                          context.read<ChatBloc>().add(PlayAudio(audioUrl: message.audioUrl!));
                        },
                      ),
                      const SizedBox(width: 8),
                      Text('Voice Message', style: GoogleFonts.inter(color: Colors.white)),
                    ],
                  ),
                  if (message.text != null && message.text!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, right: 8.0),
                      child: Text(
                        message.text!,
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      message.text ?? '',
                      style: GoogleFonts.inter(color: Colors.white),
                    ),
                  ),
                  if (message.audioUrl != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: IconButton(
                        icon: const Icon(Icons.play_circle_fill, color: Colors.white70, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          context.read<ChatBloc>().add(PlayAudio(audioUrl: message.audioUrl!));
                        },
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildRecordingIndicator(ChatState state) {
    if (state is ChatRecording) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Recording...',
              style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    } else if (state is ChatTranscribing) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(color: Colors.white70, strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(
              'Transcribing...',
              style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    } else if (state is ChatSending) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SpinKitThreeBounce(color: Colors.white70, size: 20.0),
            const SizedBox(width: 8),
            Text(
              'Uploading...',
              style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    } else if (state is ChatGenerating) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SpinKitThreeBounce(color: Color(0xFF6C63FF), size: 20.0),
            const SizedBox(width: 8),
            Text(
              'Thinking...',
              style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    } else if (state is ChatError) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              state.message,
              style: GoogleFonts.inter(color: Colors.redAccent, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            if (state.retryEvent != null)
              TextButton.icon(
                onPressed: () {
                  context.read<ChatBloc>().add(state.retryEvent!);
                },
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: Text('Retry', style: GoogleFonts.inter(color: Colors.white)),
              ),
          ],
        ),
      );
    }
    return StreamBuilder<PlayerState>(
      stream: sl<AudioPlayerManager>().onPlayerStateChanged,
      builder: (context, snapshot) {
        final playerState = snapshot.data ?? PlayerState.stopped;
        if (playerState == PlayerState.playing) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SpinKitWave(color: Color(0xFF6C63FF), size: 20.0, itemCount: 5),
                const SizedBox(width: 12),
                Text(
                  'Speaking...',
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.stop_circle, color: Colors.redAccent, size: 24),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    context.read<ChatBloc>().add(StopAudio());
                  },
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildMicrophoneArea(ChatState state) {
    final isRecording = state is ChatRecording;
    
    return Container(
      padding: const EdgeInsets.all(32.0),
      child: GestureDetector(
        onTap: () {
          debugPrint('Mic button pressed');
          if (isRecording) {
            debugPrint('Recording stopped');
            context.read<ChatBloc>().add(StopRecording());
          } else {
            debugPrint('Recording started');
            context.read<ChatBloc>().add(StartRecording());
          }
        },
        onLongPressStart: (_) {
          debugPrint('Mic button pressed');
          debugPrint('Recording started');
          context.read<ChatBloc>().add(StartRecording());
        },
        onLongPressEnd: (_) {
          debugPrint('Recording stopped');
          context.read<ChatBloc>().add(StopRecording());
        },
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: isRecording ? _scaleAnimation.value : 1.0,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9D95FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withValues(alpha: isRecording ? 0.6 : 0.3),
                      blurRadius: isRecording ? 30 : 15,
                      spreadRadius: isRecording ? 10 : 2,
                    ),
                  ],
                ),
                child: Icon(
                  isRecording ? Icons.mic : Icons.mic_none,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
