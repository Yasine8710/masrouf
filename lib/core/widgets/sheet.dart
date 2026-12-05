import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// The white sheet every screen's content sits on, rising over the plum
/// header with rounded top corners.
class Sheet extends StatelessWidget {
  const Sheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    // A Material, not a coloured box, so list ink splashes show.
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
      child: SizedBox.expand(child: child),
    ),
  );
}
