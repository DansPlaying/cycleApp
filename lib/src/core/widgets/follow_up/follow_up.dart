import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/depedency_injection/dependency_injection.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/get_current_week.dart';
import 'package:cycleapp/src/core/widgets/follow_up/cubit/follow_up_cubit.dart';
import 'package:cycleapp/src/core/widgets/follow_up/widgets/follow_up_form.dart';
import 'package:cycleapp/src/data/repositories/daily_log_repository.dart';
import 'package:cycleapp/src/features/auth/presentation/cubit/auth_cubit.dart';

class FollowUp extends StatelessWidget {
  const FollowUp({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    String day = getDay(date);
    final theme = Theme.of(context);

    return BlocProvider<FollowUpCubit>(
      create: (_) => FollowUpCubit(),
      child: Builder(
        builder: (context) {
          return Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 30.0, top: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 20.0),
                      child: GestureDetector(
                        onTap: () async => await context.router.maybePop(true),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Icon(
                            Icons.close,
                            color: kCustomPurple,
                            size: 30.w,
                          ),
                        ),
                      ),
                    ),
                    RichText(
                      textAlign: TextAlign.start,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Seguimiento día\n',
                            style: theme.textTheme.titleLarge!.copyWith(
                              color: kCustomPurple,
                            ),
                          ),
                          TextSpan(
                            text: day,
                            style: theme.textTheme.titleLarge!.copyWith(
                              fontWeight: FontWeight.bold,
                              color: kCustomPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Expanded(
                      child: FollowUpForm(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _SaveButton(date: date),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SaveButton extends StatefulWidget {
  final DateTime date;

  const _SaveButton({required this.date});

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  bool _isSaving = false;

  Future<void> _handleSave() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      // Get auth state to get user ID
      final authState = context.read<AuthCubit>().state;
      if (authState is! AuthAuthenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Debes iniciar sesión para guardar'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final userId = authState.user.uid;

      // Get follow-up cubit state and convert to DailyLogModel
      final followUpCubit = context.read<FollowUpCubit>();
      final dailyLog = followUpCubit.toDailyLogModel(
        userId: userId,
        date: widget.date,
      );

      // Save to Firestore
      final repository = sl<IDailyLogRepository>();
      await repository.saveLog(dailyLog);

      // Also check if this indicates period start/end
      if (dailyLog.hasPeriodData) {
        final cycleCubit = context.read<CycleCubit>();
        // If it's a period day and no current cycle, start a new one
        final cycleState = cycleCubit.state;
        if (cycleState is CycleLoaded) {
          final isNewPeriodStart = cycleState.currentCycle == null ||
              widget.date.difference(cycleState.currentCycle!.periodStartDate).inDays > 10;

          if (isNewPeriodStart) {
            await cycleCubit.logPeriodStart(widget.date);
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Guardado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        await context.router.maybePop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ElevatedButton(
      onPressed: _isSaving ? null : _handleSave,
      child: _isSaving
          ? SizedBox(
              width: 20.w,
              height: 20.w,
              child: const CircularProgressIndicator(
                color: kWhiteColor,
                strokeWidth: 2,
              ),
            )
          : Text(
              'Guardar',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
    );
  }
}
