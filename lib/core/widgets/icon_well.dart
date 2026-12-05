import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// The soft rounded square every list row leads with.
class IconWell extends StatelessWidget {
  const IconWell(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppRadius.md - 2),
    ),
    child: Icon(icon, size: 20),
  );
}
