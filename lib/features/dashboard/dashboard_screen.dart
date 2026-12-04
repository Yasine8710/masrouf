import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

// shortcut: placeholder home until the dashboard (#10).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.appTitle),
            TextButton(
              onPressed: () => context.push('/transactions'),
              child: Text(l.transactions),
            ),
            TextButton(
              onPressed: () => context.push('/recurring'),
              child: Text(l.recurring),
            ),
            TextButton(
              onPressed: () => context.push('/budgets'),
              child: Text(l.budgets),
            ),
          ],
        ),
      ),
    );
  }
}
