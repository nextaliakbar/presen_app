import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:presen_app/core/enums/gender.dart';
import 'package:presen_app/core/system/app_system.dart';
import 'package:presen_app/core/utils/image_service.dart';
import 'package:presen_app/core/utils/log_message.dart';
import 'package:presen_app/core/widgets/custom_button.dart';
import 'package:presen_app/core/widgets/custom_text_form_field.dart';
import 'package:presen_app/core/widgets/custom_toast.dart';
import 'package:presen_app/features/profile/domain/entities/profile.dart';
import 'package:presen_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:sizer/sizer.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final Profile profile;
  const ProfileScreen({super.key, required this.profile});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  final _positionController = TextEditingController();

  late final String _password;

  final _emailController = TextEditingController();

  final _picker = ImagePicker();

  Gender _selectedGender = Gender.male;

  String? _selectedImage;

  String? _selectedImageTemp;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    final profile = widget.profile;

    _selectedImage = profile.imagePath;

    _nameController.text = profile.name;

    _positionController.text = profile.position;

    _emailController.text = profile.email;

    _password = profile.password;

    _selectedGender = profile.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _positionController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        final tempFile = File(pickedFile.path);

        final savedPath = await ImageService.saveImageToLocalDirectory(
          tempFile,
          "profiles",
        );

        if (savedPath != null) {
          setState(() {
            _selectedImageTemp = savedPath;
            _selectedImage = savedPath;
          });
        }
      }
    } catch (e, st) {
      LogMessage.log.w(e.toString(), error: e, stackTrace: st);
      CustomToast.showError(context, 'Akses Ditolak');
    }
  }

  Future<void> _showPickerOptions() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(2.5.w)),
      ),
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (BuildContext context) {
        return SafeArea(
          child: Container(
            width: 100.w,
            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(6.w)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.delete,
                    color: Colors.red.shade400,
                    size: 6.w,
                  ),
                  title: Text(
                    'Hapus',
                    style: TextStyle(fontSize: AppFontSize.medium.sp),
                  ),
                  onTap: () async {
                    await _deletePathTemp();
                    await AppSystem.deleteCurrentImagePath();
                    setState(() {
                      _selectedImageTemp = null;
                      _selectedImage = null;
                    });
                    context.pop();
                  },
                ),

                SizedBox(height: 2.h),

                ListTile(
                  leading: Icon(Icons.photo_library, size: 6.w),
                  title: Text(
                    'Galeri',
                    style: TextStyle(fontSize: AppFontSize.medium.sp),
                  ),
                  onTap: () async {
                    await _getImage(ImageSource.gallery);
                    context.pop();
                  },
                ),

                SizedBox(height: 2.h),

                ListTile(
                  leading: Icon(Icons.photo_camera, size: 6.w),
                  title: Text(
                    'Kamera',
                    style: TextStyle(fontSize: AppFontSize.medium.sp),
                  ),
                  onTap: () async {
                    await _getImage(ImageSource.camera);
                    context.pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _deletePathTemp() async {
    if (_selectedImageTemp == null) return;

    await ImageService.deleteLocalImage(_selectedImageTemp!);
  }

  String? _validation({
    required String? value,
    required String? message,
    bool isEmail = false,
  }) {
    if (value == null || value.isEmpty) return message;

    final _emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (isEmail && !_emailRegex.hasMatch(value)) return 'Email tidak valid';

    return null;
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final id = await AppSystem.getCurrentId();

    final profile = UpsertProfile(
      id: id,
      imagePath: _selectedImage,
      name: _nameController.text.trim(),
      position: _positionController.text.trim(),
      email: _emailController.text.trim(),
      password: _password,
      gender: _selectedGender,
    );

    await ref.read(profileControllerProvider.notifier).saveProfile(profile);
  }

  @override
  Widget build(BuildContext context) {
    final imageFile = File(_selectedImage ?? '');

    ref.listen(profileControllerProvider, (prev, next) {
      next.when(
        data: (_) {
          CustomToast.showSuccess(context, 'Profil berhasil diperbarui');
          context.pop();
        },
        error: (e, st) {
          CustomToast.showError(context, 'Terjadi kesalahan');
          LogMessage.log.e(e.toString(), error: e, stackTrace: st);
        },
        loading: () => LogMessage.log.i('Loading save profile'),
      );
    });

    final profileController = ref.watch(profileControllerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await _deletePathTemp();

        context.pop();
      },
      child: Scaffold(
        backgroundColor: AppColor.surfaceColor,
        appBar: AppBar(
          backgroundColor: AppColor.surfaceColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: AppColor.primarySlate,
              size: 5.w,
            ),
            onPressed: () async {
              await _deletePathTemp();

              context.pop();
            },
          ),
          title: Text(
            'PRESEN APP',
            style: TextStyle(
              fontSize: AppFontSize.medium.sp,
              fontWeight: FontWeight.w800,
              color: AppColor.primarySlate,
              letterSpacing: 1.0,
            ),
          ),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 2.h),
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    imageFile.existsSync()
                        ? Container(
                            width: 25.w,
                            height: 25.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColor.borderColor,
                                width: 0.5.w,
                              ),
                              image: DecorationImage(
                                image: FileImage(imageFile),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : Container(
                            width: 25.w,
                            height: 25.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColor.borderColor,
                                width: 0.5.w,
                              ),
                            ),
                            child: Icon(
                              Icons.person,
                              color: AppColor.borderColor,
                              size: 10.w,
                            ),
                          ),

                    GestureDetector(
                      onTap: _showPickerOptions,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 5.w,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 4.h),

                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextFormField(
                        label: 'NAMA',
                        isRequired: true,
                        controller: _nameController,
                        validator: (value) => _validation(
                          value: value,
                          message: 'Nama belum diisi',
                        ),
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      SizedBox(height: 2.5.h),

                      CustomTextFormField(
                        label: 'JABATAN',
                        isRequired: true,
                        controller: _positionController,
                        validator: (value) => _validation(
                          value: value,
                          message: 'Jabatan belum diisi',
                        ),
                        prefixIcon: Icons.badge_outlined,
                      ),
                      SizedBox(height: 2.5.h),

                      CustomTextFormField(
                        label: 'EMAIL',
                        isRequired: true,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) => _validation(
                          value: value,
                          message: 'Email belum diisi',
                          isEmail: true,
                        ),
                        prefixIcon: Icons.mail_outline_rounded,
                      ),

                      SizedBox(height: 2.5.h),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'GENDER',
                                style: TextStyle(
                                  fontSize: AppFontSize.medium.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.primarySlate,
                                ),
                              ),
                              Text(
                                ' *',
                                style: TextStyle(
                                  fontSize: AppFontSize.medium.sp,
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
                                  label: 'Laki Laki',
                                  icon: Icons.male_rounded,
                                  isSelected: _selectedGender == Gender.male,
                                  onTap: () => setState(
                                    () => _selectedGender = Gender.male,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: _buildGenderTile(
                                  label: 'Perempuan',
                                  icon: Icons.female_rounded,
                                  isSelected: _selectedGender == Gender.female,
                                  onTap: () => setState(
                                    () => _selectedGender = Gender.female,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: 4.h),

                      CustomButton(
                        isLoading: profileController.isLoading,
                        backgroundColor: AppColor.actionTeal,
                        onPressed: _saveProfile,
                        text: 'Simpan',
                        icon: Icons.save_rounded,
                      ),

                      SizedBox(height: 8.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
                color: isSelected
                    ? AppColor.actionTeal
                    : AppColor.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
