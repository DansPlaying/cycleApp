import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/features/auth/presentation/cubit/auth_cubit.dart';

@RoutePage()
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleResetPassword() {
    if (_formKey.currentState!.validate()) {
      context
          .read<AuthCubit>()
          .sendPasswordResetEmail(_emailController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
          context.read<AuthCubit>().clearError();
        } else if (state is AuthPasswordResetSent) {
          setState(() {
            _emailSent = true;
          });
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: kCustomPurple),
              onPressed: () => context.router.maybePop(),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: _emailSent ? _buildSuccessView(theme) : _buildFormView(theme, isLoading),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormView(ThemeData theme, bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 40.h),
          SvgPicture.asset(
            'assets/images/svg/logo.svg',
            width: 120.w,
          ),
          SizedBox(height: 40.h),
          Text(
            'Recuperar contraseña',
            style: theme.textTheme.headlineLarge,
          ),
          SizedBox(height: 15.h),
          Text(
            'Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña',
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 40.h),
          TextFormField(
            controller: _emailController,
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
                borderSide: BorderSide(color: kCustomGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15.r),
                borderSide: BorderSide(color: kPink, width: 2),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor ingresa tu correo';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Ingresa un correo válido';
              }
              return null;
            },
          ),
          SizedBox(height: 30.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : _handleResetPassword,
              child: isLoading
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(
                        color: kWhiteColor,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Enviar enlace'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 60.h),
        Icon(
          Icons.mark_email_read_outlined,
          size: 100.w,
          color: kPink,
        ),
        SizedBox(height: 30.h),
        Text(
          '¡Correo enviado!',
          style: theme.textTheme.headlineLarge,
        ),
        SizedBox(height: 15.h),
        Text(
          'Hemos enviado un enlace de recuperación a:',
          style: theme.textTheme.labelMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 10.h),
        Text(
          _emailController.text,
          style: theme.textTheme.titleMedium?.copyWith(
            color: kPink,
          ),
        ),
        SizedBox(height: 15.h),
        Text(
          'Revisa tu bandeja de entrada y sigue las instrucciones para restablecer tu contraseña.',
          style: theme.textTheme.labelMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 40.h),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => context.router.maybePop(),
            child: const Text('Volver al inicio'),
          ),
        ),
        SizedBox(height: 15.h),
        TextButton(
          onPressed: () {
            setState(() {
              _emailSent = false;
            });
          },
          child: Text(
            '¿No recibiste el correo? Reenviar',
            style: theme.textTheme.labelMedium?.copyWith(
              color: kPink,
            ),
          ),
        ),
      ],
    );
  }
}
