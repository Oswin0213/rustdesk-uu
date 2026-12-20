import 'package:flutter/material.dart';

/// Feature flag for the UU-inspired modern desktop UI.
/// Flip to false to fall back cleanly to the stock RustDesk desktop layout.
const bool kUseUuUi = true;

class UuTokens extends ThemeExtension<UuTokens> {
  final Color primary;
  final Color primaryHover;
  final Color primarySoft;
  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color danger;
  final Color dangerBg;
  final Color purple;
  final Color purpleBg;

  final Color titlebar;
  final Color sidebar;
  final Color sidebarHover;
  final Color sidebarActive;
  final Color surface;
  final Color surfaceSub;
  final Color surfaceHover;

  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color textDisabled;

  final Color border;
  final Color borderLight;
  final Color divider;

  final Color termBg;
  final Color termSurface;
  final Color termBorder;
  final Color termText;
  final Color termMuted;

  const UuTokens({
    required this.primary,
    required this.primaryHover,
    required this.primarySoft,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.danger,
    required this.dangerBg,
    required this.purple,
    required this.purpleBg,
    required this.titlebar,
    required this.sidebar,
    required this.sidebarHover,
    required this.sidebarActive,
    required this.surface,
    required this.surfaceSub,
    required this.surfaceHover,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.border,
    required this.borderLight,
    required this.divider,
    required this.termBg,
    required this.termSurface,
    required this.termBorder,
    required this.termText,
    required this.termMuted,
  });

  static const UuTokens light = UuTokens(
    primary: Color(0xFF1677FF),
    primaryHover: Color(0xFF0958D9),
    primarySoft: Color(0xFFEAF3FF),
    success: Color(0xFF10B981),
    successBg: Color(0xFFE8FAF3),
    warning: Color(0xFFF59E0B),
    warningBg: Color(0xFFFEF5E7),
    danger: Color(0xFFEF4444),
    dangerBg: Color(0xFFFEECEC),
    purple: Color(0xFF6366F1),
    purpleBg: Color(0xFFEEF2FF),
    titlebar: Color(0xFFF3F5F8),
    sidebar: Color(0xFFF3F5F8),
    sidebarHover: Color(0xFFE9EDF3),
    sidebarActive: Color(0xFFE2E7F0),
    surface: Color(0xFFFFFFFF),
    surfaceSub: Color(0xFFF7F9FC),
    surfaceHover: Color(0xFFF1F4F9),
    text: Color(0xFF141820),
    textSecondary: Color(0xFF4B5563),
    textMuted: Color(0xFF8490A3),
    textDisabled: Color(0xFFB4BCC9),
    border: Color(0xFFE4E8F0),
    borderLight: Color(0xFFEDF0F5),
    divider: Color(0xFFE8ECF2),
    termBg: Color(0xFF0F1218),
    termSurface: Color(0xFF161A23),
    termBorder: Color(0xFF242A37),
    termText: Color(0xFFE2E8F0),
    termMuted: Color(0xFF7A8599),
  );

  static const UuTokens dark = UuTokens(
    primary: Color(0xFF3B82F6),
    primaryHover: Color(0xFF60A5FA),
    primarySoft: Color(0x293B82F6),
    success: Color(0xFF34D399),
    successBg: Color(0x2434D399),
    warning: Color(0xFFFBBF24),
    warningBg: Color(0x26FBBF24),
    danger: Color(0xFFF87171),
    dangerBg: Color(0x26F87171),
    purple: Color(0xFF818CF8),
    purpleBg: Color(0x29818CF8),
    titlebar: Color(0xFF13161D),
    sidebar: Color(0xFF13161D),
    sidebarHover: Color(0xFF1C212C),
    sidebarActive: Color(0xFF232937),
    surface: Color(0xFF181C24),
    surfaceSub: Color(0xFF13171F),
    surfaceHover: Color(0xFF202532),
    text: Color(0xFFEEF1F7),
    textSecondary: Color(0xFFADB6C5),
    textMuted: Color(0xFF768094),
    textDisabled: Color(0xFF495264),
    border: Color(0xFF252B38),
    borderLight: Color(0xFF202531),
    divider: Color(0xFF232936),
    termBg: Color(0xFF0F1218),
    termSurface: Color(0xFF161A23),
    termBorder: Color(0xFF242A37),
    termText: Color(0xFFE2E8F0),
    termMuted: Color(0xFF7A8599),
  );

  static UuTokens of(BuildContext context) {
    final ext = Theme.of(context).extension<UuTokens>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  UuTokens copyWith({
    Color? primary,
    Color? primaryHover,
    Color? primarySoft,
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? danger,
    Color? dangerBg,
    Color? purple,
    Color? purpleBg,
    Color? titlebar,
    Color? sidebar,
    Color? sidebarHover,
    Color? sidebarActive,
    Color? surface,
    Color? surfaceSub,
    Color? surfaceHover,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? textDisabled,
    Color? border,
    Color? borderLight,
    Color? divider,
    Color? termBg,
    Color? termSurface,
    Color? termBorder,
    Color? termText,
    Color? termMuted,
  }) {
    return UuTokens(
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primarySoft: primarySoft ?? this.primarySoft,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      purple: purple ?? this.purple,
      purpleBg: purpleBg ?? this.purpleBg,
      titlebar: titlebar ?? this.titlebar,
      sidebar: sidebar ?? this.sidebar,
      sidebarHover: sidebarHover ?? this.sidebarHover,
      sidebarActive: sidebarActive ?? this.sidebarActive,
      surface: surface ?? this.surface,
      surfaceSub: surfaceSub ?? this.surfaceSub,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      borderLight: borderLight ?? this.borderLight,
      divider: divider ?? this.divider,
      termBg: termBg ?? this.termBg,
      termSurface: termSurface ?? this.termSurface,
      termBorder: termBorder ?? this.termBorder,
      termText: termText ?? this.termText,
      termMuted: termMuted ?? this.termMuted,
    );
  }

  @override
  UuTokens lerp(ThemeExtension<UuTokens>? other, double t) {
    if (other is! UuTokens) return this;
    return UuTokens(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      purple: Color.lerp(purple, other.purple, t)!,
      purpleBg: Color.lerp(purpleBg, other.purpleBg, t)!,
      titlebar: Color.lerp(titlebar, other.titlebar, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      sidebarHover: Color.lerp(sidebarHover, other.sidebarHover, t)!,
      sidebarActive: Color.lerp(sidebarActive, other.sidebarActive, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSub: Color.lerp(surfaceSub, other.surfaceSub, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderLight: Color.lerp(borderLight, other.borderLight, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      termBg: Color.lerp(termBg, other.termBg, t)!,
      termSurface: Color.lerp(termSurface, other.termSurface, t)!,
      termBorder: Color.lerp(termBorder, other.termBorder, t)!,
      termText: Color.lerp(termText, other.termText, t)!,
      termMuted: Color.lerp(termMuted, other.termMuted, t)!,
    );
  }
}
