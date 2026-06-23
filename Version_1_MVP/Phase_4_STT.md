# Phase 4: Speech-to-Text (STT)

## Overview
This phase integrates the **Whisper Large V3** model to transcribe the recorded audio into text. We implemented this via a standard REST API service pointing to Groq's fast Whisper endpoints, providing seamless multi-language support (English, Telugu, Hindi).

## Components Implemented
- `SpeechService`: Handles taking the local `.m4a` audio file, formulating a `MultipartRequest`, and sending it to the Whisper Large V3 endpoint.
- **Chat BLoC Updates**: Added a multi-step message sending flow. When a user sends a voice note, the app will:
  1. Emit `ChatTranscribing` to show a loading state.
  2. Transcribe the audio via `SpeechService`.
  3. Upload the audio file to Supabase via `AudioStorageService`.
  4. Save the final `Message` to the database containing both the transcribed text and the audio playback URL.
- **UI Enhancements**: 
  - Displays a "Transcribing..." loading indicator when audio is being processed.
  - Displays the final transcribed text beneath the interactive Voice Message player bubble.

## Dependencies Added
- `http`

## Important Configuration
- Add `GROQ_API_KEY=your_key_here` to the `.env` file at the root of the project to authenticate the Whisper transcription service.

## Next Steps
In Phase 5, we will take the transcribed user messages and pass them through our **Gemini (LLM)** engine to generate AI responses, applying our persona prompts and emotional context!