import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/depedency_injection/dependency_injection.dart';
import 'package:cycleapp/src/core/router/router.gr.dart';
import 'package:cycleapp/src/core/screens/profile/components/custom_inputs.dart';
import 'package:cycleapp/src/core/screens/profile/components/custom_row_text.dart';
import 'package:cycleapp/src/core/screens/profile/components/footer_page.dart';
import 'package:cycleapp/src/core/screens/profile/components/profile_img.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/cycle_statistics.dart';
import 'package:cycleapp/src/core/widgets/custom_appbar.dart';
import 'package:cycleapp/src/data/repositories/user_repository.dart';
import 'package:cycleapp/src/features/auth/presentation/cubit/auth_cubit.dart';

@RoutePage()
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FocusNode _focusName = FocusNode();
  final FocusNode _focusEmail = FocusNode();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _isFocusName = false;
  bool _isFocusEmail = false;
  bool _hasChanges = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // Initialize with current user data
    final authState = context.read<AuthCubit>().state;
    String displayName = '';
    String email = '';

    if (authState is AuthAuthenticated) {
      displayName = authState.user.displayName ?? '';
      email = authState.user.email ?? '';
    }

    _nameController = TextEditingController(text: displayName);
    _emailController = TextEditingController(text: email);

    _nameController.addListener(_checkForChanges);

    _focusName.addListener(() {
      setState(() {
        _isFocusName = _focusName.hasFocus;
      });
    });

    _focusEmail.addListener(() {
      setState(() {
        _isFocusEmail = _focusEmail.hasFocus;
      });
    });
  }

  void _checkForChanges() {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      final originalName = authState.user.displayName ?? '';
      setState(() {
        _hasChanges = _nameController.text != originalName;
      });
    }
  }

  Future<void> _saveChanges() async {
    if (_isSaving || !_hasChanges) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        final userRepository = sl<IUserRepository>();

        // Update display name in Firebase Auth and Firestore
        await context.read<AuthCubit>().updateProfile(
              displayName: _nameController.text,
            );

        // Update in Firestore
        final currentUser = await userRepository.getUser(authState.user.uid);
        if (currentUser != null) {
          await userRepository.updateUser(
            currentUser.copyWith(displayName: _nameController.text),
          );
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Perfil actualizado'),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {
            _hasChanges = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar: ${e.toString()}'),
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

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás segura de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<AuthCubit>().signOut();
      if (mounted) {
        context.router.replaceAll([const SplashRoute()]);
      }
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_checkForChanges);
    _nameController.dispose();
    _emailController.dispose();
    _focusName.dispose();
    _focusEmail.dispose();
    super.dispose();
  }

  Widget _buildCycleStatisticsSection() {
    return BlocBuilder<CycleCubit, CycleState>(
      builder: (context, cycleState) {
        if (cycleState is! CycleLoaded) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w),
          child: Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(15.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.insights, color: kPink, size: 24.w),
                    SizedBox(width: 10.w),
                    Text(
                      'Estadísticas de tu ciclo',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: kCustomBlack,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                _buildStatRow(
                  'Regularidad',
                  getRegularityDescription(cycleState.cycleRegularity),
                  _getRegularityColor(cycleState.cycleRegularity),
                ),
                _buildStatRow(
                  'Duración promedio',
                  '${cycleState.averageCycleLength} días',
                  null,
                ),
                if (cycleState.cycles.length >= 2)
                  _buildStatRow(
                    'Rango',
                    '${cycleState.minCycleLength} - ${cycleState.maxCycleLength} días',
                    null,
                  ),
                if (cycleState.cycleStandardDeviation > 0)
                  _buildStatRow(
                    'Variación',
                    '±${cycleState.cycleStandardDeviation.toStringAsFixed(1)} días',
                    null,
                  ),
                _buildStatRow(
                  'Ciclos registrados',
                  '${cycleState.cycles.length}',
                  null,
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: kLightPink.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: kPink,
                        size: 18.w,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          getRegularityAdvice(cycleState.cycleRegularity),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: kCustomBlack,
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

  Widget _buildStatRow(String label, String value, Color? valueColor) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: kCustomGrey,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: valueColor ?? kCustomBlack,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRegularityColor(CycleRegularity regularity) {
    switch (regularity) {
      case CycleRegularity.regular:
        return Colors.green;
      case CycleRegularity.mildlyIrregular:
        return Colors.orange;
      case CycleRegularity.irregular:
        return Colors.deepOrange;
      case CycleRegularity.veryIrregular:
        return Colors.red;
      case CycleRegularity.insufficient:
        return kCustomGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: customAppBar(
              context,
              centerTitle: true,
              title: const Text('Perfil'),
              actions: [
                if (_hasChanges)
                  Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: TextButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      child: _isSaving
                          ? SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Guardar',
                              style: TextStyle(
                                color: kCustomPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(right: 25.0.w),
                    child: SvgPicture.asset(
                      'assets/images/svg/notifications.svg',
                    ),
                  ),
              ],
            ),
            body: Stack(
              children: [
                SvgPicture.asset(
                  alignment: Alignment.center,
                  width: double.infinity,
                  height: double.infinity,
                  'assets/images/svg/background.svg',
                  fit: BoxFit.cover,
                ),
                SafeArea(
                  child: ListView(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 60.h, bottom: 30.h),
                        child: SvgPicture.asset(
                          'assets/images/svg/logo.svg',
                          width: 171.w,
                        ),
                      ),
                      ProfileImg(
                        photoUrl: authState is AuthAuthenticated
                            ? authState.user.photoURL
                            : null,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 50.w, vertical: 30.h),
                        child: Column(
                          children: [
                            CustomInputsProfile(
                              title: 'Nombre completo',
                              controller: _nameController,
                              svgRoute: 'assets/images/svg/person.svg',
                              hasFocus: _isFocusName,
                              focusNode: _focusName,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 20.0),
                              child: CustomInputsProfile(
                                title: 'Correo electrónico',
                                controller: _emailController,
                                svgRoute: 'assets/images/svg/message.svg',
                                hasFocus: _isFocusEmail,
                                focusNode: _focusEmail,
                                enabled: false, // Email is read-only
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Cycle Statistics Section
                      _buildCycleStatisticsSection(),
                      SizedBox(height: 20.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 80.w),
                        child: Column(
                          children: [
                            CustomRowText(text: 'Soporte'),
                            const SizedBox(height: 10),
                            CustomRowText(text: 'Legal'),
                            const SizedBox(height: 20),
                            GestureDetector(
                              onTap: _handleLogout,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.logout,
                                    color: Colors.red,
                                    size: 20.w,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Cerrar sesión',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      FooterPage()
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
}
