import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../sms/share_listener.dart';
import 'onboarding_data.dart';
import 'onboarding_screen.dart';

/// Shows onboarding until it is done, then the app in the chosen language.
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key, required this.container, this.saved});

  final ProviderContainer container;
  final OnboardingData? saved;

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late OnboardingData? _data = widget.saved;
  late Locale _locale = resolveLocale(
    PlatformDispatcher.instance.locale,
    AppLocalizations.supportedLocales,
  );

  Future<void> _done(OnboardingData data) async {
    appCurrency = data.currency;
    await saveOnboarding(data);
    await applyStarterBudget(widget.container, data);
    if (mounted) setState(() => _data = data);
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) {
      return ShareListener(child: MasroufApp(locale: Locale(data.language)));
    }
    return MaterialApp(
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.light(_locale),
      darkTheme: AppTheme.dark(_locale),
      home: OnboardingScreen(
        onLanguage: (code) => setState(() => _locale = Locale(code)),
        onDone: _done,
      ),
    );
  }
}
