import 'dart:async';
import 'dart:io';

import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/profile_repository.dart';
import 'package:storefront/features/profiles/domain/user_profile.dart';
import 'package:storefront/utils/app_logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class ProfileRepositoryImpl implements ProfileRepository {
  final supabase.SupabaseClient _supabaseClient;

  ProfileRepositoryImpl({supabase.SupabaseClient? supabaseClient})
    : _supabaseClient = supabaseClient ?? supabase.Supabase.instance.client;

  @override
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final data = await _supabaseClient
          .from('profiles')
          .select('id, full_name, gender')
          .eq('id', userId)
          .maybeSingle();

      return data == null ? null : _mapProfile(data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<UserProfile> updateFullName({
    required String userId,
    required String fullName,
  }) async {
    final normalizedName = fullName.trim();
    if (normalizedName.isEmpty) {
      throw const ProfileException(ProfileExceptionCode.invalidFullName);
    }

    try {
      final data = await _supabaseClient
          .from('profiles')
          .update({'full_name': normalizedName})
          .eq('id', userId)
          .select('id, full_name, gender')
          .single();

      return _mapProfile(data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<UserProfile> updateGender({
    required String userId,
    required ProfileGender gender,
  }) async {
    final value = switch (gender) {
      ProfileGender.female => 'female',
      ProfileGender.male => 'male',
      ProfileGender.other => 'other',
      ProfileGender.preferNotToSay => 'prefer_not_to_say',
    };

    try {
      final data = await _supabaseClient
          .from('profiles')
          .update({'gender': value})
          .eq('id', userId)
          .select('id, full_name, gender')
          .single();

      return _mapProfile(data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  UserProfile _mapProfile(Map<String, dynamic> data) {
    return UserProfile(
      id: data['id'] as String,
      fullName: data['full_name'] as String? ?? '',
      gender: switch (data['gender']) {
        'female' => ProfileGender.female,
        'male' => ProfileGender.male,
        'other' => ProfileGender.other,
        'prefer_not_to_say' => ProfileGender.preferNotToSay,
        _ => null,
      },
    );
  }

  ProfileException _mapException(Object error, StackTrace stackTrace) {
    if (error is SocketException ||
        error is HttpException ||
        error is TimeoutException) {
      return const ProfileException(ProfileExceptionCode.network);
    }

    if (error is supabase.PostgrestException) {
      log.e(
        'Profile database request failed (${error.code})',
        error: error,
        stackTrace: stackTrace,
      );
      switch (error.code) {
        case '401':
        case 'PGRST301':
        case 'PGRST302':
        case 'PGRST303':
          return const ProfileException(ProfileExceptionCode.unauthenticated);
        case '403':
        case '42501':
          return const ProfileException(ProfileExceptionCode.permissionDenied);
        case 'PGRST116':
          return const ProfileException(ProfileExceptionCode.notFound);
        default:
          return const ProfileException(ProfileExceptionCode.unknown);
      }
    }

    log.e(
      'Unexpected profile repository failure',
      error: error,
      stackTrace: stackTrace,
    );
    return const ProfileException(ProfileExceptionCode.unknown);
  }
}
