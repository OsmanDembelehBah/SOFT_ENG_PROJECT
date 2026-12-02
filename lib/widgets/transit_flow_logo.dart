import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum TransitFlowLogoVariant {
  /// Teal gradient emblem with crisp white mark (default on white/light surfaces).
  teal,

  /// Crisp white emblem with teal mark (for rich teal headers like AuthScreen).
  light,

  /// Deep slate emblem with teal/white mark (for dark surfaces).
  dark,
}

/// Custom TransitFlow SL brand mark rendered from SVG assets in `assets/icons/`.
class TransitFlowLogo extends StatelessWidget {
  final double size;
  final TransitFlowLogoVariant variant;
  final bool showWordmark;
  final Color? wordmarkColor;

  const TransitFlowLogo({
    super.key,
    this.size = 44,
    this.variant = TransitFlowLogoVariant.teal,
    this.showWordmark = false,
    this.wordmarkColor,
  });

  String get _assetPath {
    switch (variant) {
      case TransitFlowLogoVariant.light:
        return 'assets/icons/transitflow_logo_light.svg';
      case TransitFlowLogoVariant.dark:
        return 'assets/icons/transitflow_logo_dark.svg';
      case TransitFlowLogoVariant.teal:
        return 'assets/icons/transitflow_logo.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        _assetPath,
        width: size,
        height: size,
      ),
    );

    if (!showWordmark) return mark;

    final resolvedTextColor = wordmarkColor ??
        (variant == TransitFlowLogoVariant.light
            ? Colors.white
            : Theme.of(context).colorScheme.onSurface);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'TransitFlow SL',
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: resolvedTextColor,
              ),
            ),
            Text(
              'Sierra Leone Okada Union',
              style: TextStyle(
                fontSize: size * 0.24,
                fontWeight: FontWeight.w500,
                color: resolvedTextColor.withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
