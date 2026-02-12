import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/cycle_calculator.dart';

class PeriodActionButton extends StatelessWidget {
  final CycleLoaded state;

  const PeriodActionButton({
    super.key,
    required this.state,
  });

  bool get _isInPeriod => state.currentPhase == CyclePhase.menstruation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _isInPeriod
            ? _showEndPeriodDialog(context)
            : _showStartPeriodDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isInPeriod ? kCustomGreen : kBurgundy,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isInPeriod ? Icons.check_circle_outline : Icons.water_drop,
              color: kWhiteColor,
              size: 22.w,
            ),
            SizedBox(width: 10.w),
            Text(
              _isInPeriod ? 'Terminó mi período' : 'Comenzó mi período',
              style: theme.textTheme.titleSmall?.copyWith(
                color: kWhiteColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStartPeriodDialog(BuildContext context) async {
    final result = await showDialog<DateTime?>(
      context: context,
      builder: (ctx) => _PeriodStartDialog(),
    );

    if (result != null && context.mounted) {
      await context.read<CycleCubit>().logPeriodStart(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Período registrado'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showEndPeriodDialog(BuildContext context) async {
    final result = await showDialog<DateTime?>(
      context: context,
      builder: (ctx) => _PeriodEndDialog(
        periodStartDate: state.lastPeriodStart!,
      ),
    );

    if (result != null && context.mounted) {
      await context.read<CycleCubit>().logPeriodEnd(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fin de período registrado'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class _PeriodStartDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return AlertDialog(
      title: const Text('¿Comenzó tu período?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Selecciona cuándo comenzó:'),
          SizedBox(height: 20.h),
          // Today option
          _DialogOption(
            icon: Icons.today,
            label: 'Hoy',
            sublabel: _formatDate(now),
            onTap: () => Navigator.of(context).pop(now),
          ),
          SizedBox(height: 12.h),
          // Yesterday option
          _DialogOption(
            icon: Icons.history,
            label: 'Ayer',
            sublabel: _formatDate(now.subtract(const Duration(days: 1))),
            onTap: () => Navigator.of(context).pop(
              now.subtract(const Duration(days: 1)),
            ),
          ),
          SizedBox(height: 12.h),
          // Select date option
          _DialogOption(
            icon: Icons.calendar_month,
            label: 'Otra fecha',
            sublabel: 'Seleccionar del calendario',
            onTap: () => _selectDate(context, now),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancelar',
            style: TextStyle(color: kCustomGrey),
          ),
        ),
      ],
    );
  }

  void _selectDate(BuildContext context, DateTime now) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now,
      helpText: '¿Cuándo comenzó tu período?',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: kBurgundy,
              onPrimary: kWhiteColor,
              surface: kWhiteColor,
              onSurface: kCustomBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && context.mounted) {
      Navigator.of(context).pop(selectedDate);
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _PeriodEndDialog extends StatelessWidget {
  final DateTime periodStartDate;

  const _PeriodEndDialog({required this.periodStartDate});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return AlertDialog(
      title: const Text('¿Terminó tu período?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tu período comenzó el ${_formatDate(periodStartDate)}',
            style: TextStyle(color: kCustomGrey, fontSize: 12.sp),
          ),
          SizedBox(height: 20.h),
          // Today option
          _DialogOption(
            icon: Icons.today,
            label: 'Terminó hoy',
            sublabel: _formatDate(now),
            onTap: () => Navigator.of(context).pop(now),
          ),
          SizedBox(height: 12.h),
          // Yesterday option
          _DialogOption(
            icon: Icons.history,
            label: 'Terminó ayer',
            sublabel: _formatDate(now.subtract(const Duration(days: 1))),
            onTap: () => Navigator.of(context).pop(
              now.subtract(const Duration(days: 1)),
            ),
          ),
          SizedBox(height: 12.h),
          // Select date option
          _DialogOption(
            icon: Icons.calendar_month,
            label: 'Otra fecha',
            sublabel: 'Seleccionar del calendario',
            onTap: () => _selectDate(context, now),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancelar',
            style: TextStyle(color: kCustomGrey),
          ),
        ),
      ],
    );
  }

  void _selectDate(BuildContext context, DateTime now) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: periodStartDate,
      lastDate: now,
      helpText: '¿Cuándo terminó tu período?',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: kBurgundy,
              onPrimary: kWhiteColor,
              surface: kWhiteColor,
              onSurface: kCustomBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && context.mounted) {
      Navigator.of(context).pop(selectedDate);
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _DialogOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final VoidCallback onTap;

  const _DialogOption({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: kLightPink.withValues(alpha: 0.3),
          border: Border.all(color: kPink.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(icon, color: kBurgundy, size: 24.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                      color: kCustomBlack,
                    ),
                  ),
                  Text(
                    sublabel,
                    style: TextStyle(
                      color: kCustomGrey,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: kCustomGrey),
          ],
        ),
      ),
    );
  }
}
