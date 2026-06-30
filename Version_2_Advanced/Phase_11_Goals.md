# Phase 11: Goal Tracking Module

This document records the design and execution steps for the **Goal Tracking Module** (Phase 11) of the **HeyFriend** AI Voice Mental Health Companion application.

---

## 1. Domain Layer Setup
We defined the goals models and business rules independent of database technology:
- **Created** [goal.dart](file:///c:/projects/HeyFriend/lib/features/goals/domain/entities/goal.dart): Domain entity wrapping goal titles, descriptions, categories (`Academic`, `Career`, `Health`, `Personal Development`, `Other`), types (`Short-Term`, `Long-Term`), target completion dates, priorities (`Low`, `Medium`, `High`), and progress tracking states.
- **Created** [goals_repository.dart](file:///c:/projects/HeyFriend/lib/features/goals/domain/repositories/goals_repository.dart): Interface defining contract methods for goal fetching, insertion, updating, and removal.
- **Created** Use Cases:
  - `GetGoalsUseCase` ([get_goals_usecase.dart](file:///c:/projects/HeyFriend/lib/features/goals/domain/usecases/get_goals_usecase.dart))
  - `CreateGoalUseCase` ([create_goal_usecase.dart](file:///c:/projects/HeyFriend/lib/features/goals/domain/usecases/create_goal_usecase.dart))
  - `UpdateGoalUseCase` ([update_goal_usecase.dart](file:///c:/projects/HeyFriend/lib/features/goals/domain/usecases/update_goal_usecase.dart))
  - `DeleteGoalUseCase` ([delete_goal_usecase.dart](file:///c:/projects/HeyFriend/lib/features/goals/domain/usecases/delete_goal_usecase.dart))

---

## 2. Data Layer Setup
We mapped entities to database schemas and network providers:
- **Created** [goal_model.dart](file:///c:/projects/HeyFriend/lib/features/goals/data/models/goal_model.dart): JSON serialization and entity-model mappings.
- **Created** [goals_remote_data_source.dart](file:///c:/projects/HeyFriend/lib/features/goals/data/datasources/goals_remote_data_source.dart): Direct Supabase client interactions for query operations on the `goals` table.
- **Created** [goals_repository_impl.dart](file:///c:/projects/HeyFriend/lib/features/goals/data/repositories/goals_repository_impl.dart): Implemented repository contract methods with network exception handling.

---

## 3. Dependency injection & BLoC
We wired resources into the dependency graph:
- **Modified** [injection_container.dart](file:///c:/projects/HeyFriend/lib/core/services/injection_container.dart): Registered lazy singletons for data sources, repositories, use cases, and factories for `GoalsBloc`.
- **Created** `GoalsBloc` ([goals_bloc.dart](file:///c:/projects/HeyFriend/lib/features/goals/presentation/bloc/goals_bloc.dart)), events, and states to handle reactive listing and updates.

---

## 4. AI Prompt Context Integration
- **Modified** [prompt_manager.dart](file:///c:/projects/HeyFriend/lib/core/services/prompt_manager.dart): Updated `getSystemPrompt` to accept a list of active user goals. Injects user goals into the companion prompt with clear instructions to provide progress tracking check-ins and encouragement.
- **Modified** [chat_bloc.dart](file:///c:/projects/HeyFriend/lib/features/chat/presentation/bloc/chat_bloc.dart): Fetches goals context using `GetGoalsUseCase` inside the message reply pipeline and injects it when calling `promptManager.getSystemPrompt`.

---

## 5. Visual Dashboard and Premium UI
We created beautiful glassmorphic views matching the application styling guidelines:
- **Created** [goals_dashboard_page.dart](file:///c:/projects/HeyFriend/lib/features/goals/presentation/pages/goals_dashboard_page.dart): Goal dashboard listing cards with progress sliders, remaining days countdown, category chips, status tags, and priority labels. Supports filtering and quick deletion of goals.
- **Created** [create_edit_goal_dialog.dart](file:///c:/projects/HeyFriend/lib/features/goals/presentation/widgets/create_edit_goal_dialog.dart): Premium form dialogues supporting custom priority flags, target dates, progress percentage sliders, and notes remarks.
- **Modified** [home_placeholder_page.dart](file:///c:/projects/HeyFriend/lib/features/auth/presentation/pages/home_placeholder_page.dart): Placed a visual "Goals & Growth Tracker" navigation card inside the safe area dashboard layout.

---

## 6. Verification Results
- **Analysis**: Running `flutter analyze` completes with no errors or warnings.
- **Packaging**: Android apk compiled successfully.
