import 'package:bookstore/theme/app_textstyle.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class PasswordField extends StatefulWidget {
  TextEditingController controller;
  String labelName;
  IconData prefixIcon;
  String? Function(String?)? validator;
  PasswordField({
    super.key,
    required this.controller,
    required this.labelName,
    required this.prefixIcon,
    required this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _ispasswordVerified = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: !_ispasswordVerified,
      decoration: InputDecoration(
        label: Text(widget.labelName, style: AppTextStyles.caption(context)),
        prefixIcon: const Icon(Icons.lock_open_rounded),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _ispasswordVerified = !_ispasswordVerified;
            });
          },
          icon: Icon(
            _ispasswordVerified ? Icons.visibility : Icons.visibility_off,
          ),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: widget.validator,
    );
  }
}
