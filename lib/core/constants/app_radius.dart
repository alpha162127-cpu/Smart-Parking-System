import 'package:flutter/material.dart';

/// Consistent border radius tokens matching the existing card & button UI.
class AppRadius {
  const AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double sheet = 28.0;
  static const double pill = 999.0;

  static final BorderRadius card = BorderRadius.circular(xl);
  static final BorderRadius button = BorderRadius.circular(lg);
  static final BorderRadius compactButton = BorderRadius.circular(md);
  static final BorderRadius input = BorderRadius.circular(lg);
  static final BorderRadius badge = BorderRadius.circular(sm);
}
