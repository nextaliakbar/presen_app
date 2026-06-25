import 'package:flutter/material.dart';
import 'package:presen_app/core/constant/app_color.dart';
import 'package:presen_app/core/constant/app_font_size.dart';
import 'package:sizer/sizer.dart';

class CustomTextFormField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool readyOnly;
  final String? Function(String?)? validator;
  final String hintText;
  final IconData prefixIcon;
  final IconButton? suffixIcon;
  final String? errorText;

  const CustomTextFormField({
    super.key,
    required this.label,
    this.isRequired = false,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.readyOnly = false,
    this.validator,
    this.hintText = '',
    required this.prefixIcon,
    this.suffixIcon,
    this.errorText,
  });

  String _getFallbackLabel(ContextMenuButtonType type) {
    switch (type) {
      case ContextMenuButtonType.cut:
        return 'Potong';
      case ContextMenuButtonType.copy:
        return 'Salin';
      case ContextMenuButtonType.paste:
        return 'Tempel';
      case ContextMenuButtonType.selectAll:
        return 'Pilih Semua';
      default:
        return 'Aksi';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: AppFontSize.medium.sp,
                fontWeight: FontWeight.w600,
                color: AppColor.primarySlate,
              ),
            ),
            if (isRequired)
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
        SizedBox(height: 1.h),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: TextStyle(
            fontSize: AppFontSize.medium.sp,
            color: AppColor.primarySlate,
          ),
          readOnly: readyOnly,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          contextMenuBuilder:
              (BuildContext context, EditableTextState editableTextState) {
                return TextSelectionToolbar(
                  anchorAbove:
                      editableTextState.contextMenuAnchors.primaryAnchor,
                  anchorBelow:
                      editableTextState.contextMenuAnchors.secondaryAnchor ??
                      editableTextState.contextMenuAnchors.primaryAnchor,
                  toolbarBuilder: (BuildContext context, Widget child) {
                    return Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 1.w,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(3.w),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.primarySlate.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        clipBehavior: Clip.antiAlias,
                        borderRadius: BorderRadius.circular(3.w),
                        child: child,
                      ),
                    );
                  },
                  children: editableTextState.contextMenuButtonItems.map((
                    ContextMenuButtonItem buttonItem,
                  ) {
                    return TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColor.primarySlate,
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 3.w,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        minimumSize: const Size(0, 0),
                      ),
                      onPressed: buttonItem.onPressed,
                      child: Text(
                        buttonItem.label ?? _getFallbackLabel(buttonItem.type),
                        style: TextStyle(
                          fontSize: AppFontSize.medium.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: AppFontSize.medium.sp,
            ),
            filled: readyOnly,
            fillColor: readyOnly ? Colors.grey.shade100 : Colors.white,
            prefixIcon: Icon(prefixIcon, color: Colors.grey[500], size: 5.w),
            suffixIcon: suffixIcon,
            contentPadding: EdgeInsets.symmetric(vertical: 4.w),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2.w),
              borderSide: BorderSide(color: AppColor.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2.w),
              borderSide: BorderSide(color: AppColor.actionTeal),
            ),
            errorText: errorText,
            errorStyle: TextStyle(
              color: Colors.red[400],
              fontSize: AppFontSize.small.sp,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2.w),
              borderSide: BorderSide(color: Colors.red[400]!),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(2.w),
              borderSide: BorderSide(color: Colors.red[400]!),
            ),
          ),
        ),
      ],
    );
  }
}
