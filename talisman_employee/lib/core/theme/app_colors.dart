import 'package:flutter/widgets.dart';

/// Single source of truth for the Talisman visual identity (§3.1).
///
/// Only plum, pure white and neutral greys are allowed. The legacy gold
/// tokens from the PHP stylesheet must never appear again.
abstract final class AppColors {
  static const plum = Color(0xFF2F2131);
  static const bg = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF726B74);
  static const textMuted = Color(0xFF777777);
  static const textSoft = Color(0xFF8A848E);
  static const textSubtle = Color(0xFF736D77);

  static const glassTop = Color(0x94FFFFFF); // rgba(255,255,255,.58)
  static const glassBottom = Color(0x2EFFFFFF); // rgba(255,255,255,.18)
  static const glassSoft = Color(0x6BFFFFFF); // rgba(255,255,255,.42)
  static const glassFill = Color(0x8CFFFFFF); // rgba(255,255,255,.55)
  static const glassField = Color(0xA6FFFFFF); // rgba(255,255,255,.65)

  static const borderStrong = Color(0xE6FFFFFF); // .90
  static const borderSoft = Color(0xC2FFFFFF); // .76
  static const borderFaint = Color(0x6BFFFFFF); // .42

  static const hairline = Color(0x142F2131); // rgba(47,33,49,.08)
  static const chipFill = Color(0x262F2131); // rgba(47,33,49,.15)

  static const navTop = Color(0xA32F2131); // .64
  static const navBottom = Color(0x752F2131); // .46
  static const headerTop = Color(0x9E2F2131); // .62
  static const headerBottom = Color(0x702F2131); // .44

  static const plumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xF22F2131), Color(0xD12F2131)],
  );

  static const navGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navTop, navBottom],
  );

  /// Used when backdrop blur is disabled: slightly denser so labels stay
  /// legible over scrolling content.
  static const navGradientFlat = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xB82F2131), Color(0x8A2F2131)],
  );

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [headerTop, headerBottom],
  );

  static const headerGradientFlat = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xC22F2131), Color(0x9E2F2131)],
  );

  static Color plumAlpha(double alpha) =>
      plum.withValues(alpha: alpha.clamp(0.0, 1.0));
  static Color whiteAlpha(double alpha) =>
      const Color(0xFFFFFFFF).withValues(alpha: alpha.clamp(0.0, 1.0));
}
