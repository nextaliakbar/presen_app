import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:presen_app/core/enums/gender.dart';
import 'package:presen_app/core/errors/custom_exceptions.dart';
import 'package:presen_app/core/router/app_route.dart';
import 'package:presen_app/core/utils/log_message.dart';
import 'package:presen_app/core/widgets/custom_button.dart';
import 'package:presen_app/core/widgets/custom_text_form_field.dart';
import 'package:presen_app/core/widgets/custom_toast.dart';
import 'package:presen_app/features/auth/domain/entities/auth.dart';
import 'package:presen_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:sizer/sizer.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;

  bool _obscureConfirmPassword = true;

  Gender _selectedGender = Gender.male;

  String? _validation({
    required String? value,
    required String? message,
    bool isEmail = false,
    bool isPassword = false,
    bool isPasswordConfirm = false,
  }) {
    if (value == null || value.isEmpty) return message;

    final _emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (isEmail && !_emailRegex.hasMatch(value)) return 'Email tidak valid';

    if (isPassword && value.length < 8)
      return 'Password minimal harus 8 karakter';

    final passwordRegExp = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&#])[A-Za-z\d@$!%*?&#]{8,}$',
    );

    if (isPassword && !passwordRegExp.hasMatch(value))
      return 'Gunakan kombinasi huruf besar, kecil, angka, dan simbol';

    if (isPasswordConfirm && value != _passwordController.text.trim())
      return 'Konfirmasi password tidak sesuai';

    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final user = RegisterUser(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      gender: _selectedGender,
    );

    await ref.read(authControllerProvider.notifier).register(user);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (prev, next) {
      next.when(
        data: (_) {
          CustomToast.showSuccess(context, 'Berhasil daftar');

          context.goNamed(AppRoute.attendanceScreen);
        },
        error: (e, st) {
          if (e is EmailExistsException) {
            CustomToast.showError(context, e.toString());
          } else {
            CustomToast.showError(context, 'Terjadi kesalahan');
          }

          LogMessage.log.e(e.toString(), error: e, stackTrace: st);
        },
        loading: () => LogMessage.log.i('Loading Sign Up'),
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
                        'DAFTAR',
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
                            label: 'Nama',
                            isRequired: true,
                            controller: _nameController,
                            readyOnly: isLoading,
                            validator: (value) => _validation(
                              value: value,
                              message: 'Nama belum diisi',
                            ),
                            hintText: 'John Doe',
                            prefixIcon: Icons.person_outline_rounded,
                          ),

                          SizedBox(height: 2.5.h),

                          CustomTextFormField(
                            label: 'Email',
                            isRequired: true,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            readyOnly: isLoading,
                            validator: (value) => _validation(
                              value: value,
                              message: 'Email belum diisi',
                              isEmail: true,
                            ),
                            hintText: '@email.com',
                            prefixIcon: Icons.mail_outline_rounded,
                          ),

                          SizedBox(height: 2.5.h),

                          CustomTextFormField(
                            label: 'Password',
                            isRequired: true,
                            controller: _passwordController,
                            readyOnly: isLoading,
                            validator: (value) => _validation(
                              value: value,
                              message: 'Password belum diisi',
                              isPassword: true,
                            ),
                            hintText: '********',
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

                          SizedBox(height: 2.5.h),

                          CustomTextFormField(
                            label: 'Konfirmasi Password',
                            isRequired: true,
                            controller: _confirmPasswordController,
                            readyOnly: isLoading,
                            validator: (value) => _validation(
                              value: value,
                              message: 'Konfirmasi password belum diisi',
                              isPasswordConfirm: true,
                            ),
                            hintText: '********',
                            prefixIcon: Icons.lock_reset_rounded,
                            obscureText: _obscureConfirmPassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.grey[500],
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),
                          ),

                          SizedBox(height: 2.5.h),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Gender',
                                    style: TextStyle(
                                      fontSize: AppFontSize.medium.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.primarySlate,
                                    ),
                                  ),
                                  Text(
                                    ' *',
                                    style: TextStyle(
                                      fontSize: AppFontSize.small.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.5.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildGenderTile(
                                      label: 'Laki-Laki',
                                      icon: Icons.male_rounded,
                                      isSelected:
                                          _selectedGender == Gender.male,
                                      onTap: () {
                                        setState(
                                          () => _selectedGender = Gender.male,
                                        );
                                      },
                                    ),
                                  ),

                                  SizedBox(width: 4.w),

                                  Expanded(
                                    child: _buildGenderTile(
                                      label: 'Perempuan',
                                      icon: Icons.female_rounded,
                                      isSelected:
                                          _selectedGender == Gender.female,
                                      onTap: () {
                                        setState(
                                          () => _selectedGender = Gender.female,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          SizedBox(height: 3.h),

                          CustomButton(
                            isLoading: isLoading,
                            backgroundColor: AppColor.primarySlate,
                            onPressed: _register,
                            text: 'Daftar',
                            icon: Icons.arrow_forward_rounded,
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
                        'Sudah Punya Akun ? ',
                        style: TextStyle(
                          fontSize: AppFontSize.small.sp,
                          color: AppColor.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.goNamed(AppRoute.signinScreen),
                        child: Text(
                          'Masuk Disini',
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

Widget _buildGenderTile({
  required String label,
  required IconData icon,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(vertical: 1.5.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(color: AppColor.borderColor, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 5.w,
            color: isSelected ? AppColor.actionTeal : Colors.grey[500],
          ),
          SizedBox(width: 2.w),
          Text(
            label,
            style: TextStyle(
              fontSize: AppFontSize.medium.sp,
              fontWeight: FontWeight.w400,
              color: isSelected ? AppColor.actionTeal : AppColor.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
