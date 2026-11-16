import 'package:flutter/material.dart';

extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Main text / icon color
  Color get fg => Theme.of(this).colorScheme.onSurface;

  // Secondary text
  Color get fgMuted => fg.withValues(alpha: 0.70);

  // hints, captions
  Color get fgDim => fg.withValues(alpha: 0.45);

  // thin lines and borders.
  Color get line => fg.withValues(alpha: 0.12);

  /// floating toolbar / glass panel base color
  Color get glass =>
      isDark ? const Color(0xFF161616) : const Color(0xFFFFFFFF);

  // Editor top bar and side panel
  Color get panelBg =>
      // isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF2F2F4);
      isDark ? const Color(0xFF1A1A1A) : const Color(0xFFDDF0FF);

  // editor top bar (slightly different from the panel)
  Color get barBg =>
      // isDark ? const Color(0xFF161616) : const Color(0xFFFFFFFF);
      isDark ? const Color(0xFF161616) : const Color.fromARGB(255, 213, 237, 255);
}

const darkBg = Color(0xFF111111);
const lightBg = Color(0xFFF0F8FF);
