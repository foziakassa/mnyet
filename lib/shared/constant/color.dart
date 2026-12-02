import 'package:flutter/material.dart';

/// Backwards-compatible colour map. Prefer `AppColors` (in
/// `app_theme.dart`) in new code.
/// Kept so existing screens that read `colors['primary']` keep working.
final Map<String, Color> colors = {
  'primary': const Color(0xFF2C698D),
  'background': const Color(0xFFFFFFFF),
  'surface': const Color(0xFFF6F8F9),
  'text': const Color(0xFF1A2A33),
  'muted': const Color(0xFF5A6973),
  'border': const Color(0xFFD9E2E8),
  'danger': const Color(0xFFDC3545),
};
