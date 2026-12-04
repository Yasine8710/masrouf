import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/local_db.dart';
import 'core/money.dart';
import 'core/supabase.dart';
import 'features/onboarding/onboarding_data.dart';
import 'features/onboarding/onboarding_gate.dart';
import 'features/reminders/notification_scheduler.dart';
import 'features/reminders/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initSupabase();
  final db = await LocalDb.open();
  final container = ProviderContainer(
    overrides: [
      localDbProvider.overrideWithValue(db),
      reminderSchedulerProvider.overrideWithValue(NotificationScheduler()),
    ],
  );
  final saved = await loadOnboarding();
  if (saved != null) appCurrency = saved.currency;
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: OnboardingGate(container: container, saved: saved),
    ),
  );
}
