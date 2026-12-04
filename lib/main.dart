import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/reminders/notification_scheduler.dart';
import 'features/reminders/reminders.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: [
        reminderSchedulerProvider.overrideWithValue(NotificationScheduler()),
      ],
      child: const MasroufApp(),
    ),
  );
}
