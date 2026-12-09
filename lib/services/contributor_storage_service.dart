import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/voice_models.dart';

/// Persists contributor identity (full name, MBANK department, dialect/region,
/// and AI dataset consent) locally via `path_provider`, with an automatic
/// in-memory fallback for Web and widget test environments.
class ContributorStorageService {
  ContributorStorageService();

  static const String _fileName = 'unkosh_contributor_profile.json';
  ContributorProfileConfig? _memoryFallback;

  Future<ContributorProfileConfig?> loadProfile() async {
    if (_memoryFallback != null) {
      return _memoryFallback;
    }
    if (kIsWeb) return null;

    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(p.join(dir.path, _fileName));
      if (!file.existsSync()) return null;
      final raw = file.readAsStringSync();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final profile = ContributorProfileConfig.fromJson(decoded);
        if (profile.fullName.isNotEmpty && profile.consentAccepted) {
          _memoryFallback = profile;
          return profile;
        }
      }
    } catch (_) {
      // Gracefully fall back to memory when running inside widget test environment.
    }
    return _memoryFallback;
  }

  Future<void> saveProfile(ContributorProfileConfig profile) async {
    _memoryFallback = profile;
    if (kIsWeb) return;

    try {
      final dir = await getApplicationSupportDirectory();
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      final file = File(p.join(dir.path, _fileName));
      file.writeAsStringSync(jsonEncode(profile.toJson()));
    } catch (_) {
      // Keep profile in memory if filesystem channel is unavailable.
    }
  }

  Future<void> clearProfile() async {
    _memoryFallback = null;
    if (kIsWeb) return;

    try {
      final dir = await getApplicationSupportDirectory();
      final file = File(p.join(dir.path, _fileName));
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {
      // Ignore cleanup errors in non-native environments.
    }
  }
}
