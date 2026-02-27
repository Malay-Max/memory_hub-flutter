import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Provides the global Supabase client
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// A stream provider that listens to Supabase auth state changes
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

// Provides the current user, or null if unauthenticated
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider).value;
  if (authState != null) {
    return authState.session?.user;
  }
  return ref.read(supabaseClientProvider).auth.currentUser;
});

// Authentication methods provider
final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref.watch(supabaseClientProvider));
});

class AuthController {
  final SupabaseClient _supabase;

  AuthController(this._supabase);

  Future<void> signInWithEmail(String email, String password) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );
    if (response.user == null) {
      throw const AuthException('Sign up failed');
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
