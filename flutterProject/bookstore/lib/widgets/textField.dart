import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class Textfield extends StatelessWidget {
  TextEditingController controller;
  String labelName;
  IconData prefixIcon;
  String? Function(String?)? validator;

  Textfield({
    super.key,
    required this.controller,
    required this.labelName,
    required this.prefixIcon,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        label: Text(labelName, style: AppTextStyles.caption(context)),
        prefixIcon: Icon(prefixIcon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          borderSide: BorderSide(color: AppColors.danger),
        ),
      ),
      validator: validator,
    );
  }
}
