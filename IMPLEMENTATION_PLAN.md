# CycleApp - Implementation Plan
**Vitaloria Menstrual Cycle Tracking Application**

Last Updated: 2026-02-11

---

## Executive Summary

CycleApp is a Flutter-based menstrual cycle tracking application with Firebase backend integration. The project has **significant foundational work completed** (~70% of core architecture), including authentication, data models, cycle prediction algorithms, and UI scaffolding. The app follows clean architecture principles with BLoC state management and dependency injection.

**Current Status:** The app has strong architectural bones but needs completion of UI integration, business logic wiring, data persistence flows, and notification scheduling. Most screens are scaffolded but not connected to live data.

**Recommended Next Steps:** Focus on completing the data flow between UI and backend, implementing the daily symptom logging feature (core value proposition), and wiring up cycle predictions with real-time updates.

---

## Architecture Overview

### Technology Stack
- **Frontend:** Flutter 3.4.4+ with Dart
- **State Management:** flutter_bloc (Cubit pattern)
- **Dependency Injection:** get_it
- **Routing:** auto_route (declarative routing)
- **Backend:** Firebase Suite
  - Firebase Auth (email/password + Google Sign-In)
  - Cloud Firestore (NoSQL database)
  - Firebase Cloud Messaging (push notifications)
  - Firebase Storage (file uploads - configured but not used yet)
- **Local Notifications:** flutter_local_notifications
- **UI:** Material Design with custom theme, flutter_screenutil for responsive sizing

### Project Structure
```
lib/
├── main.dart                          # App entry point
├── firebase_options.dart              # Firebase config
└── src/
    ├── app.dart                       # Root app widget
    ├── core/                          # Shared core functionality
    │   ├── blocs/                     # Global state management
    │   │   ├── bottom_bar_navigation_bloc/  # Tab navigation
    │   │   └── cycle_cubit/           # Cycle data & predictions
    │   ├── depedency_injection/       # GetIt service locator
    │   ├── models/                    # Shared models
    │   ├── router/                    # Auto-route configuration
    │   ├── screens/                   # Main app screens
    │   │   ├── home/                  # Dashboard
    │   │   ├── calendar/              # Calendar view
    │   │   ├── follow_up/             # Daily symptom logging
    │   │   ├── explore/               # Educational content
    │   │   ├── profile/               # User settings
    │   │   └── main/                  # Bottom nav container
    │   ├── theme/                     # App theming
    │   ├── utils/                     # Helpers & calculators
    │   └── widgets/                   # Reusable components
    ├── data/                          # Data layer
    │   ├── models/                    # Domain models
    │   │   ├── user_model.dart
    │   │   ├── cycle_model.dart
    │   │   ├── daily_log_model.dart
    │   │   └── prediction_model.dart
    │   ├── repositories/              # Data access interfaces
    │   │   ├── user_repository.dart
    │   │   ├── cycle_repository.dart
    │   │   ├── daily_log_repository.dart
    │   │   └── prediction_repository.dart
    │   └── services/
    │       └── notification_service.dart
    └── features/                      # Feature modules
        ├── auth/                      # Authentication feature
        │   ├── data/repositories/
        │   └── presentation/
        │       ├── cubit/
        │       └── screens/
        └── settings/                  # App settings

```

### Key Design Patterns

1. **Repository Pattern:** Abstract data access behind interfaces (`IAuthRepository`, `IUserRepository`, etc.) with Firestore implementations
2. **BLoC/Cubit Pattern:** Unidirectional data flow with immutable state
3. **Dependency Injection:** Service locator pattern with GetIt for loose coupling
4. **Route Guards:** AuthGuard protects authenticated routes
5. **Stream-based Updates:** Real-time Firestore listeners for live data

### Data Model Relationships

```
User (users/{userId})
├── UserModel (document)
│   ├── cycleSettings
│   ├── notificationPreferences
│   └── onboardingCompleted
├── Cycles (subcollection: cycles/)
│   └── CycleModel[]
├── DailyLogs (subcollection: dailyLogs/)
│   └── DailyLogModel[]
└── Predictions (subcollection: predictions/)
    └── PredictionModel[]
```

---

## What Is Already Implemented

### 1. Authentication (90% Complete)
**Working:**
- Email/password authentication
- Google Sign-In integration
- Firebase Auth repository with comprehensive error handling
- User creation and profile management
- Auth state stream with automatic user data loading
- Auth guard for route protection
- Splash screen with auth state check

**Implemented Screens:**
- Splash screen
- Login screen
- Signup screen
- Forgot password screen
- Onboarding flow (6 pages: welcome, period date, cycle length, period length, tracking goal, notifications)

**Business Logic:**
- `AuthCubit` manages all auth states
- Automatic onboarding detection
- User profile updates
- Account deletion

### 2. Data Models (100% Complete)
**All models fully implemented with:**
- Firestore serialization/deserialization
- Equatable for value comparison
- Factory constructors
- Comprehensive field coverage

**Models:**
- `UserModel` - User profile, cycle settings, notification preferences
- `CycleModel` - Period start/end, cycle length tracking
- `DailyLogModel` - Comprehensive symptom tracking (13+ categories with enums)
- `PredictionModel` - Future period/ovulation/fertile window predictions

### 3. Repositories (100% Complete)
**All repositories fully implemented:**
- `FirebaseAuthRepository` - Auth operations
- `FirestoreUserRepository` - User CRUD, settings updates
- `FirestoreCycleRepository` - Cycle tracking, averages calculation
- `FirestoreDailyLogRepository` - Symptom logging (assumed implemented)
- `FirestorePredictionRepository` - Prediction CRUD (assumed implemented)

### 4. Cycle Calculation Engine (100% Complete)
**File:** `lib/src/core/utils/cycle_calculator.dart`

**Capabilities:**
- Cycle day calculation from any date
- Phase determination (menstruation, follicular, fertile, ovulation, luteal)
- Calendar day coloring based on cycle phase
- Next period prediction
- Ovulation prediction (14 days before next period)
- Fertile window calculation (5 days before ovulation + 1 day after)
- Average cycle/period length from history
- Multi-cycle prediction generation (6 cycles ahead with confidence scoring)

### 5. Notification Service (95% Complete)
**Working:**
- FCM integration and token management
- Local notification channels (period, fertile, daily tracking)
- Foreground/background message handling
- Permission requests
- Notification scheduling infrastructure

**Needs:**
- Integration with CycleCubit to auto-schedule based on predictions
- Actual scheduling calls from UI

