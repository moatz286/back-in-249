import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/core/theme/theme.dart';

/// WCAG 2.x contrast ratio between two opaque colors.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  // Guards the AA fix: text on the app's green surfaces must stay >= 4.5:1.
  const aa = 4.5;

  test('light: white on the app bar and on primary buttons', () {
    expect(_contrast(Colors.white, AppColors.lightAppBar), greaterThanOrEqualTo(aa));
    expect(_contrast(Colors.white, AppColors.lightPrimary), greaterThanOrEqualTo(aa));
  });

  test('light: body text on white and on cards', () {
    expect(_contrast(AppColors.lightText, Colors.white), greaterThanOrEqualTo(aa));
    expect(_contrast(AppColors.lightText, AppColors.lightCard), greaterThanOrEqualTo(aa));
  });

  test('light: primary green as text on white and on cards', () {
    expect(_contrast(AppColors.lightPrimary, Colors.white), greaterThanOrEqualTo(aa));
    expect(_contrast(AppColors.lightPrimary, AppColors.lightCard), greaterThanOrEqualTo(aa));
  });

  test('dark: white on the app bar', () {
    expect(_contrast(Colors.white, AppColors.darkAppBar), greaterThanOrEqualTo(aa));
  });

  test('dark: accent greens on the dark background, dark text on the accent', () {
    expect(_contrast(AppColors.darkPrimary, AppColors.darkBackground), greaterThanOrEqualTo(aa));
    expect(_contrast(AppColors.darkAccent, AppColors.darkBackground), greaterThanOrEqualTo(aa));
    expect(_contrast(AppColors.darkBackground, AppColors.darkAccent), greaterThanOrEqualTo(aa));
  });
}
