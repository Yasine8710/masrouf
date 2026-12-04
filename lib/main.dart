import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/local_db.dart';
import 'features/reminders/notification_scheduler.dart';
import 'features/reminders/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await LocalDb.open();
  runApp(
    ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(db),
        reminderSchedulerProvider.overrideWithValue(NotificationScheduler()),
      ],
      child: const MasroufApp(),
    ),
  );
}
