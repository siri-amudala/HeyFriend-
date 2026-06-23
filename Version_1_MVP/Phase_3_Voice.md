# Phase 3: Voice Recording

## Overview
This phase adds the foundational voice interaction layer for **HeyFriend**. It implements a press-and-hold voice recording interface that captures user audio and saves it for Speech-to-Text processing.

## Components Implemented
- `AudioRecordingService`: Uses the `record` package to record `.m4a` audio and request permissions via `permission_handler`.
- `AudioPlaybackService`: Uses `audioplayers` to let users listen to past recordings.
- `AudioStorageService`: Saves recorded audio files locally, then uploads them to Supabase Storage (the `audio_messages` bucket).
- `ChatBloc`: Manages the state of recording, sending, playing back, and tracking conversation threads.
- `ChatPage`: A dedicated screen featuring an animated press-and-hold mic button.

## Dependencies Added
- `record`
- `audioplayers`
- `permission_handler`
- `path_provider`
- `uuid` (for message IDs)

## Next Steps
In Phase 4, we will hook into the recorded audio and send it to **Whisper Large V3** for Speech-to-Text transcription.
