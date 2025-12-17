import 'package:flutter/material.dart';

class AppTypography {
  // Headlines
  static TextStyle headline1(BuildContext context) {
    return Theme.of(context).textTheme.headlineLarge?.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ) ?? const TextStyle();
  }

  static TextStyle headline2(BuildContext context) {
    return Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ) ?? const TextStyle();
  }

  static TextStyle headline3(BuildContext context) {
    return Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ) ?? const TextStyle();
  }

  // Titles
  static TextStyle title1(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ) ?? const TextStyle();
  }

  static TextStyle title2(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ) ?? const TextStyle();
  }

  static TextStyle title3(BuildContext context) {
    return Theme.of(context).textTheme.titleSmall?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ) ?? const TextStyle();
  }

  // Body
  static TextStyle body1(BuildContext context) {
    return Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          letterSpacing: 0.5,
        ) ?? const TextStyle();
  }

  static TextStyle body2(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          letterSpacing: 0.25,
        ) ?? const TextStyle();
  }

  // Caption
  static TextStyle caption(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          letterSpacing: 0.4,
        ) ?? const TextStyle();
  }

  // Button
  static TextStyle button(BuildContext context) {
    return Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.25,
        ) ?? const TextStyle();
  }

  // Overline
  static TextStyle overline(BuildContext context) {
    return Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.5,
        ) ?? const TextStyle();
  }
}

