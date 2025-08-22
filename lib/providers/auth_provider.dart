import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:authnest/supabase/supabase_config.dart';
import 'package:authnest/models/auth_state.dart';

class AuthNotifier extends StateNotifier<AuthAppState> {
  AuthNotifier() : super(const AuthAppState()) {
    _initializeAuth();
  }
  
  void _initializeAuth() {
    final currentUser = SupabaseAuth.currentUser;
    state = state.copyWith(user: currentUser);
    
    // Listen to auth state changes
    SupabaseAuth.authStateChanges.listen((data) {
      state = state.copyWith(
        user: data.session?.user,
        isLoading: false,
      );
    });
  }
  
  Future<bool> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      
      final response = await SupabaseAuth.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      
      state = state.copyWith(isLoading: false);
      return response.user != null;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
      return false;
    }
  }
  
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      
      final response = await SupabaseAuth.signIn(
        email: email,
        password: password,
      );
      
      state = state.copyWith(isLoading: false);
      return response.user != null;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
      return false;
    }
  }
  
  Future<void> signOut() async {
    try {
      state = state.copyWith(isLoading: true);
      await SupabaseAuth.signOut();
      state = state.copyWith(isLoading: false);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }
  
  Future<bool> resetPassword(String email) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      
      await SupabaseAuth.resetPassword(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
      return false;
    }
  }
  
  void clearError() {
    state = state.clearError();
  }
}

// Riverpod providers
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthAppState>(
  (ref) => AuthNotifier(),
);

// Convenience providers for specific state properties
final userProvider = Provider<User?>((ref) {
  return ref.watch(authNotifierProvider).user;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isAuthenticated;
});

final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isLoading;
});

final errorMessageProvider = Provider<String?>((ref) {
  return ref.watch(authNotifierProvider).errorMessage;
});