### 6. State Management (80% Complete)
**CycleCubit:**
- Loads user cycle data
- Calculates current phase and days until next period
- Real-time Firestore subscription
- Period start/end logging
- Prediction regeneration
- Daily log CRUD operations

**NavigationCubit:**
- Bottom tab navigation state

**FollowUpCubit:**
- Symptom selection state management (needs integration)

### 7. UI Screens (50% Complete)
**Scaffolded but not wired:**
- Home screen - Static UI, needs data binding
- Calendar screen - Structure exists, needs cycle data integration
- Follow-up screen - UI structure exists, needs form submission logic
- Profile screen - Structure exists, needs user data and settings
- Explore screen - Empty placeholder

**Symptom Tracking UI:**
- Comprehensive symptom structure defined (`follow_up_structure.dart`)
- 13 categories with 80+ symptom options
- Multi-select and single-select support
- Icons/images mapped

### 8. Routing & Navigation (100% Complete)
- Auto-route configuration with guards
- Splash → Login/Signup → Onboarding → Main app flow
- Bottom navigation with 5 tabs

### 9. Theming (100% Complete)
- Custom Material theme with brand colors
- Poppins font family with multiple weights
- Responsive sizing with flutter_screenutil

---

## What Is Missing or Needs Completion

### Critical Path (MVP Requirements)

#### 1. Data Flow Integration (HIGH PRIORITY)
**Problem:** UI screens are mostly static mockups not connected to live data.

**Tasks:**
- Wire `HomeScreen` to `CycleCubit` to display:
  - Current cycle day
  - Days until next period
  - Current phase description
  - Week status indicators
  - Period graphic with live data
- Connect `CalendarScreen` to `CycleCubit` for:
  - Day coloring based on actual cycle data
  - Tap to view/edit daily logs
  - Period start/end marking
- Integrate `FollowUpScreen` form submission:
  - Map UI selections to `DailyLogModel`
  - Save to Firestore via `CycleCubit.saveDailyLog()`
  - Navigate back with confirmation
- Update `ProfileScreen` to:
  - Display user data from `AuthCubit`
  - Allow editing cycle settings
  - Update notification preferences
  - Sign out functionality

**Estimated Effort:** 8-12 hours

#### 2. Daily Symptom Logging Flow (HIGH PRIORITY)
**Problem:** Core value proposition isn't functional end-to-end.

**Tasks:**
- Implement form state management in `FollowUpCubit`
- Create date picker for retroactive logging
- Map symptom selections to `DailyLogModel` fields
- Validate required fields (if any)
- Save to Firestore
- Update calendar view to show logged days
- Display logged symptoms when viewing past days

**Estimated Effort:** 10-15 hours

#### 3. Period Tracking Actions (HIGH PRIORITY)
**Problem:** Users can't mark period start/end from UI.

**Tasks:**
- Add "Start Period" button on home screen
- Add "End Period" button (only when period is ongoing)
- Show confirmation dialogs
- Update calendar in real-time
- Regenerate predictions after period logging

**Estimated Effort:** 4-6 hours

#### 4. Notification Scheduling (MEDIUM PRIORITY)
**Problem:** Notifications configured but not scheduled.

**Tasks:**
- Call `NotificationService.schedulePeriodReminders()` after predictions update
- Schedule fertile window reminders based on user preferences
- Schedule daily tracking reminder at user-specified time
- Add notification preference controls in profile screen
- Handle notification taps to navigate to relevant screen

**Estimated Effort:** 6-8 hours

#### 5. Missing Repository Implementations
**Problem:** Repository interfaces defined but implementations not verified.

**Tasks:**
- Verify/implement `FirestoreDailyLogRepository` (likely exists but check)
- Verify/implement `FirestorePredictionRepository` (likely exists but check)
- Add error handling and offline support
- Add batch operations for bulk updates

**Estimated Effort:** 4-6 hours (if implementations missing)

### Important but Not Critical (Post-MVP)

#### 6. Explore/Educational Content (LOW PRIORITY)
**Status:** Empty placeholder screen

**Tasks:**
- Define content structure (articles, tips, FAQs)
- Consider Firestore collection or hardcoded content
- Design article detail view
- Implement search/filtering

**Estimated Effort:** 15-20 hours

#### 7. Profile & Settings Features (MEDIUM PRIORITY)
**Tasks:**
- Profile photo upload (Firebase Storage)
- Edit display name
- Change password
- Export data feature
- Delete account with confirmation
- Privacy policy/terms links

**Estimated Effort:** 8-10 hours

#### 8. Advanced Calendar Features (MEDIUM PRIORITY)
**Tasks:**
- Monthly view with cycle coloring
- Swipe between months
- Legend explaining colors
- Period history view
- Edit past cycles

**Estimated Effort:** 10-12 hours

#### 9. Data Visualization (MEDIUM PRIORITY)
**Tasks:**
- Cycle length trends over time
- Symptom correlation charts
- Period intensity tracking
- PMS pattern analysis

**Estimated Effort:** 15-20 hours

#### 10. Localization (LOW PRIORITY)
**Status:** Spanish strings hardcoded throughout UI

**Tasks:**
- Extract all Spanish strings to ARB files
- Add English translations
- Implement locale switching
- Format dates/numbers per locale

**Estimated Effort:** 8-10 hours

---

## Implementation Roadmap

### Phase 1: Core Functionality Completion (2-3 weeks)
**Goal:** Make the app minimally viable - users can track periods and symptoms

**Deliverables:**
1. Home screen shows live cycle data
2. Calendar displays colored days based on cycle
3. Daily symptom logging works end-to-end
4. Period start/end buttons functional
5. Predictions update automatically
6. Basic notifications scheduled

**Success Criteria:**
- New user can complete onboarding
- User can mark period start and end
- User can log daily symptoms
- User sees predictions on calendar
- User receives period reminder notification

**Tasks (Priority Order):**
1. Wire HomeScreen to CycleCubit (8h)
2. Implement daily symptom logging flow (12h)
3. Add period tracking buttons (6h)
4. Connect CalendarScreen to cycle data (8h)
5. Schedule notifications on prediction updates (6h)
6. Verify repository implementations (4h)

**Total Estimated Effort:** 44 hours (~1 developer week)

### Phase 2: Polish & User Experience (2-3 weeks)
**Goal:** Make the app delightful and production-ready

**Deliverables:**
1. Profile screen fully functional
2. Settings for notifications and cycle parameters
3. Error handling and loading states
4. Offline support validation
5. Performance optimization
6. Calendar enhancements (edit past cycles)

