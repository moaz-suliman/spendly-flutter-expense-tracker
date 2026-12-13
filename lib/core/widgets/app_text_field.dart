import 'package:flutter/material.dart';
import 'package:spendly/core/app_color.dart';
import 'package:spendly/core/app_text_style.dart';

/// Labeled text field shared across the app.
/// Set [isPassword] to get the show/hide toggle.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.prefixIcon,
    this.maxLines = 1,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.helperText,
    this.isPassword = false,
  });

  final String label;
  final String hint;
  final IconData? prefixIcon;
  final int maxLines;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final String? helperText;
  final bool isPassword;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure = widget.isPassword;

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyle.labelMd.copyWith(color: AppColor.inverseSurface),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          obscureText: _obscure,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          style: AppTextStyle.bodyMd.copyWith(color: AppColor.inverseSurface),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTextStyle.bodyMd.copyWith(color: AppColor.mutedGray),
            helperText: widget.helperText,
            helperStyle: AppTextStyle.bodySm.copyWith(color: AppColor.outline),
            errorStyle: AppTextStyle.bodySm.copyWith(color: AppColor.error),
            filled: true,
            fillColor: AppColor.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            prefixIcon: widget.prefixIcon == null
                ? null
                : Icon(widget.prefixIcon, size: 20, color: AppColor.outline),
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColor.outline,
                    ),
                  )
                : null,
            enabledBorder: _border(AppColor.outlineVariant),
            focusedBorder: _border(AppColor.primary),
            errorBorder: _border(AppColor.error),
            focusedErrorBorder: _border(AppColor.error),
          ),
        ),
      ],
    );
  }
}