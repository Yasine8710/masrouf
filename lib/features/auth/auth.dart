import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase.dart';

/// Supabase email auth. Behind [authApiProvider] so widget tests swap in a
/// fake; the signed-in user itself comes from `userIdProvider`.
class AuthApi {
  const AuthApi();

  /// False without a backend: no login screen, data stays on the device.
  bool get enabled => supabaseConfigured;

  GoTrueClient get _auth => Supabase.instance.client.auth;

  Future<void> signIn(String email, String password) =>
      _auth.signInWithPassword(email: email, password: password);

  /// True when signed in right away, false when the email must be
  /// confirmed first (hosted project).
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String locale,
  }) async {
    final r = await _auth.signUp(
      email: email,
      password: password,
      // Read by the on_auth_user_created trigger to fill the profile.
      data: {'display_name': name, 'locale': locale},
      emailRedirectTo: 'masrouf://login-callback',
    );
    return r.session != null;
  }

  Future<void> signOut() => _auth.signOut();
}

final authApiProvider = Provider<AuthApi>((ref) => const AuthApi());

/// Matches the server rule: at least 8 characters, letters and digits.
bool strongPassword(String p) =>
    p.length >= 8 &&
    p.contains(RegExp(r'[A-Za-z]')) &&
    p.contains(RegExp(r'\d'));