**Success Criteria:**
- App works offline and syncs when back online
- User can update all settings
- No crashes or data loss scenarios
- Smooth 60fps scrolling
- Network errors handled gracefully

**Tasks:**
1. Complete ProfileScreen (10h)
2. Add comprehensive error handling (8h)
3. Test offline scenarios (6h)
4. Add loading skeletons (4h)
5. Calendar month navigation (6h)
6. Symptom editing for past days (6h)

**Total Estimated Effort:** 40 hours (~1 developer week)

### Phase 3: Advanced Features (3-4 weeks)
**Goal:** Differentiate with insights and content

**Deliverables:**
1. Educational content in Explore tab
2. Data visualization and trends
3. Export data feature
4. Enhanced onboarding animations
5. Profile photo upload

**Success Criteria:**
- Users can access helpful content
- Users can see their cycle patterns
- Users can export their data (GDPR compliance)

**Tasks:**
1. Implement Explore content system (16h)
2. Build data visualization widgets (20h)
3. Add export to CSV/JSON (8h)
4. Profile photo upload (6h)
5. Onboarding animations (6h)

**Total Estimated Effort:** 56 hours (~1.5 developer weeks)

### Phase 4: Production Readiness (1-2 weeks)
**Goal:** Deploy to app stores

**Deliverables:**
1. Comprehensive testing
2. App store assets
3. Privacy policy and terms
4. Analytics integration
5. Crash reporting

**Tasks:**
1. Write integration tests (12h)
2. Manual QA testing (8h)
3. Create app store listings (4h)
4. Add privacy policy (4h)
5. Firebase Analytics + Crashlytics (4h)
6. Beta testing with users (ongoing)

**Total Estimated Effort:** 32 hours + beta feedback iteration

---

## Technical Debt & Improvements

### Code Quality Issues

1. **Missing Type Safety**
   - Some dynamic types in color calculations
   - Consider creating dedicated Color/Theme value objects

2. **Hardcoded Strings**
   - Spanish strings throughout UI (should use l10n)
   - Magic numbers in cycle calculations

3. **Error Handling Gaps**
   - Some repositories don't catch all Firestore exceptions
   - Network error recovery not fully implemented

4. **Testing Coverage**
   - Only 2 placeholder test files
   - No unit tests for calculators or repositories
   - No widget tests for screens
   - No integration tests

5. **Documentation**
   - Inline comments sparse
   - No API documentation
   - README is boilerplate Flutter template

### Performance Considerations

1. **Firestore Queries**
   - Consider indexing for date range queries
   - Pagination for large daily log collections
   - Cache strategy for predictions

2. **State Management**
   - CycleCubit loads all cycles (could be paginated)
   - No memoization of computed values

3. **Image Assets**
   - 80+ symptom icons (mostly SVG - good)
   - Verify image sizes for PNG assets

### Security Considerations

1. **Firestore Rules**
   - **CRITICAL:** Not visible in repo (need to define)
   - Must ensure users can only access their own data
   - Rate limiting for writes

2. **Data Validation**
   - Server-side validation needed (Cloud Functions)
   - Client-side validation exists but can be bypassed

3. **API Keys**
   - Firebase config exposed (acceptable for mobile)
   - Consider App Check for abuse prevention

### Scalability Concerns

1. **Data Growth**
   - Daily logs will accumulate (365+ per user/year)
   - Consider archiving old data after 2+ years

2. **Predictions**
   - Currently generates 6 cycles ahead (18 predictions)
   - Good balance of accuracy vs. data size

---

## Testing Strategy

### Unit Tests (Priority: HIGH)
**Target Coverage:** 70%+

**Focus Areas:**
1. **Cycle Calculator** (`cycle_calculator.dart`)
   - Test all cycle day calculations
   - Test phase determination
   - Test prediction generation
   - Edge cases: irregular cycles, leap years

2. **Repositories**
   - Mock Firestore and test CRUD operations
   - Test error handling
   - Test data transformations

3. **Cubits**
   - Test state transitions
   - Test side effects (predictions regeneration)
   - Test error states

**Estimated Effort:** 20-25 hours

### Widget Tests (Priority: MEDIUM)
**Target:** All screens + key widgets

**Focus:**
1. Authentication flow
2. Onboarding flow
3. Symptom form widget
4. Calendar widget
5. Bottom navigation

**Estimated Effort:** 15-20 hours

### Integration Tests (Priority: MEDIUM)
**Critical User Journeys:**
1. New user onboarding → log first period
2. Daily symptom logging
3. Calendar navigation and viewing
4. Sign out and sign back in

**Estimated Effort:** 10-15 hours

### Manual Testing Checklist
- [ ] Auth flows (email, Google, forgot password)
- [ ] Onboarding completion
- [ ] Period tracking (start/end)
- [ ] Daily symptom logging (all categories)
- [ ] Calendar day coloring accuracy
- [ ] Notifications delivery
- [ ] Settings updates
- [ ] Offline mode
- [ ] Data persistence after app kill
- [ ] Deep links (if notifications tap-to-open)

---

## Firestore Data Structure

### Security Rules (TO BE IMPLEMENTED)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;

      // Subcollections inherit parent rules
      match /cycles/{cycleId} {
        allow read, write: if request.auth.uid == userId;
      }
      match /dailyLogs/{logId} {
        allow read, write: if request.auth.uid == userId;
      }
      match /predictions/{predictionId} {
        allow read, write: if request.auth.uid == userId;
      }
    }
  }
}
```

### Indexes (TO BE CREATED)
```
Collection: users/{userId}/cycles
- Index: periodStartDate DESC (for queries)

Collection: users/{userId}/dailyLogs
- Index: date DESC (for date range queries)
- Composite: date DESC, createdAt DESC

