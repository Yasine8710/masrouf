import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../core/money.dart';
import '../../l10n/generated/app_localizations.dart';
import '../transactions/categories.dart';
import 'reminders.dart';

/// Bill reminders through the phone's notifications (Android and iOS).
class NotificationScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _init();

  Future<void> _init() async {
    tz.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Ask for permission when there is a bill to remind, not at launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<void> replaceAll(List<BillReminder> reminders) async {
    await _ready;
    await _plugin.cancelAll();
    if (reminders.isEmpty) return;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true);

    final locale = PlatformDispatcher.instance.locale;
    final l = lookupAppLocalizations(
      AppLocalizations.supportedLocales.firstWhere(
        (s) => s.languageCode == locale.languageCode,
        orElse: () => const Locale('fr'),
      ),
    );
    final lang = l.localeName;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'bills',
        l.billRemindersChannel,
        importance: Importance.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (final r in reminders) {
      final b = r.bill;
      final name = b.note.isNotEmpty ? b.note : categoryLabel(l, b.category);
      try {
        await _plugin.zonedSchedule(
          id: r.id,
          // A local wall-clock time as an exact instant; no DST in Tunisia.
          scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
          notificationDetails: details,
          // A day-before reminder needs no exact alarm permission.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: l.billDueTomorrow(name),
          body: formatAmount(b.millimes, lang),
        );
      } catch (e) {
        debugPrint('bill reminder ${r.id} not scheduled: $e');
      }
    }
  }
}
