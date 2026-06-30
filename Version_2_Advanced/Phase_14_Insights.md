# Phase 14: Growth & Insights Module

This document records the design and execution steps for the **Growth & Insights Module** (Phase 14) of the **HeyFriend** AI Voice Mental Health Companion application.

---

## 1. Domain Layer Setup
We defined the insights entities and repository contracts:
- **Created** [growth_insights.dart](file:///c:/projects/HeyFriend/lib/features/insights/domain/entities/growth_insights.dart): Domain entity containing aggregates for total conversations, goals logged, completed goals, emotion trends distribution, monthly emotional summary text, goal achievements tips, and stress trigger analysis.
- **Created** [insights_repository.dart](file:///c:/projects/HeyFriend/lib/features/insights/domain/repositories/insights_repository.dart): Interface defining contract for fetching user insights statistics.
- **Created** Use Case:
  - `GetGrowthInsightsUseCase` ([get_growth_insights_usecase.dart](file:///c:/projects/HeyFriend/lib/features/insights/domain/usecases/get_growth_insights_usecase.dart))

---

## 2. Data Layer Setup
We mapped data collection from local databases and built the AI summaries generator:
- **Created** [insights_generator.dart](file:///c:/projects/HeyFriend/lib/core/services/insights_generator.dart): Core service constructing prompt metrics and calling Gemini 2.5 Flash (with Groq fallback and retry policy) to return structured emotional, goals, and stress triggers insights in JSON format.
- **Created** [insights_repository_impl.dart](file:///c:/projects/HeyFriend/lib/features/insights/data/repositories/insights_repository_impl.dart): Implementation querying remote datasources for conversation history count, goal success aggregates, and emotion frequency records.

---

## 3. Dependency Injection & BLoC
We wired resources into the dependency graph:
- **Modified** [injection_container.dart](file:///c:/projects/HeyFriend/lib/core/services/injection_container.dart): Registered lazy singletons for repository implementations, use cases, and generators, along with `InsightsBloc` factory.
- **Created** `InsightsBloc` (`insights_event.dart`, `insights_state.dart`, `insights_bloc.dart`) managing loading and reload states.

---

## 4. Visual Dashboard and Premium UI
We created beautiful glassmorphic views matching application styling rules:
- **Created** [insights_dashboard_page.dart](file:///c:/projects/HeyFriend/lib/features/insights/presentation/pages/insights_dashboard_page.dart): Dashboard presenting conversation metrics, goal progress counts, emotion distribution bars (with dedicated category colors), and expansion detail boxes for emotional, goal, and stress insights.
- **Modified** [home_placeholder_page.dart](file:///c:/projects/HeyFriend/lib/features/auth/presentation/pages/home_placeholder_page.dart): Integrated a premium "Growth & Insights" card with an indigo/cyan gradient linking to the dashboard page.

---

## 5. Verification Results
- **Analysis**: Running `flutter analyze` completes with no errors or warnings.
- **Packaging**: Android debug APK compiled successfully.
