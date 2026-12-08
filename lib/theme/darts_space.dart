/// Spacing and tap-target scale for the default shell. Screens use these
/// instead of ad-hoc literals for common gaps.
abstract final class DartsSpace {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// What the screens read for the gaps between things (DESIGN.md):
  /// clear space above a section header and less below it, between list
  /// items and buttons, between form fields.
  static const sectionAbove = xl;
  static const sectionBelow = sm;
  static const itemGap = sm;
  static const fieldGap = lg;

  /// Minimum interactive target (Material / a11y).
  static const tap = 48.0;

  /// Height of the main button of a page ("Nouvelle session").
  static const primaryActionHeight = 56.0;

  /// Avatar sizes: in a list row, in the top bar, in a list of requests,
  /// and the big one of the account page and the picker.
  static const avatarSm = 24.0;
  static const avatarMd = 32.0;
  static const avatarLg = 40.0;
  static const avatarXl = 72.0;

  /// The QR code of a friend code.
  static const qrSize = 220.0;

  /// The placeholder of the resume card while it loads, and its corner.
  static const skeletonHeight = 96.0;
  static const cardRadius = 12.0;

  /// Width of the account menu's header.
  static const menuMinWidth = 200.0;
  static const menuMaxWidth = 280.0;
}
