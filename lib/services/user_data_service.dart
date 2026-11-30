import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pathfinder_ai/data/dummy_data.dart';
import 'package:pathfinder_ai/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Career goal, scores, CV analysis, and completed roadmap phases for one signed-in user.
class UserRecord {
  const UserRecord({
    required this.careerGoal,
    this.careerFit,
    this.futureProof,
    required this.completedPhaseIds,
    this.focusDomains = const [],
    this.activeResumeName,
    this.cvProfile,
    this.marketSummary,
    this.generatedRoadmap = const [],
  });

  final String careerGoal;
  final int? careerFit;
  final int? futureProof;
  final List<String> completedPhaseIds;
  final List<String> focusDomains;
  final String? activeResumeName;
  final Map<String, dynamic>? cvProfile;
  final String? marketSummary;

  /// AI-generated phase maps. Empty when the user has not refreshed a roadmap.
  final List<Map<String, dynamic>> generatedRoadmap;
}

/// Reads and writes the signed-in user's document at `users/{uid}`,
/// paired with `SharedPreferences` local caching for instantaneous offline access.
class UserDataService {
  static const _saveError = 'Could not save to cloud. Saved locally.';

  static String get _cacheKey =>
      'pathfinder_user_cache_${AuthService.currentUser?.uid ?? 'guest'}';

  /// Null when nobody is signed in, so callers can fall back to sample data.
  static DocumentReference<Map<String, dynamic>>? get _doc {
    final uid = AuthService.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  static UserRecord get _sample => const UserRecord(
    careerGoal: starterCareerGoal,
    careerFit: null,
    futureProof: null,
    completedPhaseIds: [],
  );

  /// Loads `users/{uid}` from Cloud Firestore, falling back to local cache if offline.
  static Future<UserRecord> loadUser() async {
    final doc = _doc;
    if (doc == null) return _sample;

    try {
      final snap = await doc.get();
      final data = snap.data();
      if (!snap.exists || data == null) {
        final created = _sample;
        await doc.set(_toMap(created));
        await _writeLocalCache(_toMap(created));
        return created;
      }

      await _writeLocalCache(data);
      return _fromMap(data);
    } catch (_) {
      final cached = await _readLocalCache();
      if (cached != null) return _fromMap(cached);
      return _sample;
    }
  }

  static UserRecord _fromMap(Map<String, dynamic> data) {
    final goal = data['targetGoal'];
    final fallbackGoal = data['careerGoal'];
    final resolvedGoal = goal is String && goal.trim().isNotEmpty
        ? goal.trim()
        : fallbackGoal is String && fallbackGoal.trim().isNotEmpty
        ? fallbackGoal.trim()
        : starterCareerGoal;
    final resumeName = data['activeResumeName'];
    final rawProfile = data['cvProfile'];
    final summary = data['marketSummary'];
    final hasEvaluated = data['hasEvaluatedScores'] == true ||
        (resumeName is String && resumeName.isNotEmpty) ||
        rawProfile is Map ||
        (summary is String && summary.isNotEmpty);

    return UserRecord(
      careerGoal: resolvedGoal,
      careerFit: hasEvaluated ? _asNullableInt(data['careerFit']) : null,
      futureProof: hasEvaluated ? _asNullableInt(data['futureProof']) : null,
      completedPhaseIds: _asIds(data['completedPhaseIds']),
      focusDomains: _asIds(data['focusDomains']),
      activeResumeName:
          resumeName is String && resumeName.isNotEmpty ? resumeName : null,
      cvProfile:
          rawProfile is Map ? Map<String, dynamic>.from(rawProfile) : null,
      marketSummary: summary is String && summary.isNotEmpty ? summary : null,
      generatedRoadmap: _asPhaseMaps(data['generatedRoadmap']),
    );
  }

  /// Writes the shared target and keeps careerGoal in sync for older reads.
  static Future<String?> saveTargetGoal(String goal) {
    final trimmed = goal.trim();
    return _save({'targetGoal': trimmed, 'careerGoal': trimmed});
  }

  /// Stores AI roadmap phase maps. Existing phase ids stay in completedPhaseIds.
  static Future<String?> saveGeneratedRoadmap(
    List<Map<String, dynamic>> phases,
  ) {
    return _save({'generatedRoadmap': phases});
  }

  /// Returns null on success, or a short message the screen can show.
  static Future<String?> saveCareerGoal(String goal) {
    return _save({'careerGoal': goal});
  }

  /// Stores the Career Fit and Future-Proof scores from the assessment or market sync.
  static Future<String?> saveScores({
    required int careerFit,
    required int futureProof,
    String? marketSummary,
  }) {
    return _save({
      'careerFit': careerFit,
      'futureProof': futureProof,
      'hasEvaluatedScores': true,
      'marketSummary': ?marketSummary,
    });
  }

  /// Stores the real-time Gemini CV analysis, scores, and uploaded filename.
  static Future<String?> saveCvAnalysis({
    required String resumeName,
    required int careerFit,
    required int futureProof,
    required Map<String, dynamic> cvProfile,
  }) {
    return _save({
      'activeResumeName': resumeName,
      'careerFit': careerFit,
      'futureProof': futureProof,
      'hasEvaluatedScores': true,
      'cvProfile': cvProfile,
    });
  }

  /// Stores the ids of the roadmap phases the user has checked.
  static Future<String?> saveCompletedPhaseIds(List<String> ids) {
    return _save({'completedPhaseIds': ids});
  }

  /// Stores the user's selected focus domain tags.
  static Future<String?> saveFocusDomains(List<String> domains) {
    return _save({'focusDomains': domains});
  }

  static Future<String?> _save(Map<String, Object> fields) async {
    await _mergeLocalCache(fields);
    final doc = _doc;
    if (doc == null) return _saveError;
    try {
      await doc.set(fields, SetOptions(merge: true));
      return null;
    } catch (_) {
      return _saveError;
    }
  }

  static Future<void> _writeLocalCache(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(data));
    } catch (_) {}
  }

  static Future<void> _mergeLocalCache(Map<String, Object> fields) async {
    try {
      final existing = await _readLocalCache() ?? <String, dynamic>{};
      existing.addAll(fields);
      await _writeLocalCache(existing);
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> _readLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  static Map<String, Object> _toMap(UserRecord user) {
    return {
      'careerGoal': user.careerGoal,
      'targetGoal': user.careerGoal,
      'careerFit': ?user.careerFit,
      'futureProof': ?user.futureProof,
      'completedPhaseIds': user.completedPhaseIds,
      'focusDomains': user.focusDomains,
      'generatedRoadmap': user.generatedRoadmap,
    };
  }

  static int? _asNullableInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  static List<String> _asIds(Object? value) {
    if (value is! List) return const [];
    return [for (final item in value) if (item is String) item];
  }

  static List<Map<String, dynamic>> _asPhaseMaps(Object? value) {
    if (value is! List) return const [];
    final phases = <Map<String, dynamic>>[];
    for (final item in value) {
      if (item is Map) {
        phases.add(Map<String, dynamic>.from(item));
      }
    }
    return phases;
  }
}
