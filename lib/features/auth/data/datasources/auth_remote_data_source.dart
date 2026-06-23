import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserProfileModel> login({
    required String email,
    required String password,
  });

  Future<UserProfileModel> signup({
    required String email,
    required String password,
    required String fullName,
  });

  Future<void> forgotPassword({
    required String email,
  });

  Future<void> logout();

  Future<void> signInWithGoogle();

  Future<UserProfileModel> getCurrentProfile();

  Future<UserProfileModel> updateProfile(UserProfileModel profile);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient supabaseClient;

  AuthRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<UserProfileModel> login({
    required String email,
    required String password,
  }) async {
    final response = await supabaseClient.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw const AuthException("Login failed. User session is null.");
    }

    return _fetchProfile(response.user!.id, response.user!.email ?? email);
  }

  @override
  Future<UserProfileModel> signup({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await supabaseClient.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
      },
    );

    if (response.user == null) {
      throw const AuthException("Sign up failed. User session is null.");
    }

    // Wait 500ms to allow postgres trigger to finish executing profile creation
    await Future.delayed(const Duration(milliseconds: 500));

    return _fetchProfile(response.user!.id, response.user!.email ?? email);
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    await supabaseClient.auth.resetPasswordForEmail(
      email,
      redirectTo: 'io.supabase.heyfriend://reset-callback',
    );
  }

  @override
  Future<void> logout() async {
    await supabaseClient.auth.signOut();
  }

  @override
  Future<void> signInWithGoogle() async {
    await supabaseClient.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : 'io.supabase.heyfriend://login-callback',
    );
  }

  @override
  Future<UserProfileModel> getCurrentProfile() async {
    final user = supabaseClient.auth.currentUser;
    if (user == null) {
      throw const AuthException("No active session found.");
    }
    return _fetchProfile(user.id, user.email ?? '');
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    try {
      final response = await supabaseClient
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id)
          .select()
          .single();
      
      return UserProfileModel.fromJson(response, profile.email);
    } catch (e) {
      // If table is missing, update fails, or custom settings, return as-is to avoid crashing
      return profile;
    }
  }

  Future<UserProfileModel> _fetchProfile(String id, String email) async {
    try {
      final response = await supabaseClient
          .from('profiles')
          .select()
          .eq('id', id)
          .maybeSingle();
      
      if (response != null) {
        return UserProfileModel.fromJson(response, email);
      }
      
      // Fallback: If profile row doesn't exist, create it manually
      return await _createProfileManually(id, email);
    } catch (e) {
      // If query fails (e.g. table cache / schema missing / RLS error)
      try {
        return await _createProfileManually(id, email);
      } catch (insertError) {
        // Fallback: Return a default model to prevent crashes
        return UserProfileModel(
          id: id,
          email: email,
          fullName: email.split('@').first,
          profileCompletionStatus: 0,
        );
      }
    }
  }

  Future<UserProfileModel> _createProfileManually(String id, String email) async {
    final defaultName = email.split('@').first;
    final insertResponse = await supabaseClient
        .from('profiles')
        .insert({
          'id': id,
          'full_name': defaultName,
          'profile_completion_status': 0,
        })
        .select()
        .single();
    return UserProfileModel.fromJson(insertResponse, email);
  }
}
