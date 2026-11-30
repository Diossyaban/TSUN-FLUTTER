/// Rendering budget switches.
///
/// The glass surfaces sit on a white canvas, so a translucent gradient reads
/// almost identically to a real backdrop blur at a fraction of the GPU cost.
/// Backdrop blur is therefore **off by default**; flip [backdropBlur] on for
/// high-fidelity captures, and the app lowers it further on low-RAM devices.
abstract final class AppEffects {
  /// Set during bootstrap for devices with less than 3 GB of RAM (risk R1).
  static bool reduceBlur = false;

  /// Enable real `BackdropFilter` blur on cards, nav and header.
  static bool backdropBlur = false;

  static bool get blurEnabled => backdropBlur && !reduceBlur;

  static double sigma(double value) => blurEnabled ? value : 0;

  /// Decorative orbs are part of the artwork, not a backdrop filter, so they
  /// always keep a blur — only low-RAM devices get a cheaper sigma.
  static double orbSigma(double value) => reduceBlur ? value * 0.6 : value;
}
