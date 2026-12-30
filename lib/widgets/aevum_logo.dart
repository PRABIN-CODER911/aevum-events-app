import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/aevum_theme.dart';

/// Displays the approved `assets/images/muvea_logo.png` unaltered
/// (falling back to `assets/images/aevum_logo.png` or a monogram mark).
class AevumLogo extends StatelessWidget {
  final double size;

  const AevumLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Image.asset(
        'assets/images/muvea_logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/aevum_logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AevumTheme.champagne,
              borderRadius: BorderRadius.circular(size * 0.25),
              border: Border.all(color: AevumTheme.roseGold, width: 1.2),
            ),
            child: Text(
              'M',
              style: GoogleFonts.cormorantGaramond(
                fontSize: size * 0.62,
                fontWeight: FontWeight.w700,
                height: 1,
                color: AevumTheme.roseGold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
