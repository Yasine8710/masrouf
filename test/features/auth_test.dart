import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/core/supabase.dart';
import 'package:masrouf/features/auth/auth.dart';
import 'package:masrouf/features/auth/login_screen.dart';
import 'package:masrouf/features/dashboard/dashboard_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

/// Stands in for Supabase: signing in pushes a user id like the real
/// auth state stream does.
class FakeAuth extends AuthApi {
  FakeAuth(this.users);

  final StreamController<String?> users;
  final signUps = <String>[];
  bool confirmEmail = false;

  @override
  bool get enabled => true;

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'right1234') throw const AuthException('bad login');
    users.add('u1');
  }

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String locale,
  }) async {
    signUps.add('$email $name $locale');
    if (confirmEmail) return false;
    users.add('u2');
    return true;
  }

  @override
  Future<void> signOut() async => users.add(null);
}

void main() {
  Future<FakeAuth> pump(WidgetTester tester) async {
    final users = StreamController<String?>();
    addTearDown(users.close);
    final auth = FakeAuth(users);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authApiProvider.overrideWithValue(auth),
          userIdProvider.overrideWith((ref) => users.stream),
          dbProvider.overrideWithValue(null), // keep stores local
        ],
        child: const MasroufApp(locale: Locale('en')),
      ),
    );
    users.add(null);
    await tester.pumpAndSettle();
    return auth;
  }

  Future<void> fill(WidgetTester tester, String label, String text) =>
      tester.enterText(find.widgetWithText(TextFormField, label), text);

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  test('password rule matches the server', () {
    expect(strongPassword('abcd1234'), isTrue);
    expect(strongPassword('abc123'), isFalse); // too short
    expect(strongPassword('abcdefgh'), isFalse); // no digit
    expect(strongPassword('12345678'), isFalse); // no letter
  });

  testWidgets('signed out goes to login; log in, then log out', (tester) async {
    // A phone-sized screen, so the whole More list fits.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pump(tester);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tap(tester, find.widgetWithText(FilledButton, 'Log in'));
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await fill(tester, 'Email', 'amine@masrouf.test');
    await fill(tester, 'Password', 'wrong1234');
    await tap(tester, find.widgetWithText(FilledButton, 'Log in'));
    expect(find.text('Wrong email or password'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);

    await fill(tester, 'Password', 'right1234');
    await tap(tester, find.widgetWithText(FilledButton, 'Log in'));
    expect(find.byType(DashboardScreen), findsOneWidget);

    await tap(tester, find.text('More'));
    await tap(tester, find.text('Log out'));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('sign up checks the password and sends name and language', (
    tester,
  ) async {
    final auth = await pump(tester);
    await tap(tester, find.text('No account? Sign up'));
    await fill(tester, 'Your name', 'Amine');
    await fill(tester, 'Email', 'amine@masrouf.test');
    await fill(tester, 'Password', 'short1');
    await tap(tester, find.widgetWithText(FilledButton, 'Sign up'));
    expect(auth.signUps, isEmpty);

    await fill(tester, 'Password', 'longer1234');
    await tap(tester, find.widgetWithText(FilledButton, 'Sign up'));
    expect(auth.signUps, ['amine@masrouf.test Amine en']);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('sign up with email confirmation asks to check email', (
    tester,
  ) async {
    final auth = await pump(tester)
      ..confirmEmail = true;
    await tap(tester, find.text('No account? Sign up'));
    await fill(tester, 'Your name', 'Leila');
    await fill(tester, 'Email', 'leila@masrouf.test');
    await fill(tester, 'Password', 'longer1234');
    await tap(tester, find.widgetWithText(FilledButton, 'Sign up'));
    expect(auth.signUps, hasLength(1));
    expect(
      find.text(
        'Confirm your account with the link we emailed you, then log in.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
