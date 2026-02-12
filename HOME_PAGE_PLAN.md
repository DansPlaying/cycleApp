# Home Page Implementation Plan

## Current State Analysis

The home page currently displays:
1. **Week Period Status** - Shows 7 days with colored circles based on cycle phase
2. **Graphic Period** - Circular chart showing cycle progress, current day, and next period prediction
3. **"¿Cómo te sientes hoy?"** button - Not connected to any action
4. **Alert button** - "Notamos síntomas extraños" - Static, not data-driven

### Current Issues:
- No handling for users without cycle data (new users)
- No handling for insufficient data (< 3 cycles recorded)
- No differentiation between regular and irregular cycles in the UI
- Buttons are not functional
- No "Start Period" / "End Period" actions
- No loading or error states shown
- Week view defaults to burgundy when no data (confusing)

---

## Implementation Plan

### Step 1: Create Data State Handlers

**Goal:** Handle all possible data states gracefully

**States to handle:**
1. `CycleInitial` - App just started, no data loaded yet
2. `CycleLoading` - Data is being fetched
3. `CycleLoaded` with NO data - User has never logged a period
4. `CycleLoaded` with INSUFFICIENT data - User has < 3 cycles (predictions unreliable)
5. `CycleLoaded` with REGULAR cycles - Normal predictions
6. `CycleLoaded` with IRREGULAR cycles - Show ranges instead of exact dates
7. `CycleError` - Something went wrong

**Files to modify:**
- `lib/src/core/screens/home/home.dart`

**Implementation:**
```dart
// Wrap the entire body in BlocBuilder<CycleCubit, CycleState>
BlocBuilder<CycleCubit, CycleState>(
  builder: (context, state) {
    if (state is CycleInitial || state is CycleLoading) {
      return _buildLoadingState();
    }
    if (state is CycleError) {
      return _buildErrorState(state.message);
    }
    if (state is CycleLoaded) {
      if (state.lastPeriodStart == null) {
        return _buildNoDataState();
      }
      if (state.cycleRegularity == CycleRegularity.insufficient) {
        return _buildInsufficientDataState(state);
      }
      return _buildNormalState(state);
    }
    return _buildLoadingState();
  },
)
```

---

### Step 2: Create "No Data" Welcome State

**Goal:** Guide new users to log their first period

**UI Components:**
- Welcome illustration/animation
- Title: "¡Bienvenida a CycleApp!"
- Subtitle: "Para comenzar, registra tu último período"
- Large "Registrar mi período" button
- Optional: "Mi período comenzó hoy" quick action

**File to create:**
- `lib/src/core/screens/home/components/no_data_welcome.dart`

**Behavior:**
- Tapping the button opens a date picker
- After selecting date, calls `CycleCubit.logPeriodStart(date)`
- Shows success feedback and transitions to normal view

---

### Step 3: Create "Insufficient Data" State

**Goal:** Encourage users to continue logging while showing basic predictions

**UI Components:**
- Show normal home view BUT with:
  - Info banner: "Registra 3+ ciclos para predicciones precisas"
  - Progress indicator: "1/3 ciclos registrados"
  - Predictions shown with "~" prefix (approximate)
  - Lower confidence indicator

**File to modify:**
- `lib/src/core/screens/home/components/graphic_period.dart`

**Display differences:**
- Show "~Marzo 12" instead of "Marzo 12"
- Add disclaimer text below prediction
- Different color/style for approximate predictions

---

### Step 4: Update Graphic Period for Regular vs Irregular Cycles

**Goal:** Show prediction ranges for irregular cycles

**For REGULAR cycles (CV < 10%):**
```
Próximo período:
Marzo 12
```

**For MILDLY IRREGULAR cycles (CV 10-20%):**
```
Próximo período:
~Marzo 10-14
```

**For IRREGULAR cycles (CV 20-40%):**
```
Próximo período:
Marzo 8-16
(Tu ciclo varía)
```

**For VERY IRREGULAR cycles (CV > 40%):**
```
Próximo período:
Marzo 5-20
(Ciclo muy variable)
```

**File to modify:**
- `lib/src/core/screens/home/components/graphic_period.dart`

