import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/club_model.dart';

class ClubRepository {
  final SupabaseClient _supabase;
  
  ClubRepository(this._supabase);
  
  // Get all clubs with optional filters
  Future<List<ClubModel>> getClubs({
    String? category,
    String? searchQuery,
    int limit = 20,
    int offset = 0,
  }) async {
    PostgrestFilterBuilder<List<Map<String, dynamic>>> query = _supabase
        .from('clubs')
        .select()
        .eq('status', 'approved'); // Changed to match updated DB schema from is_active
    
    if (category != null) {
      query = query.eq('category', category);
    }
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('name', '%$searchQuery%');
    }
    
    final response = await query
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    return response.map((json) => ClubModel.fromJson(json)).toList();
  }

  // Get clubs joined by a user
  Future<List<ClubModel>> getUserClubs(String userId) async {
    final response = await _supabase
        .from('club_members')
        .select('clubs(*)')
        .eq('user_id', userId);
        
    return response
        .map<ClubModel>((row) => ClubModel.fromJson(row['clubs']))
        .toList();
  }

  
  // Get club details
  Future<ClubModel> getClubById(String clubId) async {
    final response = await _supabase
        .from('clubs')
        .select()
        .eq('id', clubId)
        .single();
    
    return ClubModel.fromJson(response);
  }
  
  // Join a club
  Future<void> joinClub(String clubId, String userId) async {
    await _supabase.from('club_members').insert({
      'club_id': clubId,
      'user_id': userId,
      'role': 'member',
    });
  }
  
  // Leave a club
  Future<void> leaveClub(String clubId, String userId) async {
    await _supabase
        .from('club_members')
        .delete()
        .eq('club_id', clubId)
        .eq('user_id', userId);
  }
  
  // Check if user is member
  Future<bool> isUserMember(String clubId, String userId) async {
    final response = await _supabase
        .from('club_members')
        .select()
        .eq('club_id', clubId)
        .eq('user_id', userId)
        .maybeSingle();
    
    return response != null;
  }

  // Get club members
  Future<List<Map<String, dynamic>>> getClubMembers(String clubId) async {
    final response = await _supabase
        .from('club_members')
        .select('role, joined_at, users(id, full_name, email, department)')
        .eq('club_id', clubId)
        .order('joined_at', ascending: false);
        
    return List<Map<String, dynamic>>.from(response);
  }
}