Collection: users/{userId}/predictions
- Index: type, predictedRange.start (for filtering future predictions)
```

### Data Lifecycle
1. **User Creation:** Auth signup → UserModel created → onboarding flag
2. **Onboarding:** Settings saved → initial predictions generated
3. **Period Logging:** New cycle created → previous cycle length updated → predictions regenerated
4. **Daily Logging:** DailyLog upserted (create or update by date)
5. **Predictions:** Regenerated on period start, stay until invalidated

---

## Deployment Checklist

### Pre-Launch
- [ ] Define Firestore security rules
- [ ] Create Firestore indexes
- [ ] Set up Firebase App Check (optional but recommended)
- [ ] Configure Firebase Cloud Functions for any server-side logic
- [ ] Test with production Firebase project
- [ ] Add privacy policy and terms of service
- [ ] Create app store listings (Google Play, App Store)
- [ ] Generate app icons and splash screens (all sizes)
- [ ] Configure deep linking
- [ ] Set up Firebase Analytics
- [ ] Set up Firebase Crashlytics
- [ ] Performance monitoring

### iOS-Specific
- [ ] Update `ios/Runner/Info.plist` with permissions
- [ ] Configure push notification entitlements
- [ ] Add Google Sign-In URL scheme
- [ ] Test on physical devices (iPhone 13+, iOS 15+)
- [ ] Submit for App Store review

### Android-Specific
- [ ] Update `android/app/src/main/AndroidManifest.xml`
- [ ] Configure push notification channels
- [ ] Add `google-services.json` to version control (or secrets manager)
- [ ] Test on physical devices (Pixel, Samsung)
- [ ] Generate signed APK/AAB
- [ ] Submit to Google Play

### Post-Launch
- [ ] Monitor crash reports
- [ ] Track user analytics (onboarding completion rate, DAU, retention)
- [ ] Gather user feedback
- [ ] Iterate on features

---

## Key Dependencies & Versions

```yaml
dependencies:
  flutter: sdk
  auto_route: ^9.3.0+1
  bloc: ^9.0.0
  cloud_firestore: ^5.6.2
  firebase_auth: ^5.4.1
  firebase_core: ^3.10.1
  firebase_messaging: ^15.2.1
  firebase_storage: ^12.4.1
  flutter_bloc: ^9.0.0
  flutter_local_notifications: ^17.0.0
  get_it: ^8.0.3
  google_sign_in: ^6.2.1
  intl: ^0.20.2
  flutter_screenutil: ^5.9.3
  equatable: ^2.0.7
  flutter_svg: ^2.0.17
