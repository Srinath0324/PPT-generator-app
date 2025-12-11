import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final SupabaseClient _supabase;
  
  AuthRemoteDataSource(this._supabase);
  
  // Sign up with email and password
  Future<UserModel> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Failed to create account');
      }
      
      return UserModel(
        id: response.user!.id,
        email: response.user!.email!,
        createdAt: response.user!.createdAt != null 
            ? DateTime.parse(response.user!.createdAt!)
            : DateTime.now(),
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Failed to sign up: $e');
    }
  }
  
  // Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Failed to sign in');
      }
      
      return UserModel(
        id: response.user!.id,
        email: response.user!.email!,
        createdAt: response.user!.createdAt != null 
            ? DateTime.parse(response.user!.createdAt!)
            : DateTime.now(),
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Failed to sign in: $e');
    }
  }
  
  // Sign out
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }
  
  // Get current user
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _supabase.auth.currentUser;
      
      if (user == null) {
        return null;
      }
      
      return UserModel(
        id: user.id,
        email: user.email!,
        createdAt: user.createdAt != null 
            ? DateTime.parse(user.createdAt!)
            : DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }
  
  // Check if user is signed in
  bool isSignedIn() {
    return _supabase.auth.currentUser != null;
  }
  
  // Listen to auth state changes
  Stream<AuthState> get authStateChanges {
    return _supabase.auth.onAuthStateChange;
  }
}
