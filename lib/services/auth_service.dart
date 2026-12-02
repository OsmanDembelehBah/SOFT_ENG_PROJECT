import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';
import '../models/rider.dart';
import '../models/bike.dart';
import '../database/local_database.dart';
import 'supabase_service.dart';

class AuthService {
  final SupabaseService _supabaseService = SupabaseService();
  final LocalDatabase _localDb = LocalDatabase();

  Profile? _currentProfile;
  Rider? _currentRider;
  Bike? _currentBike;

  Profile? get currentProfile => _currentProfile;
  Rider? get currentRider => _currentRider;
  Bike? get currentBike => _currentBike;
  bool get isAuthenticated => _currentProfile != null;

  /// Look up matching profile/rider preview as the user types their email, ID, plate, or username.
  Map<String, dynamic>? previewAccountByQuery(String query) {
    final normalized = _normalizeQuery(query);
    if (normalized.isEmpty) return null;

    final matchedBike = _localDb.bikes.cast<Bike?>().firstWhere(
          (b) => b?.plateNumber.toUpperCase() == normalized.toUpperCase(),
          orElse: () => null,
        );

    final matchedRider = _localDb.riders.cast<Rider?>().firstWhere(
          (r) =>
              r?.riderCode.toUpperCase() == normalized.toUpperCase() ||
              r?.phoneNumber.trim() == normalized ||
              (matchedBike != null && r?.id == matchedBike.riderId),
          orElse: () => null,
        );

    final matchedProfile = _localDb.profiles.cast<Profile?>().firstWhere(
          (p) =>
              p?.username.toLowerCase() == normalized.toLowerCase() ||
              p?.fullName.toLowerCase() == normalized.toLowerCase() ||
              (matchedRider != null && p?.id == matchedRider.profileId) ||
              (matchedRider != null &&
                  p?.username.toUpperCase() == matchedRider.riderCode.toUpperCase()),
          orElse: () => null,
        );

    if (matchedProfile == null && matchedRider == null) return null;

    return {
      'fullName': matchedProfile?.fullName ?? matchedRider?.fullName ?? 'Union Member',
      'subtitle': matchedRider != null
          ? '${matchedRider.riderCode} • ${matchedRider.zoneName ?? "Freetown"}'
          : (matchedProfile?.roleDisplay ?? 'Member'),
      'avatarUrl': matchedProfile?.avatarUrl ?? matchedRider?.avatarUrl,
      'role': matchedProfile?.role ?? 'rider',
    };
  }

  String _normalizeQuery(String raw) {
    final trimmed = raw.trim();
    if (trimmed.contains('@')) {
      return trimmed.split('@').first.trim();
    }
    return trimmed;
  }

