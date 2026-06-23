# Phase 2: Authentication & Profile Management

This phase implements user onboarding, authentication, session persistence, and profile registration for **HeyFriend**. It coordinates Supabase Auth with the database `profiles` table and builds a premium UI experience.

---

## 1. Features Implemented
* **Login Screen**: Secure user login with email validation, loading states, and error handling.
* **Multi-Step Signup Wizard**: A 3-step form to collect account credentials, demographic details, and user interests.
* **Forgot Password Screen**: Form to request password recovery email links.
* **Session Persistence**: Automated startup session recovery via Supabase Auth and GetIt service containers.
* **Logout Functionality**: Action to log the user out and clean the navigation stack.

---

## 2. Directory & Files Created
Inside [lib/features/auth/](file:///c:/Users/amuda/OneDrive/Desktop/HeyFriend/lib/features/auth/):
```text
auth/
├── domain/
│   ├── entities/user_profile.dart      # Domain model definitions
│   ├── repositories/auth_repository.dart# Auth actions interfaces
│   └── usecases/                       # Single responsibility use cases
│       ├── login_usecase.dart
│       ├── signup_usecase.dart
│       ├── forgot_password_usecase.dart
│       ├── logout_usecase.dart
│       ├── get_profile_usecase.dart
│       └── update_profile_usecase.dart
├── data/
│   ├── models/user_profile_model.dart  # JSON mapper for database rows
│   ├── datasources/auth_remote_data_source.dart # Wraps Supabase Auth SDK & Client
│   └── repositories/auth_repository_impl.dart   # Maps database replies to domain
└── presentation/
    ├── bloc/
    │   ├── auth_bloc.dart              # Core state transition controller
    │   ├── auth_event.dart             # Declares user triggers (Login, Signup, etc.)
    │   └── auth_state.dart             # States representing Auth status
    └── pages/
        ├── login_page.dart             # Glassmorphic Login interface
        ├── signup_page.dart            # Step wizard (Credentials -> Demographics -> Profile)
        ├── forgot_password_page.dart    # Recovery request interface
        └── home_placeholder_page.dart  # Authenticated landing page (Mic view)
```

Also, registered authentication objects in [lib/core/services/injection_container.dart](file:///c:/Users/amuda/OneDrive/Desktop/HeyFriend/lib/core/services/injection_container.dart).

---

## 3. Required Packages
All packages used are already configured in `pubspec.yaml`:
* `supabase_flutter`: Core Supabase database/auth integration.
* `flutter_bloc`: Clean state emission and updates.
* `get_it`: Service locator for dependency injection.
* `equatable`: Value object comparison.
* `dartz`: Functional type definitions (`Either`, `Unit`).

---

## 4. Setup Instructions

### Step 1: Database Setup
1. Go to your [Supabase Dashboard](https://supabase.com).
2. Open the **SQL Editor** -> click **New Query**.
3. Paste the contents of [supabase_schema.sql](file:///c:/Users/amuda/OneDrive/Desktop/HeyFriend/supabase_schema.sql) and click **Run**.
4. This script scaffolds the `profiles` table and configures a PostgreSQL trigger that automatically inserts a blank profile row whenever a new user registers in Supabase Auth.

### Step 2: Environment Variables
Create or update the [.env](file:///c:/Users/amuda/OneDrive/Desktop/HeyFriend/.env) file in the root of your project:
```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

### Step 3: Password Recovery Redirect URL
For the forgot password callback to route back to your application:
1. Go to **Authentication** -> **URL Configuration** in the Supabase Dashboard.
2. In the **Redirect URLs** field, add your deep link callback URL:
   `io.supabase.heyfriend://reset-callback`

---

## 5. Verification
* Run `flutter analyze` to ensure there are no static errors or warnings.
* Run `flutter test` to execute widget rendering validations.
