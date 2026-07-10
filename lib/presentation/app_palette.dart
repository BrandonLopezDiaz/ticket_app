import 'package:flutter/material.dart';

class AppPalette {
  const AppPalette._();

  static const creamBase = Color(0xFFFFFAF0);
  static const creamSurface = Color(0xFFF7EFD9);
  static const creamElevated = Color(0xFFF8F0DC);
  static const creamCard = Color(0xFFFFFDF6);
  static const creamBorder = Color(0xFFE3D8BD);

  static const greenDeep = Color(0xFF17633A);
  static const greenPrimary = Color(0xFF1F7A46);
  static const greenSoft = Color(0xFFDFF2DC);
  static const blueAccent = Color(0xFF2563A8);
  static const orangeAccent = Color(0xFFC7551F);
  static const redAccent = Color(0xFFB4232A);
  static const charcoal = Color(0xFF17211B);
  static const muted = Color(0xFF5F6B61);

  static const darkBase = Color(0xFF102419);
  static const darkBackground = Color(0xFF0E2A1B);
  static const darkSurface = Color(0xFF163622);
  static const darkSurfaceStrong = Color(0xFF1C432B);
  static const darkBorder = Color(0xFF3A6248);
  static const darkText = Color(0xFFFFF7E6);
  static const darkTextMuted = Color(0xFFC7D7C6);
  static const darkPrimary = Color(0xFF2FA866);
  static const darkBlue = Color(0xFF6EA8D9);
  static const darkOrange = Color(0xFFE2833A);

  static Color title(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkText : charcoal;

  static Color mutedText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextMuted : muted;

  static Color card(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkSurfaceStrong
      : creamCard;

  static Color border(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkBorder
      : creamBorder;
}