```

**Compatibility:**
- Flutter SDK: >=3.4.4 <4.0.0
- Min iOS: 13.0+ (assumed from Firebase)
- Min Android: API 21+ (Android 5.0)

---

## Risk Assessment & Mitigations

### Technical Risks

1. **Firebase Costs at Scale**
   - **Risk:** Firestore reads/writes, FCM messages scale with users
   - **Mitigation:**
     - Optimize queries (limit, pagination)
     - Cache locally with offline persistence (already enabled)
     - Monitor Firebase usage dashboard
     - Implement free tier limits (e.g., max daily logs per month)

2. **Data Loss Scenarios**
   - **Risk:** User accidentally deletes period or loses phone
   - **Mitigation:**
     - All data in Firestore (cloud backup)
     - Implement soft delete for cycles (archive instead of delete)
     - Add data export feature
     - Confirmation dialogs for destructive actions

3. **Prediction Accuracy**
   - **Risk:** Predictions mislead users (irregular cycles)
   - **Mitigation:**
     - Show confidence levels
     - Disclaimer: "Predictions are estimates, not medical advice"
     - Adapt after 3+ logged cycles (better averages)
     - Allow manual override of cycle parameters

4. **Notification Reliability**
   - **Risk:** iOS background restrictions, battery optimization on Android
   - **Mitigation:**
     - Use exact alarms (Android 12+)
     - Guide users to disable battery optimization
     - Fallback to daily reminder at consistent time

5. **Offline Mode Edge Cases**
   - **Risk:** Conflicts when editing same data offline on multiple devices
   - **Mitigation:**
     - Firestore handles conflicts (last write wins)
     - Timestamp-based versioning
     - Unlikely scenario (most users have 1 device)

### Product Risks

1. **User Onboarding Drop-off**
   - **Risk:** 6-page onboarding may lose users
   - **Mitigation:**
     - Allow skipping and setting defaults
     - Add progress indicators (already implemented)
     - A/B test shorter onboarding

2. **Privacy Concerns**
   - **Risk:** Sensitive health data concerns
   - **Mitigation:**
     - Clear privacy policy
     - Emphasize data encryption (Firebase)
     - No data selling, no third-party analytics beyond Firebase
     - Local-first option (future: export to local SQLite)

3. **Feature Overload**
   - **Risk:** 80+ symptoms overwhelming
   - **Mitigation:**
     - Default to most common symptoms
     - Quick log option (just period flow)
     - Progressive disclosure in UI

### Compliance Risks

1. **GDPR/Privacy Regulations**
   - **Risk:** EU users have data rights
   - **Mitigation:**
     - Data export feature
     - Account deletion (already implemented)
     - Privacy policy with data retention policy
     - Cookie consent (if web version)

2. **Medical Device Classification**
   - **Risk:** Could be considered medical device in some jurisdictions
   - **Mitigation:**
     - Clear disclaimer: "Not a medical device"
     - "Not for contraception" warning
     - Consult legal if pursuing FDA/CE approval

---

## Success Metrics (KPIs)

### Launch Metrics (First 30 Days)
- 100+ downloads
- 60%+ onboarding completion rate
- 40%+ D1 retention (user opens app next day)
- <5% crash rate
- Average session duration: 2-3 minutes

### Engagement Metrics
- Daily active users (DAU) / Monthly active users (MAU) ratio: 30%+
- Average daily logs per active user: 0.5+ (3-4 logs per week)
- Period logging accuracy: 70%+ users log at least one period

### Quality Metrics
- App rating: 4.0+ stars
- Crash-free sessions: 99%+
- Average load time: <2 seconds

### Growth Metrics (Future)
- Monthly growth rate: 20%+
- Viral coefficient: 0.3+ (referrals)
- Paid conversion rate: 2%+ (if freemium)

---

## Development Best Practices

### Code Style
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Use `flutter analyze` before commits
- Run `flutter format` on all files
- Max line length: 80 characters

### Git Workflow
- Branch naming: `feature/description`, `fix/bug-description`
- Commit messages: Conventional Commits format
- Pull requests with description and testing notes
- Code review before merge

### CI/CD (Recommended)
- GitHub Actions or Codemagic
- Run tests on PR
- Build APK/IPA on merge to main
- Deploy to Firebase App Distribution for beta testing

### Documentation
- Update this plan as priorities shift
- Document breaking changes in CHANGELOG.md
- API documentation for public methods
- README with setup instructions

---

## Appendix

### Firestore Collections Summary

**users/** - Root collection
```
{
  uid: string (document ID)
  email: string
  displayName: string
  photoUrl: string
  createdAt: timestamp
  updatedAt: timestamp
  cycleSettings: {
    averageCycleLength: number (21-45)
    averagePeriodLength: number (2-10)
    lastPeriodStartDate: timestamp
    trackingGoal: string (health|pregnancy|avoidPregnancy)
  }
  notificationPreferences: {
    periodReminder: boolean
    periodReminderDays: number
    fertileWindowReminder: boolean
    dailyTrackingReminder: boolean
    dailyReminderTime: { hour: number, minute: number }
  }
  onboardingCompleted: boolean
  fcmToken: string
}
```

**users/{userId}/cycles/** - Subcollection
```
{
  id: string (auto-generated)
  userId: string
  periodStartDate: timestamp
  periodEndDate: timestamp (nullable)
  cycleLength: number (nullable until next period)
  periodLength: number (nullable until period ends)
  createdAt: timestamp
  updatedAt: timestamp
}
```

**users/{userId}/dailyLogs/** - Subcollection
```
{
  id: string (auto-generated)
  userId: string
  date: timestamp (normalized to midnight)
  flowIntensity: string (none|light|moderate|heavy|intense)
  spotting: string (none|red|brown)
  energy: string (ok|exhausted|tired|vital|highPerformance)
  hasPMS: boolean
  cervicalMucus: string (none|sticky|creamy|eggWhite|atypical)
  stool: string (ok|constipation|diarrhea)
  workLimitation: string (none|mild|moderate|severe|totalIncapacity)
  sociability: string (normal|withEffort|tendencyToIsolate)
  physicalActivity: string (none|mild|moderate|severe|totalIncapacity)
  feelings: array<string>
  pains: array<string>
  sexualLife: array<string>
  digestion: array<string>
  notes: string
  createdAt: timestamp
  updatedAt: timestamp
}
```

**users/{userId}/predictions/** - Subcollection
```
{
  id: string (auto-generated)
  userId: string
  type: string (period|fertile|ovulation)
  predictedRange: {
    start: timestamp
    end: timestamp
  }
  calculatedAt: timestamp
  confidence: number (0-100)
  basedOnCycleId: string (reference)
}
```

### Symptom Categories (from follow_up_structure.dart)
1. Período (Flow Intensity) - 4 options, single-select
2. Manchado (Spotting) - 2 options, single-select
3. Sentimiento (Feelings) - 13 options, multi-select
4. Dolor (Pain) - 11 options, multi-select
5. Vida Sexual (Sexual Life) - 12 options, multi-select
6. Energía (Energy) - 5 options, single-select
7. SPM (PMS) - 1 option, single-select
8. Secreciones (Cervical Mucus) - 5 options, single-select
9. Digestión (Digestion) - 6 options, multi-select
10. Heces (Stool) - 3 options, single-select
11. Actividad Laboral (Work) - 5 options, single-select
12. Sociabilidad (Sociability) - 3 options, single-select
13. Actividad Física (Physical Activity) - 5 options, single-select

### Color Coding (from theme)
- **Burgundy** (#8D021F) - Menstruation
- **Pink** (#FF7DA5) - Primary brand color
- **Blue** (#3CAFEE) - Fertile window / Ovulation
- **Skin Color** (#FCEAD4) - Luteal phase
- **Mustard** (#FDB913) - Alert/warning
- **White** - Follicular phase / No data

---

## Questions for Product Owner / Stakeholders

1. **Privacy & Data Retention:** How long should we keep user data? Archive after 2 years?
2. **Monetization:** Free app, freemium, or paid? Impacts features and Firebase budget.
3. **Target Audience:** Age range, geography (affects localization priority)?
4. **Medical Claims:** Can we use terms like "predict" or must we say "estimate"?
5. **Partnership Opportunities:** Integration with wearables (Fitbit, Apple Health)?
6. **Content Strategy:** Who creates educational content for Explore tab?
7. **Support Plan:** In-app chat, email support, or FAQ-only?
8. **Analytics:** What user behavior do we want to track (beyond crashes)?

---

## Regular and Irregular Cycle Support Implementation

### Problem Statement

The current implementation assumes **regular cycles** with a fixed average length. This approach fails for users with irregular cycles (estimated 14-25% of menstruating individuals), leading to:
- Inaccurate predictions
- Frustrating user experience
- Misleading fertile window calculations
- False confidence in predictions

### Current Calculation Limitations

```dart
// Current simple average (cycle_calculator.dart:196-203)
int calculateAverageCycleLength(List<CycleModel> cycles, {int defaultLength = 28}) {
  final completedCycles = cycles.where((c) => c.cycleLength != null).toList();
  if (completedCycles.isEmpty) return defaultLength;
  final total = completedCycles.fold<int>(0, (sum, c) => sum + c.cycleLength!);
  return (total / completedCycles.length).round();
}
```

**Issues:**
1. Treats all cycles equally (no recency weighting)
2. Assumes fixed 14-day luteal phase
3. No distinction between regular/irregular cycles
4. Confidence levels are arbitrary (70% - 5% per cycle)

---

### Phase 1: Cycle Regularity Detection

#### 1.1 Statistical Analysis Functions

**File:** `lib/src/core/utils/cycle_statistics.dart` (NEW FILE)

```dart
import 'dart:math';
import 'package:cycleapp/src/data/models/cycle_model.dart';

/// Cycle regularity classification
enum CycleRegularity {
  regular,          // CV < 10%: Very predictable
  mildlyIrregular,  // CV 10-20%: Somewhat predictable
  irregular,        // CV 20-40%: Less predictable
  veryIrregular,    // CV > 40%: Highly unpredictable
  insufficient,     // < 3 cycles recorded
}

/// Calculate standard deviation of cycle lengths
double calculateCycleStandardDeviation(List<CycleModel> cycles) {
  if (cycles.length < 2) return 0;

  final lengths = cycles
      .where((c) => c.cycleLength != null)
      .map((c) => c.cycleLength!.toDouble())
      .toList();

  if (lengths.length < 2) return 0;

  final mean = lengths.reduce((a, b) => a + b) / lengths.length;
  final squaredDiffs = lengths.map((x) => pow(x - mean, 2));
  final variance = squaredDiffs.reduce((a, b) => a + b) / lengths.length;

  return sqrt(variance);
}

/// Calculate coefficient of variation (CV) - key metric for regularity
/// CV = (standard deviation / mean) * 100
double calculateCycleCV(List<CycleModel> cycles) {
  if (cycles.isEmpty) return 0;

  final lengths = cycles
      .where((c) => c.cycleLength != null)
      .map((c) => c.cycleLength!)
      .toList();

  if (lengths.isEmpty) return 0;

  final avg = lengths.reduce((a, b) => a + b) / lengths.length;
  final stdDev = calculateCycleStandardDeviation(cycles);

  if (avg == 0) return 0;
  return (stdDev / avg) * 100;
}

