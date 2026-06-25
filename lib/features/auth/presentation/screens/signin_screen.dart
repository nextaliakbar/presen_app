import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:presen_app/core/errors/custom_exceptions.dart';
import 'package:presen_app/core/router/app_route.dart';
import 'package:presen_app/core/utils/log_message.dart';
import 'package:presen_app/core/widgets/custom_button.dart';
import 'package:presen_app/core/widgets/custom_text_form_field.dart';
import 'package:presen_app/core/widgets/custom_toast.dart';
import 'package:presen_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:sizer/sizer.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  String? _validation({required String? value, required String? message}) {
    if (value == null || value.isEmpty) return message;
    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();

    final password = _passwordController.text.trim();

    await ref.read(authControllerProvider.notifier).login(email, password);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (prev, next) {
      next.when(
        data: (_) {
          CustomToast.showSuccess(context, 'Berhasil masuk');

          context.goNamed(AppRoute.attendanceScreen);
        },
        error: (e, st) {
          if (e is AccountNotFoundException) {
            CustomToast.showError(context, e.toString());
          } else {
            CustomToast.showError(context, 'Terjadi kesalahan');
          }

          LogMessage.log.e(e.toString(), error: e, stackTrace: st);
        },
        loading: () => LogMessage.log.i('Loading Sign In'),
      );
    });

    final authController = ref.watch(authControllerProvider);

    final isLoading = authController.isLoading;

    return SafeArea(
      top: false,
      bottom: true,
      right: false,
      left: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColor.gradientTop, AppColor.gradientBottom],
              stops: const [0.0, 0.4],
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 8.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: AppColor.primarySlate,
                          borderRadius: BorderRadius.circular(2.w),
                        ),
                        child: Icon(
                          Icons.assignment_ind_rounded,
                          color: Colors.white,
                          size: 7.5.w,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'PRESEN APP',
                        style: TextStyle(
                          fontSize: AppFontSize.large.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColor.primarySlate,
                          letterSpacing: 1.0,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Container(
                        height: 2.5.h,
                        width: 1,
                        color: AppColor.borderColor,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'MASUK',
                        style: TextStyle(
                          fontSize: AppFontSize.medium.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColor.actionTeal,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 4.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Text(
                      'Kelola kehadiran Anda dengan presisi dan profesionalisme di lingkungan kerja modern.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSize.medium.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),

                  SizedBox(height: 4.h),

                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4.w),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primarySlate.withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomTextFormField(
                            label: 'Email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            readyOnly: isLoading,
                            validator: (value) => _validation(
                              value: value,
                              message: 'Masukkan email',
                            ),
                            hintText: 'akbar@example.com',
                            prefixIcon: Icons.mail_outline_rounded,
                          ),

                          SizedBox(height: 2.5.h),

                          CustomTextFormField(
                            label: 'Password',
                            controller: _passwordController,
                            readyOnly: isLoading,
                            validator: (value) => _validation(
                              value: value,
                              message: 'Masukkan password',
                            ),
                            hintText: 'Password123#',
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.grey[500],
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),

                          SizedBox(height: 3.h),

                          CustomButton(
                            isLoading: isLoading,
                            backgroundColor: AppColor.primarySlate,
                            onPressed: _login,
                            text: 'Masuk',
                            icon: Icons.login_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 5.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Belum Punya Akun ? ',
                        style: TextStyle(
                          fontSize: AppFontSize.small.sp,
                          color: AppColor.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.goNamed(AppRoute.signupScreen),
                        child: Text(
                          'Daftar Disini',
                          style: TextStyle(
                            fontSize: AppFontSize.small.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColor.actionTeal,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 8.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
