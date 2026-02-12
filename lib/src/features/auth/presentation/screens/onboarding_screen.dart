import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/router/router.gr.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/data/models/user_model.dart';
import 'package:cycleapp/src/features/auth/presentation/cubit/auth_cubit.dart';

@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Onboarding data
  DateTime? _lastPeriodDate;
  int _cycleLength = 28;
  int _periodLength = 5;
  TrackingGoal _trackingGoal = TrackingGoal.health;
  bool _isIrregularCycle = false;
  bool _periodReminder = true;
  bool _fertileWindowReminder = true;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 6) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeOnboarding() {
    if (_lastPeriodDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona la fecha de tu último período'),
          backgroundColor: Colors.red,
        ),
      );
      _pageController.jumpToPage(1);
      return;
    }

    context.read<AuthCubit>().completeOnboarding(
          lastPeriodDate: _lastPeriodDate!,
          cycleLength: _cycleLength,
          periodLength: _periodLength,
          trackingGoal: _trackingGoal,
          notificationPreferences: NotificationPreferences(
            periodReminder: _periodReminder,
            fertileWindowReminder: _fertileWindowReminder,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'Reintentar',
                textColor: Colors.white,
                onPressed: () => _completeOnboarding(),
              ),
            ),
          );
          // Don't auto-clear - let the user retry manually
        } else if (state is AuthAuthenticated && !state.requiresOnboarding) {
          // Load cycle data for the authenticated user
          context.read<CycleCubit>().loadCycleData(state.user.uid);
          context.router.replace(const MainRoute());
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // Progress indicator
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    children: List.generate(7, (index) {
                      return Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 2.w),
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: index <= _currentPage ? kPink : kLightGrey,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                // Page content
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                    children: [
                      _buildWelcomePage(),
                      _buildLastPeriodPage(),
                      _buildCycleLengthPage(),
                      _buildPeriodLengthPage(),
                      _buildTrackingGoalPage(),
                      _buildCycleRegularityPage(),
                      _buildNotificationsPage(),
                    ],
                  ),
                ),
                // Navigation buttons
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    children: [
                      if (_currentPage > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isLoading ? null : _previousPage,
                            style: OutlinedButton.styleFrom(
                              minimumSize: Size(0, 55.h),
                              side: const BorderSide(color: kPink),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15.r),
                              ),
                            ),
                            child: Text(
                              'Anterior',
                              style: TextStyle(color: kPink),
                            ),
                          ),
                        ),
                      if (_currentPage > 0) SizedBox(width: 15.w),
                      Expanded(
                        flex: _currentPage == 0 ? 1 : 1,
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : _currentPage < 6
                                  ? _nextPage
                                  : _completeOnboarding,
                          child: isLoading
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: const CircularProgressIndicator(
                                    color: kWhiteColor,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _currentPage < 6 ? 'Siguiente' : 'Comenzar',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomePage() {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/images/svg/logo.svg',
            width: 150.w,
          ),
          SizedBox(height: 40.h),
          Text(
            '¡Bienvenida a CycleApp!',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          Text(
            'Tu compañera para entender y cuidar tu ciclo menstrual. Vamos a personalizar tu experiencia.',
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: 16.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLastPeriodPage() {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Text(
            '¿Cuándo fue tu último período?',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          Text(
            'Selecciona el primer día de tu último período menstrual',
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 30.h),
          Expanded(
            child: Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: kPink,
                  onPrimary: kWhiteColor,
                  surface: kWhiteColor,
                  onSurface: kCustomBlack,
                ),
              ),
              child: CalendarDatePicker(
                initialDate: _lastPeriodDate ?? DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 90)),
                lastDate: DateTime.now(),
                onDateChanged: (date) {
                  setState(() {
                    _lastPeriodDate = date;
                  });
                },
              ),
            ),
          ),
          if (_lastPeriodDate != null)
            Container(
              padding: EdgeInsets.all(15.w),
              decoration: BoxDecoration(
                color: kLightPink,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: kPink),
                  SizedBox(width: 10.w),
                  Text(
                    'Seleccionado: ${_lastPeriodDate!.day}/${_lastPeriodDate!.month}/${_lastPeriodDate!.year}',
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCycleLengthPage() {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Text(
            '¿Cuánto dura tu ciclo?',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          Text(
            'El ciclo se cuenta desde el primer día de tu período hasta el día anterior al siguiente',
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 60.h),
          Text(
            '$_cycleLength días',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontSize: 48.sp,
              color: kPink,
            ),
          ),
          SizedBox(height: 40.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _cycleLength > 21
                    ? () => setState(() => _cycleLength--)
                    : null,
                icon: Icon(
                  Icons.remove_circle_outline,
                  size: 48.w,
                  color: _cycleLength > 21 ? kPink : kDisabledColor,
                ),
              ),
              SizedBox(width: 40.w),
              IconButton(
                onPressed: _cycleLength < 45
                    ? () => setState(() => _cycleLength++)
                    : null,
                icon: Icon(
                  Icons.add_circle_outline,
                  size: 48.w,
                  color: _cycleLength < 45 ? kPink : kDisabledColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(
            'El promedio es de 28 días',
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodLengthPage() {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Text(
            '¿Cuánto dura tu período?',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          Text(
            'Los días que normalmente dura tu sangrado menstrual',
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 60.h),
          Text(
            '$_periodLength días',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontSize: 48.sp,
              color: kBurgundy,
            ),
          ),
          SizedBox(height: 40.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _periodLength > 2
                    ? () => setState(() => _periodLength--)
                    : null,
                icon: Icon(
                  Icons.remove_circle_outline,
                  size: 48.w,
                  color: _periodLength > 2 ? kBurgundy : kDisabledColor,
                ),
              ),
              SizedBox(width: 40.w),
              IconButton(
                onPressed: _periodLength < 10
                    ? () => setState(() => _periodLength++)
                    : null,
                icon: Icon(
                  Icons.add_circle_outline,
                  size: 48.w,
                  color: _periodLength < 10 ? kBurgundy : kDisabledColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Text(
            'El promedio es de 5 días',
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingGoalPage() {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Text(
            '¿Cuál es tu objetivo?',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          Text(
            'Esto nos ayuda a personalizar tu experiencia',
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 40.h),
          _buildGoalOption(
            TrackingGoal.health,
            'Salud general',
            'Quiero entender mejor mi ciclo',
            Icons.favorite_outline,
          ),
          SizedBox(height: 15.h),
          _buildGoalOption(
            TrackingGoal.pregnancy,
            'Buscar embarazo',
            'Quiero identificar mis días fértiles',
            Icons.child_care_outlined,
          ),
          SizedBox(height: 15.h),
          _buildGoalOption(
            TrackingGoal.avoidPregnancy,
            'Evitar embarazo',
            'Quiero conocer mis días de menor fertilidad',
            Icons.shield_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildGoalOption(
    TrackingGoal goal,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = _trackingGoal == goal;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => setState(() => _trackingGoal = goal),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: isSelected ? kLightPink : kWhiteColor,
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: isSelected ? kPink : kLightGrey,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32.w,
              color: isSelected ? kPink : kCustomGrey,
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isSelected ? kPink : kCustomBlack,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: kPink),
          ],
        ),
      ),
    );
  }

  Widget _buildCycleRegularityPage() {
    final theme = Theme.of(context);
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
            'Esto nos ayuda a hacer predicciones más precisas para ti',
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 40.h),
          _buildRegularityOption(
            false,
            'Regular',
            'Mi período llega más o menos en la misma fecha cada mes (±3 días)',
            Icons.check_circle_outline,
          ),
          SizedBox(height: 15.h),
          _buildRegularityOption(
            true,
            'Irregular',
            'Mi período varía bastante de mes a mes (más de 7 días de diferencia)',
            Icons.shuffle,
          ),
          const Spacer(),
          if (_isIrregularCycle)
            Container(
              padding: EdgeInsets.all(15.w),
              decoration: BoxDecoration(
                color: kLightPink.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: kPink, size: 24.w),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      'No te preocupes, la app se adaptará a tu ciclo único. Las predicciones mejorarán con cada período que registres.',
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

  Widget _buildRegularityOption(
    bool isIrregular,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = _isIrregularCycle == isIrregular;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => setState(() => _isIrregularCycle = isIrregular),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: isSelected ? kLightPink : kWhiteColor,
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: isSelected ? kPink : kLightGrey,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32.w,
              color: isSelected ? kPink : kCustomGrey,
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isSelected ? kPink : kCustomBlack,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: kPink),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsPage() {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Text(
            'Notificaciones',
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          Text(
            '¿Qué recordatorios te gustaría recibir?',
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 40.h),
          _buildNotificationOption(
            'Recordatorio de período',
            'Te avisamos 2 días antes de tu próximo período',
            Icons.calendar_today_outlined,
            _periodReminder,
            (value) => setState(() => _periodReminder = value),
          ),
          SizedBox(height: 15.h),
          _buildNotificationOption(
            'Ventana fértil',
            'Te avisamos cuando inicie tu ventana fértil',
            Icons.spa_outlined,
            _fertileWindowReminder,
            (value) => setState(() => _fertileWindowReminder = value),
          ),
          const Spacer(),
          Container(
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(
              color: kLightPink.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: kPink, size: 24.w),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'Puedes cambiar estas preferencias en cualquier momento desde tu perfil',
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

  Widget _buildNotificationOption(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: kLightGrey),
      ),
      child: Row(
        children: [
          Icon(icon, size: 28.w, color: kPink),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: kPink,
          ),
        ],
      ),
    );
  }
}