**Implementation:**
```dart
String _getNextPeriodText(CycleLoaded state) {
  if (state.daysUntilNextPeriod <= 0) {
    return state.currentPhase == CyclePhase.menstruation
        ? 'Período en curso'
        : 'Tu período podría comenzar hoy';
  }

  switch (state.cycleRegularity) {
    case CycleRegularity.regular:
      return 'Próximo período:\n${_formatDate(state.expectedPeriodDate)}';

    case CycleRegularity.mildlyIrregular:
      final buffer = 3;
      return 'Próximo período:\n~${_formatDateRange(state, buffer)}';

    case CycleRegularity.irregular:
      final buffer = (state.cycleStandardDeviation * 1.5).round().clamp(4, 10);
      return 'Próximo período:\n${_formatDateRange(state, buffer)}\n(Tu ciclo varía)';

    case CycleRegularity.veryIrregular:
      final buffer = (state.cycleStandardDeviation * 2).round().clamp(7, 14);
      return 'Próximo período:\n${_formatDateRange(state, buffer)}\n(Ciclo muy variable)';

    case CycleRegularity.insufficient:
      return 'Próximo período:\n~${_formatDate(state.expectedPeriodDate)}\n(Estimación inicial)';
  }
}
```

---

### Step 5: Add Period Tracking Actions

**Goal:** Allow users to mark period start/end from home screen

**New UI Element:** Floating action button or contextual button

**When NOT in period:**
- Show "Comenzó mi período" button (pink/burgundy)
- Tapping opens confirmation: "¿Tu período comenzó hoy?" with Yes/Select date options

**When IN period:**
- Show "Terminó mi período" button
- Tapping opens confirmation: "¿Tu período terminó hoy?"

**File to modify:**
- `lib/src/core/screens/home/home.dart`

**Implementation:**
```dart
Widget _buildPeriodActionButton(CycleLoaded state) {
  final isInPeriod = state.currentPhase == CyclePhase.menstruation;

  return ElevatedButton.icon(
    onPressed: () => isInPeriod
        ? _showEndPeriodDialog(context, state)
        : _showStartPeriodDialog(context),
    icon: Icon(isInPeriod ? Icons.check_circle : Icons.water_drop),
    label: Text(isInPeriod ? 'Terminó mi período' : 'Comenzó mi período'),
    style: ElevatedButton.styleFrom(
      backgroundColor: isInPeriod ? kCustomGreen : kBurgundy,
    ),
  );
}
```

---

### Step 6: Connect "¿Cómo te sientes hoy?" Button

**Goal:** Navigate to follow-up/symptom logging

**Behavior:**
- Tap opens the FollowUp screen for today's date
- If already logged today, show "Editar registro de hoy"
- Show small indicator if today is already logged

**File to modify:**
- `lib/src/core/screens/home/home.dart`

**Implementation:**
```dart
ElevatedButton(
  onPressed: () {
    context.router.push(FollowUpRoute(date: DateTime.now()));
  },
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (state.hasLogForToday)
        Icon(Icons.check, color: kCustomGreen, size: 18),
      SizedBox(width: 8),
      Text(
        state.hasLogForToday
            ? 'Editar registro de hoy'
            : '¿Cómo te sientes hoy?',
      ),
    ],
  ),
)
```

---

### Step 7: Make Alert Banner Data-Driven

**Goal:** Show relevant alerts based on user's data

**Alert Types:**
1. **Unusual symptoms** - When user logs severe symptoms
2. **Period late** - When period is X days overdue
3. **Cycle length changed significantly** - When last cycle was very different
4. **Reminder to log** - When user hasn't logged in X days

**Logic:**
```dart
AlertType? _determineAlert(CycleLoaded state) {
  // Period significantly late (for regular cycles only)
  if (state.cycleRegularity == CycleRegularity.regular &&
      state.daysUntilNextPeriod < -7) {
    return AlertType.periodLate;
  }

  // Unusual cycle length
  if (state.cycles.length >= 2) {
    final lastCycle = state.cycles.first;
    if (lastCycle.cycleLength != null) {
      final diff = (lastCycle.cycleLength! - state.averageCycleLength).abs();
      if (diff > 7) {
        return AlertType.cycleLengthChanged;
      }
    }
  }

  // Check for severe symptoms in recent logs
  // ... check dailyLogs

  return null;
}
```

**Alerts to display:**
| Alert Type | Message | Action |
|------------|---------|--------|
| `periodLate` | "Tu período está retrasado X días" | "Registrar período" / "Más info" |
| `cycleLengthChanged` | "Tu último ciclo fue diferente" | "Ver detalles" |
| `severeSymptoms` | "Notamos síntomas intensos" | "Solicitar cita" |
| `reminderToLog` | "No has registrado en X días" | "Registrar ahora" |

---

### Step 8: Add Loading and Error States

**Goal:** Provide visual feedback during data operations

**Loading State:**
- Skeleton/shimmer effect for week view
- Skeleton for graphic
- Disabled buttons

