import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The soft rounded square every list row leads with. Give it a [tint]
/// (see [AppTints]) to colour it; without one it is the plain grey well.
class IconWell extends StatelessWidget {
  const IconWell(this.icon, {super.key, this.tint});

  final IconData icon;
  final Tint? tint;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color:
          tint?.fill ?? Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.md - 2),
    ),
    child: Icon(icon, size: 22, color: tint?.on),
  );
}

/// A round icon badge: a filled circle with the icon in a contrasting
/// colour, for tiles and cards.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    required this.color,
    required this.onColor,
    this.size = 40,
  });

  final IconData icon;
  final Color color;
  final Color onColor;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Icon(icon, size: size * 0.5, color: onColor),
  );
}
