import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthDataSource {
  // ✅ Lazy getter that only accesses Supabase when actually needed
  SupabaseClient get _client {
    if (!Supabase.instance.isInitialized) {
      throw Exception('Supabase not initialized yet');
    }
    return Supabase.instance.client;
  }

  AuthDataSource();
  
  // Sign up with email and password
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    String role = 'customer',
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'role': role,
        },
      );
      
      if (response.user == null) {
        throw Exception('Sign up failed');
      }
      
      // Fetch the created profile
      final profile = await getProfile(response.user!.id);
      return profile;
    } catch (e) {
      throw Exception('Sign up failed: $e');
    }
  }
  
  // Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Sign in failed');
      }
      
      final profile = await getProfile(response.user!.id);
      return profile;
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }
  
  // Sign out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }
  
  // Get current user profile
  Future<UserModel> getProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      
      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get profile: $e');
    }
  }
  
  // Update profile
  Future<UserModel> updateProfile({
    required String userId,
    String? fullName,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (fullName != null) updates['full_name'] = fullName;
      
      await _client
          .from('profiles')
          .update(updates)
          .eq('id', userId);
      
      return getProfile(userId);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }
  
  // Get current user (returns null if not authenticated)
  User? getCurrentUser() {
    try {
      return _client.auth.currentUser;
    } catch (e) {
      return null;
    }
  }
  
  // Check if user is authenticated
  bool isAuthenticated() {
    return getCurrentUser() != null;
  }
  
  // Listen to auth state changes
  Stream<AuthState> get authStateChanges {
    try {
      return _client.auth.onAuthStateChange;
    } catch (e) {
      // If client isn't ready, return an empty stream
      return const Stream.empty();
    }
  }
}