**Error State:**
- Error message
- Retry button
- Option to continue offline

**File to create:**
- `lib/src/core/screens/home/components/home_skeleton.dart`

---

### Step 9: Update Week View Colors

**Goal:** Fix color logic and add visual indicators

**Current Issue:** Defaults to burgundy when no data

**Fix:**
```dart
Color _getDayColor(DateTime date, CycleState state) {
  // No data - show neutral gray
  if (state is! CycleLoaded || state.lastPeriodStart == null) {
    return kLightGrey;  // Neutral color instead of burgundy
  }

  // Calculate phase and return color
  // ... existing logic
}
```

**Add indicators:**
- Today's date has a border/ring
- Logged days have a small dot indicator
- Predicted period days have a dashed border (for future dates)

---

### Step 10: Add Pull-to-Refresh

**Goal:** Allow manual data refresh

**Implementation:**
```dart
RefreshIndicator(
  onRefresh: () async {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      await context.read<CycleCubit>().loadCycleData(authState.user.uid);
    }
  },
  child: ListView(
    // ... existing content
  ),
)
```

---

## Implementation Priority Order

| Priority | Step | Effort | Impact |
|----------|------|--------|--------|
| 1 | Step 1: Data State Handlers | 2h | HIGH - Foundation |
| 2 | Step 2: No Data Welcome | 3h | HIGH - New user experience |
| 3 | Step 5: Period Tracking Actions | 3h | HIGH - Core functionality |
| 4 | Step 6: Connect Feel Button | 1h | MEDIUM - Existing feature |
| 5 | Step 4: Regular/Irregular Display | 3h | HIGH - Accuracy |
| 6 | Step 9: Week View Colors Fix | 1h | MEDIUM - Visual bug |
| 7 | Step 3: Insufficient Data State | 2h | MEDIUM - User guidance |
| 8 | Step 8: Loading/Error States | 2h | MEDIUM - Polish |
| 9 | Step 7: Data-Driven Alerts | 3h | LOW - Enhancement |
| 10 | Step 10: Pull-to-Refresh | 0.5h | LOW - Convenience |

**Total Estimated Effort:** ~20 hours

---

## Files to Create/Modify

### New Files:
1. `lib/src/core/screens/home/components/no_data_welcome.dart`
2. `lib/src/core/screens/home/components/home_skeleton.dart`
3. `lib/src/core/screens/home/components/period_action_button.dart`
4. `lib/src/core/screens/home/components/cycle_alert_banner.dart`

### Modified Files:
1. `lib/src/core/screens/home/home.dart` - Main orchestration
2. `lib/src/core/screens/home/components/graphic_period.dart` - Regular/irregular display
3. `lib/src/core/screens/home/components/week_period_status.dart` - Color fixes
4. `lib/src/core/blocs/cycle_cubit/cycle_cubit.dart` - Add hasLogForToday check
5. `lib/src/core/blocs/cycle_cubit/cycle_state.dart` - Add computed properties if needed

---

## Testing Checklist

### Manual Testing Scenarios:

- [ ] New user (no periods logged) sees welcome screen
- [ ] User with 1 cycle sees predictions with "approximate" indicator
- [ ] User with 3+ regular cycles sees exact date predictions
- [ ] User with irregular cycles sees date ranges
- [ ] User can start a new period from home screen
- [ ] User can end current period from home screen
- [ ] "How do you feel" button opens follow-up for today
- [ ] Week view shows correct colors for each day
- [ ] Loading state shows skeleton
- [ ] Error state shows retry option
- [ ] Pull-to-refresh works
- [ ] Alerts show when appropriate

### Edge Cases:

- [ ] User at end of predicted period (period might start today)
- [ ] User with period ongoing for > 10 days (unusual)
- [ ] User hasn't logged in 30+ days
- [ ] User's cycle suddenly changed (was regular, now irregular)
- [ ] Offline mode shows cached data

---

## Visual Mockups Needed

1. **No Data Welcome Screen**
   - Illustration of the cycle graphic
   - Welcome text
   - CTA button

2. **Insufficient Data Banner**
   - Progress indicator (1/3, 2/3)
   - Informative text

3. **Period Action Button States**
   - "Start period" state
   - "End period" state
   - Confirmation dialogs

4. **Date Range Display** (for irregular cycles)
   - How to show "Marzo 8-16" elegantly in the circular graphic

---

## Notes

- All dates should use Spanish locale formatting
- Consider adding haptic feedback for period logging actions
- Consider adding confetti/celebration animation when logging period (gamification)
- The "solicita una cita" button could link to a health provider directory in the future
