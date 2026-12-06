import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/supabase.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/pill_nav.dart';

import 'package:intl/intl.dart';

import 'features/auth/auth.dart';
import 'features/auth/login_screen.dart';
import 'features/budgets/budgets_screen.dart';
import 'features/dashboard/afford_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/envelopes/envelopes_screen.dart';
import 'features/more/more_screen.dart';
import 'features/pet/pet_screen.dart';
import 'features/recurring/recurring_form_screen.dart';
import 'features/recurring/recurring_screen.dart';
import 'features/reminders/reminders.dart';
import 'features/shared/shared_screen.dart';
import 'features/sms/sms_parser.dart';
import 'features/student/student_screen.dart';
import 'features/transactions/transaction_form_screen.dart';
import 'features/transactions/transactions_screen.dart';
import 'features/wrapped/wrapped_screen.dart';
import 'l10n/generated/app_localizations.dart';

final _root = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authOn = ref.read(authApiProvider).enabled;
  // Re-runs the redirect on sign in and sign out without rebuilding the router.
  final user = ValueNotifier(ref.read(userIdProvider));
  ref.listen(userIdProvider, (_, next) => user.value = next);
  ref.onDispose(user.dispose);
  return GoRouter(
    navigatorKey: _root,
    refreshListenable: user,
    redirect: (context, state) {
      // Still loading the saved session: stay put rather than flash login.
      if (!authOn || user.value.isLoading) return null;
      final atLogin = state.matchedLocation == '/login';
      if (user.value.value == null) return atLogin ? null : '/login';
      return atLogin ? '/' : null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      // The four tabs. Everything else opens full screen over them.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => PillNavShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _root,
                    builder: (context, state) => TransactionFormScreen(
                      note: switch (state.extra) {
                        final String s => s,
                        _ => null,
                      },
                      prefill: switch (state.extra) {
                        final ParsedSms p => p,
                        _ => null,
                      },
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _root,
                    builder: (context, state) =>
                        TransactionFormScreen(id: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/budgets',
                builder: (context, state) => const BudgetsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/pet', builder: (context, state) => const PetScreen()),
      GoRoute(
        path: '/afford',
        builder: (context, state) => const AffordScreen(),
      ),
      GoRoute(
        path: '/wrapped',
        builder: (context, state) => const WrappedScreen(),
      ),
      GoRoute(
        path: '/student',
        builder: (context, state) => const StudentScreen(),
      ),
      GoRoute(
        path: '/shared',
        builder: (context, state) => const SharedScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                SharedBudgetScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/envelopes',
        builder: (context, state) => const EnvelopesScreen(),
      ),
      GoRoute(
        path: '/recurring',
        builder: (context, state) => const RecurringScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const RecurringFormScreen(),
          ),
        ],
      ),
    ],
  );
});

/// The phone's language if we have it, else French.
Locale resolveLocale(Locale? device, Iterable<Locale> supported) =>
    supported.firstWhere(
      (l) => l.languageCode == device?.languageCode,
      orElse: () => const Locale('fr'),
    );

class MasroufApp extends ConsumerWidget {
  const MasroufApp({super.key, this.locale});

  /// Forces a language (tests, a future in-app setting). Null = the phone's.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSyncProvider); // keeps bill reminders in step
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui's own delegates: the generated list still points at the
      // SDK copies, which the material_ui MaterialApp does not look up.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      localeResolutionCallback: resolveLocale,
      // Theme depends on the language (Arabic font), so build it per locale.
      builder: (context, child) {
        // Dates use Western digits in Arabic too, like amounts.
        DateFormat.useNativeDigitsByDefaultFor('ar', false);
        final l = Localizations.localeOf(context);
        final dark =
            MediaQuery.platformBrightnessOf(context) == Brightness.dark;
        // Status and nav bar icons follow the light or dark canvas.
        final bars = dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: bars.copyWith(
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: dark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: Theme(
            data: dark ? AppTheme.dark(l) : AppTheme.light(l),
            child: child!,
          ),
        );
      },
      routerConfig: ref.watch(routerProvider),
    );
  }
}