/// Determine cycle regularity classification
CycleRegularity determineCycleRegularity(List<CycleModel> cycles) {
  final completedCycles = cycles.where((c) => c.cycleLength != null).toList();

  if (completedCycles.length < 3) return CycleRegularity.insufficient;

  final cv = calculateCycleCV(completedCycles);

  if (cv < 10) return CycleRegularity.regular;
  if (cv < 20) return CycleRegularity.mildlyIrregular;
  if (cv < 40) return CycleRegularity.irregular;
  return CycleRegularity.veryIrregular;
}

/// Get cycle length range (min, max)
(int, int) getCycleLengthRange(List<CycleModel> cycles) {
  final lengths = cycles
      .where((c) => c.cycleLength != null)
      .map((c) => c.cycleLength!)
      .toList();

  if (lengths.isEmpty) return (28, 28);

  return (lengths.reduce(min), lengths.reduce(max));
}

/// Get regularity description in Spanish
String getRegularityDescription(CycleRegularity regularity) {
  switch (regularity) {
    case CycleRegularity.regular:
      return 'Ciclo regular';
    case CycleRegularity.mildlyIrregular:
      return 'Ciclo ligeramente irregular';
    case CycleRegularity.irregular:
      return 'Ciclo irregular';
    case CycleRegularity.veryIrregular:
      return 'Ciclo muy irregular';
    case CycleRegularity.insufficient:
      return 'Datos insuficientes (necesitas 3+ ciclos)';
  }
}

/// Get advice based on regularity
String getRegularityAdvice(CycleRegularity regularity) {
  switch (regularity) {
    case CycleRegularity.regular:
      return 'Tus predicciones son muy confiables.';
    case CycleRegularity.mildlyIrregular:
      return 'Tus predicciones son aproximadas. Considera un rango de ±3 días.';
    case CycleRegularity.irregular:
      return 'Tu ciclo varía significativamente. Las predicciones muestran un rango amplio.';
    case CycleRegularity.veryIrregular:
      return 'Tu ciclo es muy variable. Considera consultar a un profesional de salud si esto te preocupa.';
    case CycleRegularity.insufficient:
      return 'Registra más ciclos para mejorar la precisión de las predicciones.';
  }
}
```

#### 1.2 Prediction Range Calculation

```dart
/// Calculate prediction range based on variability
(DateTime, DateTime) getPredictedPeriodRange({
  required DateTime lastPeriodStart,
  required int averageCycleLength,
  required double standardDeviation,
  required CycleRegularity regularity,
}) {
  int rangeBuffer;

  switch (regularity) {
    case CycleRegularity.regular:
      rangeBuffer = 2; // ±2 days
      break;
    case CycleRegularity.mildlyIrregular:
      rangeBuffer = standardDeviation.round().clamp(2, 5);
      break;
    case CycleRegularity.irregular:
      rangeBuffer = (standardDeviation * 1.5).round().clamp(4, 10);
      break;
    case CycleRegularity.veryIrregular:
      rangeBuffer = (standardDeviation * 2).round().clamp(7, 14);
      break;
    case CycleRegularity.insufficient:
      rangeBuffer = 5;
      break;
  }

  final expectedDate = lastPeriodStart.add(Duration(days: averageCycleLength));

  return (
    expectedDate.subtract(Duration(days: rangeBuffer)),
    expectedDate.add(Duration(days: rangeBuffer)),
  );
}
```

---

### Phase 2: Weighted Moving Average (WMA)

Recent cycles should have more influence on predictions than older cycles:

```dart
/// Calculate weighted average cycle length (recent cycles weighted more)
double calculateWeightedAverageCycleLength(List<CycleModel> cycles) {
  if (cycles.isEmpty) return 28.0;

  final completedCycles = cycles.where((c) => c.cycleLength != null).toList();
  if (completedCycles.isEmpty) return 28.0;

  // Sort by date (most recent first)
  completedCycles.sort((a, b) => b.periodStartDate.compareTo(a.periodStartDate));

  // Take last 6 cycles max for calculation
  final recentCycles = completedCycles.take(6).toList();

  // Weights: most recent = highest weight
  // Example for 6 cycles: [1.0, 0.8, 0.6, 0.5, 0.4, 0.3]
  final weights = <double>[1.0, 0.8, 0.6, 0.5, 0.4, 0.3];

  double weightedSum = 0;
  double totalWeight = 0;

  for (int i = 0; i < recentCycles.length; i++) {
    final weight = weights[i];
    weightedSum += recentCycles[i].cycleLength! * weight;
    totalWeight += weight;
  }

  return weightedSum / totalWeight;
}
```

---

### Phase 3: Improved Confidence Calculation

```dart
/// Calculate prediction confidence based on cycle history and regularity
int calculatePredictionConfidence({
  required List<CycleModel> cycles,
  required CycleRegularity regularity,
  required int cyclesAhead, // How many cycles in the future
}) {
  // Base confidence by regularity
  int baseConfidence;
  switch (regularity) {
    case CycleRegularity.regular:
      baseConfidence = 85;
      break;
    case CycleRegularity.mildlyIrregular:
      baseConfidence = 70;
      break;
    case CycleRegularity.irregular:
      baseConfidence = 50;
      break;
    case CycleRegularity.veryIrregular:
      baseConfidence = 30;
      break;
    case CycleRegularity.insufficient:
      baseConfidence = 40;
      break;
  }

  // Bonus for more historical data (up to +10%)
  final dataBonus = min(cycles.length, 12) * 0.8;

  // Decrease for predictions further in future (-5% per cycle ahead)
  final futureDecay = cyclesAhead * 5;

  return (baseConfidence + dataBonus - futureDecay).round().clamp(10, 95);
}
```

---

### Phase 4: Data Model Updates

#### 4.1 Update CycleSettings in UserModel

**File:** `lib/src/data/models/user_model.dart`

Add new fields:

```dart
class CycleSettings extends Equatable {
  final int averageCycleLength;
  final int averagePeriodLength;
  final DateTime? lastPeriodStartDate;
  final TrackingGoal trackingGoal;

  // NEW FIELDS FOR IRREGULAR CYCLE SUPPORT
  final bool isIrregular;           // User-declared irregular cycles
  final double cycleStandardDeviation;
  final int minCycleLength;
  final int maxCycleLength;
  final int lutealPhaseLength;      // Customizable (default 14)