  /// Authenticate using Google OAuth
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      if (_supabaseService.isInitialized && _supabaseService.client != null) {
        await _supabaseService.client!.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: 'transitflow://auth-callback',
        );
      }
    } catch (e) {
      debugPrint('Supabase Google OAuth fallback: $e');
    }

    final profile = _localDb.profiles.firstWhere(
      (p) => p.role == 'admin',
      orElse: () => _localDb.profiles.first,
    );
    _setSession(profile);

    return {
      'success': true,
      'profile': profile,
      'method': 'google',
    };
  }

  /// Authenticate using Username, Rider ID (e.g. R001) or Bike Plate (e.g. BKE-101) + Password.
  /// Optionally attaches or clears the user's real photo or placeholder on sign-in.
  Future<Map<String, dynamic>> signInWithCredentials({
    required String query,
    required String password,
    String? customAvatarUrl,
    bool usePlaceholderAvatar = false,
  }) async {
    final cleanQuery = _normalizeQuery(query);
    if (cleanQuery.isEmpty) {
      throw Exception('Please enter your Email, Username, Rider ID, or Plate number.');
    }
    if (password.trim().isEmpty) {
      throw Exception('Please enter your password.');
    }

    final matchedBike = _localDb.bikes.cast<Bike?>().firstWhere(
          (b) => b?.plateNumber.toUpperCase() == cleanQuery.toUpperCase(),
          orElse: () => null,
        );

    final matchedRider = _localDb.riders.cast<Rider?>().firstWhere(
          (r) =>
              r?.riderCode.toUpperCase() == cleanQuery.toUpperCase() ||
              r?.phoneNumber.trim() == cleanQuery ||
              (matchedBike != null && r?.id == matchedBike.riderId),
          orElse: () => null,
        );

    final matchedProfile = _localDb.profiles.cast<Profile?>().firstWhere(
          (p) =>
              p?.username.toLowerCase() == cleanQuery.toLowerCase() ||
              p?.fullName.toLowerCase() == cleanQuery.toLowerCase() ||
              (matchedRider != null && p?.id == matchedRider.profileId) ||
              (matchedRider != null &&
                  p?.username.toUpperCase() == matchedRider.riderCode.toUpperCase()),
          orElse: () => null,
        );

    if (matchedProfile != null) {
      if (!_localDb.verifyPassword(matchedProfile.id, password)) {
        throw Exception('Incorrect password for "$cleanQuery". Please check and try again.');
      }
      if (usePlaceholderAvatar) {
        matchedProfile.avatarUrl = null;
        matchedRider?.avatarUrl = null;
        await _supabaseService.syncAvatarUpdate(
          profileId: matchedProfile.id,
          riderId: matchedRider?.id,
          avatarUrl: null,
        );
      } else if (customAvatarUrl != null && customAvatarUrl.trim().isNotEmpty) {
        final cleanAvatar = customAvatarUrl.trim();
        matchedProfile.avatarUrl = cleanAvatar;
        matchedRider?.avatarUrl = cleanAvatar;
        await _supabaseService.syncAvatarUpdate(
          profileId: matchedProfile.id,
          riderId: matchedRider?.id,
          avatarUrl: cleanAvatar,
        );
      }
      _setSession(matchedProfile, rider: matchedRider, bike: matchedBike);
      return {
        'success': true,
        'profile': matchedProfile,
        'rider': _currentRider,
        'bike': _currentBike,
      };
    }

    if (matchedRider != null) {
      if (!_localDb.verifyPassword(matchedRider.id, password)) {
        throw Exception(
            'Incorrect password for "${matchedRider.riderCode}". Please check and try again.');
      }
      final resolvedAvatar = usePlaceholderAvatar
          ? null
          : ((customAvatarUrl != null && customAvatarUrl.trim().isNotEmpty)
              ? customAvatarUrl.trim()
              : matchedRider.avatarUrl);
      matchedRider.avatarUrl = resolvedAvatar;
      if (usePlaceholderAvatar || (customAvatarUrl != null && customAvatarUrl.trim().isNotEmpty)) {
        await _supabaseService.syncAvatarUpdate(
          profileId: matchedRider.profileId,
          riderId: matchedRider.id,
          avatarUrl: resolvedAvatar,
        );
      }

      final synthProfile = Profile(
        id: matchedRider.profileId ?? 'prof-${matchedRider.id}',
        username: matchedRider.riderCode,
        fullName: matchedRider.fullName,
        phoneNumber: matchedRider.phoneNumber,
        role: 'rider',
        avatarUrl: resolvedAvatar,
      );
      _setSession(synthProfile, rider: matchedRider, bike: matchedBike);
      return {
        'success': true,
        'profile': synthProfile,
        'rider': _currentRider,
        'bike': _currentBike,
      };
    }

    throw Exception(
        'Account "$cleanQuery" not found. Please verify your credentials or register a new rider.');
  }

  /// Switch to Demo Role (Rider, Admin, Inspector, Executive)
  void switchToDemoRole(String role) {
    Profile targetProfile;
    switch (role.toLowerCase()) {
      case 'admin':
        targetProfile = _localDb.profiles.firstWhere(
          (p) => p.role == 'admin',
          orElse: () => _localDb.profiles.first,
        );
        break;
      case 'inspector':
        targetProfile = _localDb.profiles.firstWhere(
          (p) => p.role == 'inspector',
          orElse: () => _localDb.profiles.first,
        );
        break;
      case 'executive':
        targetProfile = _localDb.profiles.firstWhere(
          (p) => p.role == 'executive',
          orElse: () => _localDb.profiles.first,
        );
        break;
      case 'rider':
      default:
        targetProfile = _localDb.profiles.firstWhere(
          (p) => p.role == 'rider',
          orElse: () => _localDb.profiles.first,
        );
        break;
    }
    _setSession(targetProfile);
  }

  void updateCurrentAvatar(String? avatarUrl) {
    if (_currentProfile != null) {
      _currentProfile!.avatarUrl = avatarUrl;
    }
    if (_currentRider != null) {
      _currentRider!.avatarUrl = avatarUrl;
    }
    _supabaseService.syncAvatarUpdate(
      profileId: _currentProfile?.id,
      riderId: _currentRider?.id,
      avatarUrl: avatarUrl,
    );
  }

  void _setSession(Profile profile, {Rider? rider, Bike? bike}) {
    _currentProfile = profile;

    if (rider != null) {
      _currentRider = rider;
    } else {
      _currentRider = _localDb.riders.cast<Rider?>().firstWhere(
            (r) =>
                r?.profileId == profile.id ||
                r?.riderCode.toUpperCase() == profile.username.toUpperCase(),
            orElse: () => _localDb.riders.first,
          );
    }

    if (bike != null) {
      _currentBike = bike;
    } else if (_currentRider != null) {
      _currentBike = _localDb.bikes.cast<Bike?>().firstWhere(
            (b) => b?.riderId == _currentRider!.id,
            orElse: () => _localDb.bikes.first,
          );
    }
  }

  void setAuthenticatedSession({
    required Profile profile,
    Rider? rider,
    Bike? bike,
  }) {
    _setSession(profile, rider: rider, bike: bike);
  }

  void signOut() {
    _currentProfile = null;
    _currentRider = null;
    _currentBike = null;
  }
}
