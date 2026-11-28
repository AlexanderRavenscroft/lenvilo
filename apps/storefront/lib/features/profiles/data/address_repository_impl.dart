import 'dart:async';
import 'dart:io';

import 'package:storefront/features/profiles/domain/address_repository.dart';
import 'package:storefront/features/profiles/domain/profile_exception.dart';
import 'package:storefront/features/profiles/domain/user_address.dart';
import 'package:lenvilo_logging/lenvilo_logging.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class AddressRepositoryImpl implements AddressRepository {
  final _supabaseClient = supabase.Supabase.instance.client;
  static const _addressColumns =
      'id, recipient_name, phone_number, address_line_1, '
      'address_line_2, city, state, postal_code, country_code';

  @override
  Future<List<UserAddress>> getAddresses(String userId) async {
    _requireUser(userId);
    try {
      final data = await _supabaseClient
          .from('addresses')
          .select(_addressColumns)
          .eq('user_id', userId)
          .order('created_at', ascending: true)
          .order('id', ascending: true);
      return data.map(_mapAddress).toList(growable: false);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<UserAddress> saveAddress({
    required String userId,
    required UserAddress address,
  }) async {
    _requireUser(userId);
    final countryCode = address.countryCode.trim().toUpperCase();
    if (address.recipientName.trim().isEmpty ||
        address.phoneNumber.trim().isEmpty ||
        address.addressLine1.trim().isEmpty ||
        address.city.trim().isEmpty ||
        !RegExp(r'^[A-Z]{2}$').hasMatch(countryCode)) {
      throw const ProfileException(ProfileExceptionCode.invalidAddress);
    }
    final values = {
      'recipient_name': address.recipientName.trim(),
      'phone_number': address.phoneNumber.trim(),
      'address_line_1': address.addressLine1.trim(),
      'address_line_2': _optionalText(address.addressLine2),
      'city': address.city.trim(),
      'state': _optionalText(address.state),
      'postal_code': _optionalText(address.postalCode),
      'country_code': countryCode,
    };
    try {
      final id = address.id;
      final data = id == null
          ? await _supabaseClient
                .from('addresses')
                .insert({...values, 'user_id': userId})
                .select(_addressColumns)
                .single()
          : await _supabaseClient
                .from('addresses')
                .update(values)
                .eq('id', id)
                .eq('user_id', userId)
                .select(_addressColumns)
                .single();
      return _mapAddress(data);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  @override
  Future<void> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    _requireUser(userId);
    try {
      await _supabaseClient
          .from('addresses')
          .delete()
          .eq('id', addressId)
          .eq('user_id', userId)
          .select('id')
          .single();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapException(error, stackTrace), stackTrace);
    }
  }

  void _requireUser(String userId) {
    if (_supabaseClient.auth.currentUser?.id != userId) {
      throw const ProfileException(ProfileExceptionCode.unauthenticated);
    }
  }

  String? _optionalText(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  UserAddress _mapAddress(Map<String, dynamic> data) => UserAddress(
    id: data['id'] as String,
    recipientName: data['recipient_name'] as String,
    phoneNumber: data['phone_number'] as String,
    addressLine1: data['address_line_1'] as String,
    addressLine2: data['address_line_2'] as String?,
    city: data['city'] as String,
    state: data['state'] as String?,
    postalCode: data['postal_code'] as String?,
    countryCode: data['country_code'] as String,
  );

  ProfileException _mapException(Object error, StackTrace stackTrace) {
    if (error is SocketException ||
        error is HttpException ||
        error is TimeoutException) {
      return const ProfileException(ProfileExceptionCode.network);
    }
    if (error is supabase.PostgrestException) {
      log.e(
        'Address database request failed (${error.code})',
        error: error,
        stackTrace: stackTrace,
      );
      return ProfileException(switch (error.code) {
        '401' ||
        'PGRST301' ||
        'PGRST302' ||
        'PGRST303' => ProfileExceptionCode.unauthenticated,
        '403' || '42501' => ProfileExceptionCode.permissionDenied,
        'PGRST116' => ProfileExceptionCode.notFound,
        _ => ProfileExceptionCode.unknown,
      });
    }
    log.e(
      'Unexpected address repository failure',
      error: error,
      stackTrace: stackTrace,
    );
    return const ProfileException(ProfileExceptionCode.unknown);
  }
}
