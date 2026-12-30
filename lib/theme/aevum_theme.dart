import 'package:flutter/material.dart';
import 'muvea_theme.dart';

/// Backward-compatible alias mapping legacy AevumTheme tokens to official MUVEA colors.
class AevumTheme {
  static const Color ivory = MuveaTheme.warmIvory;
  static const Color surface = MuveaTheme.white;
  static const Color champagne = MuveaTheme.softBeige;
  static const Color borderWarm = MuveaTheme.softBorder;
  static const Color espresso = MuveaTheme.productionBlack;
  static const Color umber = MuveaTheme.secondaryText;
  static const Color umberLight = MuveaTheme.secondaryText;
  static const Color roseGold = MuveaTheme.deepBurgundy;
  static const Color roseBlush = MuveaTheme.burgundySoft;
  static const Color mutedChampagne = MuveaTheme.mutedChampagne;

  static ThemeData get light => MuveaTheme.light;
}
