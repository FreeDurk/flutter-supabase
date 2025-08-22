import 'package:supabase_flutter/supabase_flutter.dart';

class AuthAppState {
  final User? user;
  final bool isLoading;
  final String? errorMessage;
  
  const AuthAppState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });
  
  bool get isAuthenticated => user != null;
  
  AuthAppState copyWith({
    User? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthAppState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
  
  AuthAppState clearError() {
    return copyWith(errorMessage: null);
  }
}