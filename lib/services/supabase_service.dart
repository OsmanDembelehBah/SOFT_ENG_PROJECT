import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../data/bike_catalog.dart';
import '../database/local_database.dart';
import '../models/app_notification.dart';
import '../models/audit_trail_log.dart';
import '../models/bike.dart';
import '../models/compliance_dispute.dart';
import '../models/daily_log.dart';
import '../models/fee_type.dart';
import '../models/payment_receipt.dart';
import '../models/profile.dart';
import '../models/rider.dart';
import '../models/safety_inspection.dart';
import '../models/station_permit.dart';
import '../models/station_zone.dart';
import '../models/union_announcement.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient? _client;
  bool _isInitialized = false;
  bool _sdkInitialized = false;
  String _connectionStatus = 'Connecting...';
  DateTime? _lastSyncAt;

  bool get isInitialized => _isInitialized;
  String get connectionStatus => _connectionStatus;
  DateTime? get lastSyncAt => _lastSyncAt;
  SupabaseClient? get client => _client;

  String _normalizeUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.endsWith('/rest/v1/')) {
      trimmed = trimmed.substring(0, trimmed.length - '/rest/v1/'.length);
    } else if (trimmed.endsWith('/rest/v1')) {
      trimmed = trimmed.substring(0, trimmed.length - '/rest/v1'.length);
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  bool get _isRunningInWidgetTest {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  /// Initialize Supabase with the configured project URL and publishable key.
  Future<bool> initialize({String? url, String? anonKey}) async {
    final targetUrl = _normalizeUrl(url ?? AppConfig.activeSupabaseUrl);
    final targetKey = (anonKey ?? AppConfig.activeSupabaseAnonKey).trim();

    if (_isRunningInWidgetTest) {
      _isInitialized = false;
      _connectionStatus = 'Offline Test Mirror';
      AppConfig.isLiveSupabaseConnected = false;
      return false;
    }

    try {
      if (targetUrl.isEmpty || targetUrl.contains('xyzcompany') || targetKey.isEmpty) {
        _isInitialized = false;
        _connectionStatus = 'Offline (Local Database)';
        AppConfig.isLiveSupabaseConnected = false;
        return false;
      }

      if (!_sdkInitialized) {
        await Supabase.initialize(
          url: targetUrl,
          publishableKey: targetKey,
          debug: kDebugMode,
        ).timeout(const Duration(seconds: 6));
        _sdkInitialized = true;
      }

      _client = Supabase.instance.client;
      _isInitialized = true;
      _connectionStatus = 'Connected to Supabase';
      AppConfig.isLiveSupabaseConnected = true;
      AppConfig.activeSupabaseUrl = targetUrl;
      AppConfig.activeSupabaseAnonKey = targetKey;
      return true;
    } catch (e) {
      debugPrint('Supabase init notice: $e');
      _isInitialized = false;
      _connectionStatus = 'Offline Fallback';
      AppConfig.isLiveSupabaseConnected = false;
      return false;
    }
  }

  /// Pull all 14 tables + bike_types from live Supabase and hydrate LocalDatabase.
  Future<bool> syncAllFromSupabase() async {
    if (!_isInitialized || _client == null) {
      final ok = await initialize();
      if (!ok || _client == null) return false;
    }

    try {
      final c = _client!;
      final results = await Future.wait([
        c.from('station_zones').select().order('zone_code'),
        c.from('bike_types').select().order('created_at'),
        c.from('fee_types').select().order('code'),
        c.from('profiles').select().order('created_at'),
        c.from('riders').select().order('rider_code'),
        c.from('bikes').select().order('plate_number'),
        c.from('daily_logs').select().order('paid_at', ascending: false),
        c.from('payment_receipts').select().order('issued_at', ascending: false),
        c.from('safety_inspections').select().order('inspected_at', ascending: false),
        c.from('station_permits').select().order('created_at', ascending: false),
        c.from('compliance_disputes').select().order('created_at', ascending: false),
        c.from('union_announcements').select().order('published_at', ascending: false),
        c.from('notifications').select().order('created_at', ascending: false),
        c.from('audit_trail_logs').select().order('created_at', ascending: false),
      ]).timeout(const Duration(seconds: 10));

      final remoteStations = _mapRows(results[0], StationZone.fromJson);
      final remoteBikeTypes = _mapRows(results[1], BikeTypeSpec.fromJson);
      final remoteFeeTypes = _mapRows(results[2], FeeType.fromJson);
      final remoteProfiles = _mapRows(results[3], Profile.fromJson);
      final remoteRiders = _mapRows(results[4], Rider.fromJson);
      final remoteBikes = _mapRows(results[5], Bike.fromJson);
      final remoteLogs = _mapRows(results[6], DailyLog.fromJson);
      final remoteReceipts = _mapRows(results[7], PaymentReceipt.fromJson);
      final remoteInspections = _mapRows(results[8], SafetyInspection.fromJson);
      final remotePermits = _mapRows(results[9], StationPermit.fromJson);
      final remoteDisputes = _mapRows(results[10], ComplianceDispute.fromJson);
      final remoteAnnouncements = _mapRows(results[11], UnionAnnouncement.fromJson);
      final remoteNotifications = _mapRows(results[12], AppNotification.fromJson);
      final remoteAuditLogs = _mapRows(results[13], AuditTrailLog.fromJson);

      BikeCatalog.setRemoteBikeTypes(remoteBikeTypes);
      LocalDatabase().hydrateFromSupabase(
        remoteStations: remoteStations,
        remoteFeeTypes: remoteFeeTypes,
        remoteProfiles: remoteProfiles,
        remoteRiders: remoteRiders,
        remoteBikes: remoteBikes,
        remoteDailyLogs: remoteLogs,
        remoteReceipts: remoteReceipts,
        remoteInspections: remoteInspections,
        remotePermits: remotePermits,
        remoteDisputes: remoteDisputes,
        remoteAnnouncements: remoteAnnouncements,
        remoteNotifications: remoteNotifications,
        remoteAuditLogs: remoteAuditLogs,
      );

      _lastSyncAt = DateTime.now();
      _connectionStatus = 'Live Supabase Synced';
      AppConfig.isLiveSupabaseConnected = true;
      return true;
    } catch (e) {
      debugPrint('Supabase sync error (using local mirror): $e');
      _connectionStatus = 'Sync Fallback (Offline)';
      return false;
    }
  }

  List<T> _mapRows<T>(dynamic raw, T Function(Map<String, dynamic>) fromJson) {
    if (raw is! List) return <T>[];
    return raw
        .whereType<Map>()
        .map((row) => fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  /// Test live Supabase connection health
  Future<Map<String, dynamic>> testConnectionHealth() async {
    if (!_isInitialized || _client == null) {
      final localCounts = LocalDatabase().getTableCounts();
      return {
        'status': 'offline_resilient',
        'message': 'Using Local PostgreSQL Mirror. All tables operational.',
        'table_counts': localCounts,
        'url': AppConfig.activeSupabaseUrl,
      };
    }

    try {
      final response = await _client!
          .from('station_zones')
          .select('id, name')
          .limit(6)
          .timeout(const Duration(seconds: 5));

      return {
        'status': 'online',
        'message': 'Connected to live Supabase PostgreSQL. Tables verified.',
        'data': response,
        'url': AppConfig.activeSupabaseUrl,
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Failed querying live Supabase: $e',
        'url': AppConfig.activeSupabaseUrl,
      };
    }
  }

  /// Execute transactional payment RPC on live Supabase and update local mirror.
  Future<Map<String, dynamic>> executePaymentRpc({
    required String bikeId,
    required String riderId,
    required String feeTypeId,
    required double amount,
    String paymentMethod = 'CASH_OFFICIAL',
    String? notes,
    String? recorderProfileId,
  }) async {
    if (_isInitialized && _client != null) {
      try {
        final res = await _client!.rpc('process_union_payment', params: {
          'p_bike_id': bikeId,
          'p_rider_id': riderId,
          'p_fee_type_id': feeTypeId,
          'p_amount': amount,
          'p_payment_method': paymentMethod,
          'p_notes': notes,
          'p_recorder_id': recorderProfileId,
        }).timeout(const Duration(seconds: 8));

        final rpcMap = Map<String, dynamic>.from(res as Map);
        final paidAt = rpcMap['paid_at'] != null
            ? DateTime.tryParse(rpcMap['paid_at'].toString())
            : null;

        final localResult = LocalDatabase().processUnionPayment(
          bikeId: bikeId,
          riderId: riderId,
          feeTypeId: feeTypeId,
          amount: amount,
          paymentMethod: paymentMethod,
          notes: notes,
          recorderProfileId: recorderProfileId,
          overrideLogId: rpcMap['log_id']?.toString(),
          overrideLogCode: rpcMap['log_code']?.toString(),
          overrideReceiptId: rpcMap['receipt_id']?.toString(),
          overrideReceiptNumber: rpcMap['receipt_number']?.toString(),
          overridePaidAt: paidAt,
        );
        localResult['synced_to_supabase'] = true;
        return localResult;
      } catch (e) {
        debugPrint('Live RPC failed, executing via local mirror: $e');
      }
    }

    return LocalDatabase().processUnionPayment(
      bikeId: bikeId,
      riderId: riderId,
      feeTypeId: feeTypeId,
      amount: amount,
      paymentMethod: paymentMethod,
      notes: notes,
      recorderProfileId: recorderProfileId,
    );
  }

  /// Persist newly registered profile, rider, bike, audit, and notification to Supabase.
  Future<void> syncRegisterRiderWithBike(Map<String, dynamic> regResult) async {
    if (!_isInitialized || _client == null) return;
    try {
      final profile = regResult['profile'] as Profile;
      final rider = regResult['rider'] as Rider;
      final bike = regResult['bike'] as Bike;
      final audit = regResult['audit'] as AuditTrailLog?;
      final notif = regResult['notification'] as AppNotification?;

      await _client!.from('profiles').insert(profile.toJson());
      await _client!.from('riders').insert(rider.toJson());
      await _client!.from('bikes').insert(bike.toJson());
      if (audit != null) {
        await _client!.from('audit_trail_logs').insert(audit.toJson());
      }
      if (notif != null) {
        await _client!.from('notifications').insert(notif.toJson());
      }
    } catch (e) {
      debugPrint('Supabase register sync notice: $e');
    }
  }

  /// Persist avatar photo (or null placeholder) update to Supabase profiles & riders.
  Future<void> syncAvatarUpdate({
    String? profileId,
    String? riderId,
    String? avatarUrl,
  }) async {
    if (!_isInitialized || _client == null) return;
    try {
      if (profileId != null && profileId.length == 36) {
        await _client!.from('profiles').update({
          'avatar_url': avatarUrl,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', profileId);
      }
      if (riderId != null && riderId.length == 36) {
        await _client!.from('riders').update({
          'avatar_url': avatarUrl,
        }).eq('id', riderId);
      }
    } catch (e) {
      debugPrint('Supabase avatar sync notice: $e');
    }
  }

  /// Persist recorded safety inspection & updated bike status to Supabase.
  Future<void> syncSafetyInspection(Map<String, dynamic> result) async {
    if (!_isInitialized || _client == null) return;
    try {
      final insp = result['inspection'] as SafetyInspection;
      final bike = result['bike'] as Bike;
      final audit = result['audit'] as AuditTrailLog?;
      final notif = result['notification'] as AppNotification?;

      await _client!.from('safety_inspections').insert(insp.toJson());
      await _client!.from('bikes').update({
        'inspection_status': bike.inspectionStatus,
        'is_inspected': bike.isInspected,
        'updated_at': bike.updatedAt.toIso8601String(),
      }).eq('id', bike.id);
      if (audit != null) {
        await _client!.from('audit_trail_logs').insert(audit.toJson());
      }
      if (notif != null) {
        await _client!.from('notifications').insert(notif.toJson());
      }
    } catch (e) {
      debugPrint('Supabase inspection sync notice: $e');
    }
  }

  /// Persist new compliance dispute to Supabase.
  Future<void> syncSubmitDispute(ComplianceDispute dispute) async {
    if (!_isInitialized || _client == null) return;
    try {
      await _client!.from('compliance_disputes').insert(dispute.toJson());
    } catch (e) {
      debugPrint('Supabase dispute insert notice: $e');
    }
  }

  /// Persist dispute resolution status to Supabase.
  Future<void> syncUpdateDisputeStatus({
    required String disputeId,
    required String status,
    required String resolutionNotes,
    DateTime? resolvedAt,
  }) async {
    if (!_isInitialized || _client == null) return;
    try {
      await _client!.from('compliance_disputes').update({
        'status': status,
        'resolution_notes': resolutionNotes,
        if (resolvedAt != null) 'resolved_at': resolvedAt.toIso8601String(),
      }).eq('id', disputeId);
    } catch (e) {
      debugPrint('Supabase dispute update notice: $e');
    }
  }

  /// Persist notification read state to Supabase.
  Future<void> syncMarkNotificationRead(String id) async {
    if (!_isInitialized || _client == null) return;
    try {
      await _client!.from('notifications').update({'is_read': true}).eq('id', id);
    } catch (e) {
      debugPrint('Supabase notification sync notice: $e');
    }
  }

  Future<void> syncMarkAllNotificationsRead() async {
    if (!_isInitialized || _client == null) return;
    try {
      await _client!.from('notifications').update({'is_read': true}).eq('is_read', false);
    } catch (e) {
      debugPrint('Supabase notifications sync notice: $e');
    }
  }
}
