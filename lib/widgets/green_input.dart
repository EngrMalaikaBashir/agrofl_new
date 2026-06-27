
import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class GreenInput extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final String? hint;
  final String? helper;
  final IconData? icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final bool enabled;
  final int maxLines;
  final int? maxLength;
  final bool showCounter;

  const GreenInput({
    super.key,
    required this.label,
    required this.ctrl,
    this.hint,
    this.helper,
    this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.showCounter = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label with optional required star
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                letterSpacing: 0.4,
              ),
            ),
            if (validator != null)
              const Text(
                ' *',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        
        // Text Field
          TextFormField(
          controller: ctrl,
          obscureText: obscure,
          keyboardType: keyboardType,
          enabled: enabled,
          maxLines: maxLines,
          maxLength: maxLength,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textHint,
              fontSize: 13,
            ),
            helperText: helper,
            helperStyle: TextStyle(
              color: AppColors.textHint,
              fontSize: 10,
            ),
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.primary, size: 18)
                : null,
            suffixIcon: suffix,
            filled: true,
            fillColor: enabled ? AppColors.surface : AppColors.bgMid,
            counterText: showCounter ? null : '',
            border: _border(AppColors.border),
            enabledBorder: _border(AppColors.border),
            focusedBorder: _border(AppColors.primary, width: 2),
            errorBorder: _border(AppColors.error, width: 1.5),
            focusedErrorBorder: _border(AppColors.error, width: 2),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: maxLines > 1 ? 14 : 12,
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
}

// Extension for easy input creation
extension GreenInputExtension on GreenInput {
  GreenInput copyWith({
    String? label,
    TextEditingController? ctrl,
    String? hint,
    String? helper,
    IconData? icon,
    bool? obscure,
    Widget? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool? enabled,
    int? maxLines,
  }) {
    return GreenInput(
      label: label ?? this.label,
      ctrl: ctrl ?? this.ctrl,
      hint: hint ?? this.hint,
      helper: helper ?? this.helper,
      icon: icon ?? this.icon,
      obscure: obscure ?? this.obscure,
      suffix: suffix ?? this.suffix,
      keyboardType: keyboardType ?? this.keyboardType,
      validator: validator ?? this.validator,
      enabled: enabled ?? this.enabled,
      maxLines: maxLines ?? this.maxLines,
    );
  }
}