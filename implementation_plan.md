# Implementation Plan - Redesign AI Conversation Engine

## Goals
Make HeyFriend feel like a real human companion, not an AI chatbot, by redesigning conversation behavior, introducing structured analysis before responding, avoiding fixed question patterns, and ensuring natural emotional intelligence.

## Proposed Changes

### 1. Conversation Engine & Prompting System

#### [MODIFY] [prompt_manager.dart](file:///c:/projects/HeyFriend/lib/core/services/prompt_manager.dart)
- Completely rewrite the system prompt to guide the AI to first analyze the conversation flow and user state before writing the response.
- Require output in `<analysis>` and `<reply>` XML tags to facilitate multi-step thinking.
- Introduce personality constraints: calm, warm, emotionally intelligent, slightly playful when appropriate, respectful, supportive, and genuine.
- Emphasize matching the user's energy and avoiding repetitive canned phrases (e.g., "I'm here for you," "How does that make you feel?").
- Establish rules for natural questioning: questions should only be asked when they genuinely help flow the conversation, not forced at the end of every reply. Some responses can end naturally with statement wraps.
- Keep reply lengths varied rather than forcing a rigid 1-2 sentence structure.
- Add rules to support users in emotional distress empathetically without diagnosing or pretending to be a therapist, suggesting personal or professional support resources when necessary.
- Retain name usage constraints, multilingual support (English, Hindi, Telugu), and the strict emoji ban (for TTS voice systems).

---

### 2. Conversation Execution & Response Parsing

#### [MODIFY] [chat_service.dart](file:///c:/projects/HeyFriend/lib/core/services/chat_service.dart)
- Implement a robust XML parser helper `_parseReply` to extract the content of the `<reply>` (or `<response>`) tags, removing `<analysis>` and `<thought>` metadata blocks.
- Wrap the return values of `generateReply` and its Groq fallback with `_parseReply` to ensure the rest of the application (TTS playback, UI, memory extractor, database logs) receives clean, conversational text.

#### [MODIFY] [chat_bloc.dart](file:///c:/projects/HeyFriend/lib/features/chat/presentation/bloc/chat_bloc.dart)
- Update the appended language requirements and Reverse Talk Mode rules to:
  - Reinforce the XML `<analysis>` and `<reply>` structure.
  - Direct the language constraints to the contents inside the `<reply>` tag.
  - Loosen the rigid "exactly 1 to 2 sentences" length constraint in normal mode to support natural conversation length variation (e.g., 1-4 sentences).

---

## Verification Plan

### Automated Verification
We will run existing tests and verify compilation:
- Run `flutter test test/voice_system_test.dart` to ensure language detection logic remains intact.

### Manual / Integration Verification
- We will construct and execute a verification script in the workspace (as a scratch script) simulating the prompt and parsing pipeline to verify:
  1. The Gemini API receives the structured prompt.
  2. The generated XML response parses cleanly, isolating the `<reply>` tag.
  3. No analysis thinking leaks into the final output.
  4. Response variation and emotional intelligence constraints are respected.
