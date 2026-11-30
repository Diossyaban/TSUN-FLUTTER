import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_typography.dart';

/// §3.5 PrimaryButton — 52–58 high, plum gradient, 2px white border.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.iconWidget,
    this.height = 56,
    this.radius = 20,
    this.expand = true,
    this.loading = false,
    this.enabled = true,
    this.textStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? iconWidget;
  final double height;
  final double radius;
  final bool expand;
  final bool loading;
  final bool enabled;
  final TextStyle? textStyle;

  bool get _active => enabled && !loading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final button = Opacity(
      opacity: _active ? 1 : 0.55,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _active ? onPressed : null,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xF22F2131), Color(0xD12F2131)],
              ),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: AppShadows.button,
            ),
            child: Center(
              child: loading
                  ? const _ButtonSpinner()
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (iconWidget != null) ...[
                          iconWidget!,
                          const SizedBox(width: 8),
                        ] else if (icon != null) ...[
                          Icon(icon, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: (textStyle ?? AppText.button)
                              .copyWith(color: Colors.white),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2.2,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }
}

/// §3.5 SecondaryButton — 52 high, translucent white fill, plum label.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.iconWidget,
    this.height = 52,
    this.radius = 18,
    this.expand = true,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? iconWidget;
  final double height;
  final double radius;
  final bool expand;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final button = Opacity(
      opacity: enabled && onPressed != null ? 1 : 0.55,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(radius),
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              color: AppColors.glassFill,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: AppColors.borderStrong),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (iconWidget != null) ...[
                    iconWidget!,
                    const SizedBox(width: 8),
                  ] else if (icon != null) ...[
                    Icon(icon, color: AppColors.plum, size: 16),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: AppText.button.copyWith(color: AppColors.plum),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
