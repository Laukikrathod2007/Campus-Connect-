import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/club_application_model.dart';
import '../models/club_model.dart';

class ClubApplicationRepository {
  final SupabaseClient _supabase;
  
  ClubApplicationRepository(this._supabase);
  
  Future<void> submitApplication({
    required String userId,
    required String clubName,
    required String category,
    required String facultyCoordinator,
    required String motivation,
  }) async {
    // Save to club_applications
    await _supabase.from('club_applications').insert({
      'user_id': userId,
      'club_name': clubName,
      'category': category,
      'faculty_coordinator': facultyCoordinator,
      'motivation': motivation,
      'status': 'pending',
    });

    // Also propose to clubs table as pending
    await _supabase.from('clubs').insert({
      'name': clubName,
      'category': category,
      'faculty_coordinator': facultyCoordinator,
      'coordinator_id': userId,
      'status': 'pending',
      'is_active': false,
    });
  }

  Future<List<ClubApplicationModel>> getUserApplications(String userId) async {
    final response = await _supabase
        .from('club_applications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
        
    return response.map((json) => ClubApplicationModel.fromJson(json)).toList();
  }

  Future<List<ClubApplicationModel>> getAllApplications() async {
    final response = await _supabase
        .from('club_applications')
        .select()
        .order('created_at', ascending: false);
        
    return response.map((json) => ClubApplicationModel.fromJson(json)).toList();
  }

  Future<List<ClubApplicationModel>> getPendingApplications() async {
    final response = await _supabase
        .from('club_applications')
        .select('*, users(full_name, email)') // Optionally fetching user details via relation if needed
        .eq('status', 'pending')
        .order('created_at', ascending: false);
        
    return response.map((json) => ClubApplicationModel.fromJson(json)).toList();
  }

  Future<void> approveApplication(ClubApplicationModel application) async {
    // 1. Update application status
    await _supabase
        .from('club_applications')
        .update({'status': 'approved'})
        .eq('id', application.id);

    // 2. Activate club
    await _supabase
        .from('clubs')
        .update({'status': 'approved', 'is_active': true})
        .match({
          'name': application.clubName, 
          'coordinator_id': application.userId,
        });

    // 3. Promote user to club_admin
    await _supabase
        .from('users')
        .update({'role': 'club_admin'})
        .eq('id', application.userId);
  }

  Future<void> rejectApplication(ClubApplicationModel application) async {
    // 1. Update application status
    await _supabase
        .from('club_applications')
        .update({'status': 'rejected'})
        .eq('id', application.id);

    // 2. Delete the proposed club record
    await _supabase
        .from('clubs')
        .delete()
        .match({
          'name': application.clubName, 
          'coordinator_id': application.userId,
          'status': 'pending'
        });
  }
}
