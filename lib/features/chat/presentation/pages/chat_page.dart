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
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 15.0, end: 35.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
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

  Widget _buildPulsingDot() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Color(0xFFD97A7A),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        bool isReverseTalkMode = false;
        if (state is ChatLoaded) {
          isReverseTalkMode = state.isReverseTalkMode;
        } else if (state is ChatRecording) {
          isReverseTalkMode = state.isReverseTalkMode;
        } else if (state is ChatTranscribing) {
          isReverseTalkMode = state.isReverseTalkMode;
        } else if (state is ChatSending) {
          isReverseTalkMode = state.isReverseTalkMode;
        } else if (state is ChatGenerating) {
          isReverseTalkMode = state.isReverseTalkMode;
        } else if (state is ChatError) {
          isReverseTalkMode = state.isReverseTalkMode;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8F6F1),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2F3437), size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Voice Lounge',
                  style: GoogleFonts.outfit(
                    color: const Color(0xFF2F3437),
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                if (isReverseTalkMode)
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildPulsingDot(),
                        const SizedBox(width: 6),
                        Text(
                          'Socratic Guide Active',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFFD97A7A),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            centerTitle: true,
            actions: [
              Row(
                children: [
                  Tooltip(
                    message: 'Reverse Talk Mode (Socratic Guide)',
                    child: Switch(
                      value: isReverseTalkMode,
                      onChanged: (value) {
                        context.read<ChatBloc>().add(ToggleReverseTalkMode());
                      },
                      activeThumbColor: const Color(0xFFA7BC73),
                      activeTrackColor: const Color(0xFFA7BC73).withOpacity(0.3),
                      inactiveThumbColor: const Color(0xFF6F746B).withOpacity(0.5),
                      inactiveTrackColor: const Color(0xFFEAE4D8),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              )
            ],
          ),
          body: BlocConsumer<ChatBloc, ChatState>(
            listener: (context, state) {
              if (state is ChatError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message, style: GoogleFonts.outfit(color: Colors.white)),
                    backgroundColor: const Color(0xFFD97A7A),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is ChatLoading || state is ChatInitial) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFFA7BC73)));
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
                  // Transcript Conversation Area
                  Expanded(
                    child: ListView.builder(
                      reverse: true, // Show newest at bottom
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
      },
    );
  }

  Widget _buildMessageItem(Message message) {
    final isUser = message.sender == SenderType.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFFA7BC73) : const Color(0xFFFCFBF8),
          borderRadius: BorderRadius.circular(20).copyWith(
            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(20),
            bottomLeft: !isUser ? const Radius.circular(0) : const Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2F3437).withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isUser && message.audioUrl != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                        onPressed: () {
                          context.read<ChatBloc>().add(PlayAudio(audioUrl: message.audioUrl!));
                        },
                      ),
                      const SizedBox(width: 4),
                      Text('Voice Message', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  if (message.text != null && message.text!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0, right: 8.0),
                      child: Text(
                        message.text!,
                        style: GoogleFonts.outfit(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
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
                      style: GoogleFonts.outfit(color: const Color(0xFF2F3437)),
                    ),
                  ),
                  if (message.audioUrl != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: IconButton(
                        icon: const Icon(Icons.play_circle_fill, color: Color(0xFFA7BC73), size: 24),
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
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Color(0xFFD97A7A),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Listening...',
              style: GoogleFonts.outfit(color: const Color(0xFFD97A7A), fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    } else if (state is ChatTranscribing) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(color: Color(0xFFA7BC73), strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(
              'Processing voice...',
              style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 15),
            ),
          ],
        ),
      );
    } else if (state is ChatSending) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SpinKitThreeBounce(color: Color(0xFFA7BC73), size: 16.0),
            const SizedBox(width: 8),
            Text(
              'Sending message...',
              style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 15),
            ),
          ],
        ),
      );
    } else if (state is ChatGenerating) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SpinKitThreeBounce(color: Color(0xFFA7BC73), size: 16.0),
            const SizedBox(width: 8),
            Text(
              'Thinking...',
              style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 15),
            ),
          ],
        ),
      );
    } else if (state is ChatError) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              state.message,
              style: GoogleFonts.outfit(color: const Color(0xFFD97A7A), fontSize: 14),
              textAlign: TextAlign.center,
            ),
            if (state.retryEvent != null)
              TextButton.icon(
                onPressed: () {
                  context.read<ChatBloc>().add(state.retryEvent!);
                },
                icon: const Icon(Icons.refresh, color: Color(0xFFA7BC73)),
                label: Text('Retry', style: GoogleFonts.outfit(color: const Color(0xFFA7BC73))),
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
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SpinKitWave(color: Color(0xFFA7BC73), size: 16.0, itemCount: 5),
                const SizedBox(width: 12),
                Text(
                  'Speaking...',
                  style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.stop_circle, color: Color(0xFFD97A7A), size: 24),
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
      padding: const EdgeInsets.only(bottom: 40.0, top: 20.0),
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
            return Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFCFBF8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFA7BC73).withOpacity(isRecording ? 0.35 : 0.15),
                    blurRadius: isRecording ? _glowAnimation.value : 20.0,
                    spreadRadius: isRecording ? 6.0 : 2.0,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFA7BC73),
                  ),
                  child: Icon(
                    isRecording ? Icons.stop_rounded : Icons.mic,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
