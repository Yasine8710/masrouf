import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Passed at build time: flutter run --dart-define-from-file=config/dev.json
const _url = String.fromEnvironment('SUPABASE_URL');
const _key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

/// False in tests and keyless builds: the app then keeps data on the
/// device only and skips the login screen.
const supabaseConfigured = _url != '' && _key != '';

Future<void> initSupabase() async {
  if (supabaseConfigured) {
    await Supabase.initialize(url: _url, publishableKey: _key);
  }
}

/// The signed-in user's id; null when signed out or without a backend.
final userIdProvider = StreamProvider<String?>((ref) async* {
  if (!supabaseConfigured) {
    yield null;
    return;
  }
  final auth = Supabase.instance.client.auth;
  yield auth.currentUser?.id;
  yield* auth.onAuthStateChange.map((s) => s.session?.user.id);
});

/// The database for the signed-in user's data, or null to keep data in
/// memory. Stores watch this, so they reload on sign in and sign out.
final dbProvider = Provider<SupabaseClient?>(
  (ref) =>
      ref.watch(userIdProvider).value == null ? null : Supabase.instance.client,
);
