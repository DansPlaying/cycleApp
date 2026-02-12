# Cycle-App Codebase Analysis - Key Findings

## Project Overview

- **Project Name**: CycleApp (cycle-app)
- **Framework**: Flutter 3.4.4+ with Dart
- **Purpose**: Menstrual cycle tracking and women's health monitoring app
- **Architecture**: BLoC/Cubit pattern with auto_route navigation
- **Total Code**: ~2,567 lines of Dart code

## Key Technical Stack

- **State Management**: flutter_bloc (v9.0.0) + hooked_bloc
- **Navigation**: auto_route (v9.3.0+1)
- **Dependency Injection**: get_it (v8.0.3)
- **Firebase**: Already configured (Auth, Firestore, Storage, Messaging)
- **UI**: Material 3 with custom theme, flutter_screenutil for responsive design
- **Localization**: Spanish (primary), English support configured

## Project Structure

```
lib/src/
├── core/
│   ├── blocs/ (NavigationCubit, FollowUpCubit)
│   ├── screens/ (home, calendar, follow_up, profile, explore, main)
│   ├── widgets/ (bottom nav, follow_up forms, custom appbar)
│   ├── router/ (auto_route setup with guards)
│   ├── theme/ (custom pink/burgundy theme)
│   └── utils/ (date helpers, calendar data)
└── features/ (settings + sample features)
```

## Implemented Features

1. **Home Screen**: Cycle overview with graphic period tracker
2. **Calendar**: Custom calendar with follow-up integration
3. **Follow-Up System**: Comprehensive symptom tracking (13 categories, 80+ symptoms)
4. **Profile Page**: User profile with name/email (hardcoded data)
5. **Bottom Navigation**: 5 tabs with custom styling
6. **Theme**: Custom pink/burgundy Material 3 theme with Poppins font

## Critical Gaps

1. **No Firebase Integration**: Firebase packages installed but NOT used anywhere
2. **No Authentication**: AuthGuard is empty (returns true immediately)
3. **No Database Operations**: No Firestore queries/mutations
4. **Hardcoded Data**: User profiles, cycle data all mocked
5. **Incomplete Screens**: Explore and FollowUp pages are placeholders
6. **No Data Persistence**: Follow-up form save button does nothing
7. **No Tests**: Only boilerplate widget test exists

## Important File Locations

- Entry point: `/Users/dans/Documents/GitHub/cycle-app/lib/main.dart`
- Firebase config: `/Users/dans/Documents/GitHub/cycle-app/lib/firebase_options.dart`
- DI setup: `/Users/dans/Documents/GitHub/cycle-app/lib/src/core/depedency_injection/dependency_injection.dart`
- Follow-up data: `/Users/dans/Documents/GitHub/cycle-app/lib/src/core/widgets/follow_up/data/follow_up_structure.dart`
- Router: `/Users/dans/Documents/GitHub/cycle-app/lib/src/core/router/router.dart`
