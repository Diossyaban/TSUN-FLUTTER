import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// §3.5 InputGlass — translucent field with a leading glyph.
class InputGlass extends StatelessWidget {
  const InputGlass({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.height = 58,
    this.radius = 20,
    this.fill = const Color(0x40FFFFFF),
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.focusNode,
    this.autofillHints,
    this.style,
    this.contentPadding,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final double height;
  final double radius;
  final Color fill;
  final int maxLines;
  final int? minLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final TextStyle? style;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: maxLines > 1 ? null : height,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        obscureText: obscureText,
        keyboardType: keyboardType,
        maxLines: maxLines,
        minLines: minLines,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        style: style ??
            AppText.body.copyWith(fontWeight: FontWeight.w500),
        cursorColor: AppColors.plum,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: fill,
          contentPadding: contentPadding ??
              EdgeInsets.only(
                left: icon == null ? 16 : 44,
                right: suffix == null ? 16 : 46,
                top: maxLines > 1 ? 14 : 0,
                bottom: maxLines > 1 ? 14 : 0,
              ),
          prefixIcon: icon == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 18, right: 10),
                  child: Icon(icon, size: 18, color: const Color(0xFF857D8B)),
                ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 44, minHeight: 20),
          suffixIcon: suffix,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: AppColors.hairline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: Color(0x1A2F2131)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: AppColors.plum, width: 1.2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: const BorderSide(color: AppColors.hairline),
          ),
        ),
      ),
    );
  }
}

/// Vertical variant used by multi-line fields (keterangan / remark).
class TextAreaGlass extends StatelessWidget {
  const TextAreaGlass({
    super.key,
    required this.controller,
    required this.hint,
    this.minHeight = 90,
    this.maxLines = 5,
    this.radius = 18,
  });

  final TextEditingController controller;
  final String hint;
  final double minHeight;
  final int maxLines;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: const Color(0xCCFFFFFF),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0x1A2F2131)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: maxLines > 4 ? 3 : maxLines,
        style: AppText.body,
        cursorColor: AppColors.plum,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: AppText.family,
            color: Color(0xFF847E88),
            fontSize: 15,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }
}
