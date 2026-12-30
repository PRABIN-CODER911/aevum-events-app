import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/muvea_theme.dart';

class MuveaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  const MuveaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? MuveaTheme.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor ?? MuveaTheme.softBorder),
      ),
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(18),
                child: Padding(padding: padding, child: child),
              ),
            ),
    );
    return container;
  }
}

class MuveaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final bool expand;

  const MuveaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final minSize = expand ? const Size.fromHeight(48) : null;

    if (outlined) {
      return icon != null
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: MuveaTheme.deepBurgundy,
                side: const BorderSide(color: MuveaTheme.deepBurgundy),
                minimumSize: minSize,
                shape: shape,
              ),
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: MuveaTheme.deepBurgundy,
                side: const BorderSide(color: MuveaTheme.deepBurgundy),
                minimumSize: minSize,
                shape: shape,
              ),
              child: Text(label),
            );
    }

    return icon != null
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 18),
            label: Text(label),
            style: FilledButton.styleFrom(
              backgroundColor: MuveaTheme.deepBurgundy,
              foregroundColor: MuveaTheme.white,
              minimumSize: minSize,
              shape: shape,
            ),
          )
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: MuveaTheme.deepBurgundy,
              foregroundColor: MuveaTheme.white,
              minimumSize: minSize,
              shape: shape,
            ),
            child: Text(label),
          );
  }
}

class MuveaSectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const MuveaSectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: MuveaTheme.mutedChampagne,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: MuveaTheme.productionBlack,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: MuveaTheme.deepBurgundy,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}

class MuveaStatusBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const MuveaStatusBadge({
    super.key,
    required this.label,
    this.background = MuveaTheme.burgundySoft,
    this.foreground = MuveaTheme.deepBurgundy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
