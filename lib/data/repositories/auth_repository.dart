import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthRepository {
  final SupabaseClient _supabase;
  
  AuthRepository(this._supabase);
  
  // Sign up
  Future<User?> signUp({
    required String email,
    required String password,
    required String fullName,
    String? department,
    int? year,
    String? rollNumber,
    String role = 'student',
  }) async {
    final AuthResponse response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        if (department != null) 'department': department,
        if (year != null) 'year': year,
        if (rollNumber != null) 'roll_number': rollNumber,
        'role': role,
      },
    );
    
    if (response.user != null) {
      // Create user profile in users table if it doesn't auto-create via triggers
      await _supabase.from('users').upsert({
        'id': response.user!.id,
        'email': email,
        'full_name': fullName,
        'department': department,
        'year': year,
        'roll_number': rollNumber,
        'role': role,
        'is_active': true,
      });
    }
    
    return response.user;
  }
  
  // Sign in
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    final AuthResponse response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response.user;
  }
  
  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
  
  // Get current user
  User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }
  
  // Listen to auth state changes
  Stream<AuthState> authStateChanges() {
    return _supabase.auth.onAuthStateChange;
  }

  // Get full user model
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .single();
      
      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