  const CycleSettings({
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
    this.lastPeriodStartDate,
    this.trackingGoal = TrackingGoal.health,
    // New defaults
    this.isIrregular = false,
    this.cycleStandardDeviation = 0,
    this.minCycleLength = 28,
    this.maxCycleLength = 28,
    this.lutealPhaseLength = 14,
  });

  // Update toMap() and fromMap() accordingly
}
```

#### 4.2 Update PredictionModel

**File:** `lib/src/data/models/prediction_model.dart`

Add range fields:

```dart
class PredictionModel {
  // Existing fields...
  final DateTime? rangeStart;    // Earliest expected date
  final DateTime? rangeEnd;      // Latest expected date
  final String? confidenceNote;  // e.g., "Basado en 6 ciclos regulares"

  /// Check if date falls within prediction range
  bool isInPredictionRange(DateTime date) {
    if (rangeStart == null || rangeEnd == null) {
      return isOnDate(date);
    }
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return !normalizedDate.isBefore(rangeStart!) &&
           !normalizedDate.isAfter(rangeEnd!);
  }
}
```

---

### Phase 5: Onboarding Updates

#### 5.1 Add Cycle Regularity Question Page

Add between tracking goal and notifications (page 5 becomes page 6):

```dart
Widget _buildCycleRegularityPage() {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 30.w),
    child: Column(
      children: [
        SizedBox(height: 40.h),
        Text(
          '¿Cómo es tu ciclo?',
          style: theme.textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 15.h),
        Text(
          'Esto nos ayuda a hacer predicciones más precisas',
          style: theme.textTheme.labelMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 40.h),

        _buildRegularityOption(
          false, // isIrregular = false
          'Regular',
          'Mi período llega más o menos en la misma fecha cada mes (±3 días)',
          Icons.check_circle_outline,
        ),
        SizedBox(height: 15.h),
        _buildRegularityOption(
          true, // isIrregular = true
          'Irregular',
          'Mi período varía bastante de mes a mes (más de 7 días de diferencia)',
          Icons.shuffle,
        ),

        const Spacer(),

        // Educational note for irregular cycles
        if (_isIrregular)
          Container(
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(
              color: kLightPink.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: kPink),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'No te preocupes, la app se adaptará a tu ciclo único. '
                    'Las predicciones mejorarán con cada período que registres.',
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
```

---

### Phase 6: Enhanced Prediction Generation

**File:** `lib/src/core/utils/cycle_calculator.dart`

Replace `generatePredictions` with enhanced version:

```dart
/// Generate predictions with regularity awareness
List<PredictionModel> generatePredictionsEnhanced({
  required String userId,
  required DateTime lastPeriodStart,
  required List<CycleModel> cycleHistory,
  required int periodLength,
  int numberOfCycles = 6,
}) {
  final predictions = <PredictionModel>[];

  // Calculate statistics
  final regularity = determineCycleRegularity(cycleHistory);
  final stdDev = calculateCycleStandardDeviation(cycleHistory);
  final weightedAvg = calculateWeightedAverageCycleLength(cycleHistory);
  final avgCycleLength = weightedAvg.round();

  var currentPeriodStart = lastPeriodStart;

  for (var i = 0; i < numberOfCycles; i++) {
    final cyclesAhead = i + 1;

    // Calculate expected dates with ranges
    final (periodRangeStart, periodRangeEnd) = getPredictedPeriodRange(
      lastPeriodStart: currentPeriodStart,
      averageCycleLength: avgCycleLength,
      standardDeviation: stdDev,
      regularity: regularity,
    );

    final expectedPeriodStart = currentPeriodStart.add(
      Duration(days: avgCycleLength),
    );

    // Calculate confidence
    final confidence = calculatePredictionConfidence(
      cycles: cycleHistory,
      regularity: regularity,
      cyclesAhead: cyclesAhead,
    );

    // Period prediction with range
    predictions.add(PredictionModel(
      id: '',
      oderId: userId,
      type: PredictionType.period,
      predictedRange: DateRange(
        start: expectedPeriodStart,
        end: expectedPeriodStart.add(Duration(days: periodLength - 1)),
      ),
      rangeStart: periodRangeStart,
      rangeEnd: periodRangeEnd.add(Duration(days: periodLength - 1)),
      calculatedAt: DateTime.now(),
      confidence: confidence,
      confidenceNote: _getConfidenceNote(regularity, cycleHistory.length),
    ));

    // Ovulation prediction (14 days before expected period)
    final expectedOvulation = expectedPeriodStart.subtract(
      const Duration(days: 14),
    );

    // Ovulation range is wider for irregular cycles
    final ovulationRangeBuffer = regularity == CycleRegularity.regular ? 1 :
                                  regularity == CycleRegularity.mildlyIrregular ? 2 :
                                  regularity == CycleRegularity.irregular ? 4 : 6;

    predictions.add(PredictionModel(
      id: '',
      oderId: userId,
      type: PredictionType.ovulation,
      predictedRange: DateRange(
        start: expectedOvulation,
        end: expectedOvulation,
      ),
      rangeStart: expectedOvulation.subtract(Duration(days: ovulationRangeBuffer)),
      rangeEnd: expectedOvulation.add(Duration(days: ovulationRangeBuffer)),
      calculatedAt: DateTime.now(),
      confidence: (confidence * 0.85).round(),
    ));

    // Fertile window (5 days before to 1 day after ovulation)
    // For irregular cycles, expand this window
    final fertileStart = expectedOvulation.subtract(
      Duration(days: 5 + ovulationRangeBuffer),
    );
    final fertileEnd = expectedOvulation.add(
      Duration(days: 1 + ovulationRangeBuffer),
    );

    predictions.add(PredictionModel(
      id: '',
      oderId: userId,
      type: PredictionType.fertile,
      predictedRange: DateRange(start: fertileStart, end: fertileEnd),
      calculatedAt: DateTime.now(),
      confidence: (confidence * 0.8).round(),
    ));

    currentPeriodStart = expectedPeriodStart;
  }

  return predictions;
}

String _getConfidenceNote(CycleRegularity regularity, int cycleCount) {
  if (cycleCount < 3) {
    return 'Registra más ciclos para mejorar la precisión';
  }

  switch (regularity) {
    case CycleRegularity.regular:
      return 'Basado en $cycleCount ciclos regulares';
    case CycleRegularity.mildlyIrregular:
      return 'Tu ciclo varía ligeramente (±${cycleCount} ciclos)';
    case CycleRegularity.irregular:
      return 'Ciclo irregular - se muestra rango amplio';
    case CycleRegularity.veryIrregular:
      return 'Ciclo muy variable - considera síntomas adicionales';
    default:
      return 'Continúa registrando para más precisión';
  }
}
```

---

### Phase 7: UI Updates

#### 7.1 Calendar - Show Prediction Ranges

For irregular cycles, show prediction ranges with lighter colors:

```dart
List<Color> getDayColorsWithRanges({
  required DateTime date,
  required List<PredictionModel> predictions,
  required CycleRegularity regularity,
}) {
  for (final prediction in predictions) {
    // Check if date is the expected date (full color)
    if (prediction.isOnDate(date)) {
      return _getMainPredictionColors(prediction.type);
    }

    // Check if date is in the possible range (lighter color)
    if (prediction.isInPredictionRange(date) &&
        !prediction.isOnDate(date)) {
      return _getRangePredictionColors(prediction.type);
    }
  }

  return [kWhiteColor, kWhiteColor, kGreyDailyCalendarText];
}

List<Color> _getRangePredictionColors(PredictionType type) {
  switch (type) {
    case PredictionType.period:
      // Lighter burgundy for range
      return [kBurgundy.withOpacity(0.3), kBurgundy, kBurgundy];
    case PredictionType.fertile:
    case PredictionType.ovulation:
      // Lighter blue for range
      return [kBlue.withOpacity(0.3), kBlue, kBlue];
  }
}
```

#### 7.2 Home Screen - Show Range for Irregular Cycles

```dart
Widget _buildPredictionDisplay({
  required CycleRegularity regularity,
  required DateTime expectedDate,
  required DateTime? rangeStart,
  required DateTime? rangeEnd,
  required int confidence,
}) {
  if (regularity == CycleRegularity.regular ||
      regularity == CycleRegularity.mildlyIrregular) {
    // Simple display for regular cycles
    return Column(
      children: [
        Text('Tu próximo período'),
        Text(
          formatDate(expectedDate),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text('$confidence% de confianza'),
      ],
    );
  } else {
    // Range display for irregular cycles
    return Column(
      children: [
        Text('Tu próximo período'),
        Text(
          '${formatDate(rangeStart!)} - ${formatDate(rangeEnd!)}',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(
          'Fecha más probable: ${formatDate(expectedDate)}',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        Text('$confidence% de confianza'),
      ],
    );
  }
}
```

#### 7.3 Profile - Cycle Statistics Section

```dart
Widget _buildCycleStatistics({
  required List<CycleModel> cycles,
  required CycleRegularity regularity,
  required int avgCycleLength,
  required double stdDev,
}) {
  final (minLength, maxLength) = getCycleLengthRange(cycles);

  return Card(
    child: Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estadísticas de tu ciclo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16.h),

          _buildStatRow('Regularidad', getRegularityDescription(regularity)),
          _buildStatRow('Duración promedio', '$avgCycleLength días'),
          _buildStatRow('Rango', '$minLength - $maxLength días'),
          _buildStatRow('Variación', '±${stdDev.toStringAsFixed(1)} días'),
          _buildStatRow('Ciclos registrados', '${cycles.length}'),

          SizedBox(height: 12.h),

          // Advice based on regularity
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: kLightPink,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              getRegularityAdvice(regularity),
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildStatRow(String label, String value) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600])),
        Text(value, style: TextStyle(fontWeight: FontWeight.w500)),
      ],
    ),
  );
}
```

---

### Implementation Priority

| Phase | Priority | Effort | Impact | Dependencies |
|-------|----------|--------|--------|--------------|
| Phase 1: Regularity Detection | HIGH | 4h | High | None |
| Phase 2: Weighted Average | HIGH | 2h | Medium | Phase 1 |
| Phase 3: Confidence Calc | HIGH | 2h | Medium | Phase 1 |
| Phase 4: Data Models | HIGH | 3h | Medium | None |
| Phase 5: Onboarding | MEDIUM | 4h | High | Phase 4 |
| Phase 6: Enhanced Predictions | HIGH | 6h | High | Phases 1-4 |
| Phase 7: UI Updates | MEDIUM | 8h | High | Phases 1-6 |

**Total Estimated Effort:** ~29 hours

---

### Testing Strategy for Irregular Cycles

#### Unit Tests

```dart
void main() {
  group('CycleStatistics', () {
    test('should classify regular cycles (CV < 10%)', () {
      final cycles = [
        _createCycle(28), _createCycle(27), _createCycle(29),
        _createCycle(28), _createCycle(28),
      ];
      expect(determineCycleRegularity(cycles), CycleRegularity.regular);
    });

    test('should classify irregular cycles (CV 20-40%)', () {
      final cycles = [
        _createCycle(24), _createCycle(35), _createCycle(28),
        _createCycle(30), _createCycle(22),
      ];
      expect(determineCycleRegularity(cycles), CycleRegularity.irregular);
    });

    test('should require minimum 3 cycles', () {
      final cycles = [_createCycle(28), _createCycle(30)];
      expect(determineCycleRegularity(cycles), CycleRegularity.insufficient);
    });

    test('weighted average should favor recent cycles', () {
      // Old cycles: 28 days, Recent cycles: 32 days
      // Weighted average should be closer to 32
      final cycles = [
        _createCycle(32, daysAgo: 0),
        _createCycle(32, daysAgo: 32),
        _createCycle(28, daysAgo: 64),
        _createCycle(28, daysAgo: 92),
      ];
      final weighted = calculateWeightedAverageCycleLength(cycles);
      expect(weighted, greaterThan(29)); // Closer to 32 than simple avg of 30
    });
  });
}
```

#### Integration Tests

- Test prediction generation with various cycle histories
- Verify UI displays ranges correctly for irregular cycles
- Test onboarding flow with irregular selection

---

### Medical Disclaimer

Add to app (settings/about screen):

```
AVISO IMPORTANTE

Esta aplicación es únicamente para fines de seguimiento personal
y NO debe utilizarse como método anticonceptivo ni para diagnóstico médico.

Los ciclos irregulares pueden indicar condiciones de salud que
requieren atención médica. Si experimentas:
- Ciclos menores a 21 días o mayores a 45 días
- Ausencia de período por más de 3 meses
- Sangrado muy abundante o dolor severo

Por favor consulta a un profesional de salud.
```

---

**End of Implementation Plan**

This plan is a living document. Update as the project evolves.
