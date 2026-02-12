import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/router/router.gr.dart';
import 'package:cycleapp/src/core/screens/home/components/graphic_period.dart';
import 'package:cycleapp/src/core/screens/home/components/no_data_welcome.dart';
import 'package:cycleapp/src/core/screens/home/components/period_action_button.dart';
import 'package:cycleapp/src/core/screens/home/components/week_period_status.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/widgets/custom_appbar.dart';
import 'package:cycleapp/src/features/auth/presentation/cubit/auth_cubit.dart';

@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: customAppBar(
        context,
        elevation: 0,
        appBarColor: theme.scaffoldBackgroundColor,
        centerTitle: true,
        title: const Text('Tu ciclo actual'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 25.0.w),
            child: SvgPicture.asset(
              'assets/images/svg/notifications.svg',
            ),
          ),
        ],
      ),
      body: BlocBuilder<CycleCubit, CycleState>(
        builder: (context, state) {
          // Loading state
          if (state is CycleInitial || state is CycleLoading) {
            return _buildLoadingState(context);
          }

          // Error state
          if (state is CycleError) {
            return _buildErrorState(context, state.message);
          }

          // Loaded state
          if (state is CycleLoaded) {
            // No data - new user
            if (state.lastPeriodStart == null && state.cycles.isEmpty) {
              return const NoDataWelcome();
            }

            // Has data - show normal view
            return _buildNormalState(context, state);
          }

          return _buildLoadingState(context);
        },
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: kPink,
          ),
          SizedBox(height: 20.h),
          Text(
            'Cargando tu ciclo...',
            style: TextStyle(
              color: kCustomGrey,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60.w,
              color: kCustomRed,
            ),
            SizedBox(height: 20.h),
            Text(
              'Algo salió mal',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: kCustomBlack,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              message,
              style: TextStyle(
                color: kCustomGrey,
                fontSize: 14.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30.h),
            ElevatedButton(
              onPressed: () => _retryLoading(context),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNormalState(BuildContext context, CycleLoaded state) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => _retryLoading(context),
      color: kPink,
      child: ListView(
        children: [
          SizedBox(height: 30.h),

          // Insufficient data banner
          if (state.cycleRegularity == CycleRegularity.insufficient)
            _buildInsufficientDataBanner(context, state),

          // Week view
          const WeekPeriodStatus(),

          // Cycle graphic
          Padding(
            padding: EdgeInsets.only(top: 40.0.h, bottom: 30.h),
            child: const GraphicPeriod(),
          ),

          // Action buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w),
            child: Column(
              children: [
                // Period action button
                PeriodActionButton(state: state),
                SizedBox(height: 20.h),

                // How do you feel button
                _buildFeelButton(context, state, theme),
                SizedBox(height: 20.h),

                // Contextual alert (if any)
                _buildContextualAlert(context, state, theme),

                SizedBox(height: 100.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsufficientDataBanner(BuildContext context, CycleLoaded state) {
    final cycleCount = state.cycles.length;
    final remaining = 3 - cycleCount;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: kLightPink,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: kPink.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            // Progress indicator
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 40.w,
                  height: 40.w,
                  child: CircularProgressIndicator(
                    value: cycleCount / 3,
                    backgroundColor: kPink.withValues(alpha: 0.2),
                    color: kPink,
                    strokeWidth: 4,
                  ),
                ),
                Text(
                  '$cycleCount/3',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: kCustomPurple,
                  ),
                ),
              ],
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mejorando predicciones',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.sp,
                      color: kCustomPurple,
                    ),
                  ),
                  Text(
                    'Registra $remaining ciclo${remaining > 1 ? 's' : ''} más para predicciones precisas',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: kCustomGrey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeelButton(BuildContext context, CycleLoaded state, ThemeData theme) {
    // Check if user has logged today
    final today = DateTime.now();
    final hasLogToday = state.dailyLogs.any((log) =>
        log.date.year == today.year &&
        log.date.month == today.month &&
        log.date.day == today.day);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // Navigate to follow-up screen
          // TODO: Pass selected date when FollowUpRoute supports it
          context.router.push(const FollowUpRoute());
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: kPink,
          padding: EdgeInsets.symmetric(vertical: 14.h),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasLogToday) ...[
              Icon(Icons.check_circle, color: kWhiteColor, size: 20.w),
              SizedBox(width: 8.w),
            ],
            Text(
              hasLogToday ? 'Editar registro de hoy' : '¿Cómo te sientes hoy?',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextualAlert(BuildContext context, CycleLoaded state, ThemeData theme) {
    final alertData = _determineAlert(state);
    if (alertData == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: alertData.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: alertData.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alertData.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                    color: kCustomPurple,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  alertData.subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: kCustomGrey,
                  ),
                ),
              ],
            ),
          ),
          if (alertData.icon != null)
            Icon(alertData.icon, color: alertData.color, size: 32.w),
        ],
      ),
    );
  }

  _AlertData? _determineAlert(CycleLoaded state) {
    // Period is late (only for regular cycles)
    if (state.cycleRegularity == CycleRegularity.regular &&
        state.daysUntilNextPeriod < -5) {
      final daysLate = state.daysUntilNextPeriod.abs();
      return _AlertData(
        title: 'Tu período está retrasado',
        subtitle: '$daysLate días después de lo esperado',
        color: kMustard,
        icon: Icons.schedule,
      );
    }

    // Cycle length changed significantly
    if (state.cycles.length >= 2) {
      final lastCycle = state.cycles.first;
      if (lastCycle.cycleLength != null) {
        final diff = (lastCycle.cycleLength! - state.averageCycleLength).abs();
        if (diff > 7) {
          return _AlertData(
            title: 'Tu último ciclo fue diferente',
            subtitle: 'Duró ${lastCycle.cycleLength} días (promedio: ${state.averageCycleLength})',
            color: kBlue,
            icon: Icons.insights,
          );
        }
      }
    }

    // Very irregular cycle warning
    if (state.cycleRegularity == CycleRegularity.veryIrregular) {
      return _AlertData(
        title: 'Ciclo muy variable',
        subtitle: 'Considera consultar a un profesional si tienes dudas',
        color: kPink,
        icon: Icons.favorite_outline,
      );
    }

    return null;
  }

  Future<void> _retryLoading(BuildContext context) async {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      await context.read<CycleCubit>().loadCycleData(authState.user.uid);
    }
  }
}

class _AlertData {
  final String title;
  final String subtitle;
  final Color color;
  final IconData? icon;

  _AlertData({
    required this.title,
    required this.subtitle,
    required this.color,
    this.icon,
  });
}
