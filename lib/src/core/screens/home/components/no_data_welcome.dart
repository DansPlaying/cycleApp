import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/theme/light.dart';

class NoDataWelcome extends StatelessWidget {
  const NoDataWelcome({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 40.h),
          // Illustration - cycle graphic placeholder
          Container(
            width: 200.w,
            height: 200.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kLightPink.withValues(alpha: 0.3),
              border: Border.all(
                color: kPink.withValues(alpha: 0.5),
                width: 3,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.favorite_outline,
                size: 80.w,
                color: kPink,
              ),
            ),
          ),
          SizedBox(height: 40.h),
          Text(
            '¡Bienvenida a CycleApp!',
            style: theme.textTheme.headlineLarge?.copyWith(
              color: kBurgundy,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text(
            'Para comenzar a hacer seguimiento de tu ciclo, registra la fecha de tu último período.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: kCustomGrey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 40.h),
          // Main CTA button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showDatePicker(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: kBurgundy,
                padding: EdgeInsets.symmetric(vertical: 16.h),
              ),
              child: Text(
                'Registrar mi período',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: kWhiteColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          // Quick action
          TextButton(
            onPressed: () => _logPeriodToday(context),
            child: Text(
              'Mi período comenzó hoy',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: kPink,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          SizedBox(height: 30.h),
          // Info card
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: kLightPink.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: kPink,
                  size: 24.w,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Cuantos más ciclos registres, más precisas serán las predicciones. Recomendamos registrar al menos 3 ciclos.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: kCustomBlack,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDatePicker(BuildContext context) async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 90)),
      lastDate: now,
      helpText: '¿Cuándo comenzó tu último período?',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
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
      _confirmAndLogPeriod(context, selectedDate);
    }
  }

  void _logPeriodToday(BuildContext context) {
    _confirmAndLogPeriod(context, DateTime.now());
  }

  void _confirmAndLogPeriod(BuildContext context, DateTime date) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar registro'),
        content: Text(
          '¿Tu período comenzó el ${_formatDate(date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancelar',
              style: TextStyle(color: kCustomGrey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: kBurgundy,
            ),
            child: Text(
              'Confirmar',
              style: TextStyle(color: kWhiteColor),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<CycleCubit>().logPeriodStart(date);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('¡Período registrado exitosamente!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return '${date.day} de ${months[date.month - 1]}';
  }
}
