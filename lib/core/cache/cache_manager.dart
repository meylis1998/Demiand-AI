import 'dart:convert';

import 'package:demiand_ai/core/cache/cache_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Manages caching operations using Hive
class CacheManager {
  static const String _cacheBoxName = 'app_cache';

  /// Gets cached data
  Future<T?> get<T>(
    String key, {
    required T Function(Map<String, dynamic>) fromJson,
    bool ignoreExpiry = false,
  }) async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      final cached = box.get(key);

      if (cached == null) return null;

      final json = jsonDecode(cached) as Map<String, dynamic>;
      final entry = CacheEntry.fromJson(json, fromJson);

      if (!ignoreExpiry && entry.isExpired) {
        await box.delete(key);
        return null;
      }

      return entry.data;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cache get error: $e');
      }
      return null;
    }
  }

  /// Stores data in cache
  Future<void> put<T>(
    String key,
    T data, {
    required Map<String, dynamic> Function(T) toJson,
    Duration ttl = const Duration(hours: 1),
  }) async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      final entry = CacheEntry(
        data: data,
        cachedAt: DateTime.now(),
        ttl: ttl,
      );

      final json = entry.toJson(toJson);
      await box.put(key, jsonEncode(json));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cache put error: $e');
      }
    }
  }

  /// Removes a specific cache entry
  Future<void> remove(String key) async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      await box.delete(key);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cache remove error: $e');
      }
    }
  }

  /// Removes all cache entries matching a prefix
  Future<void> removeByPrefix(String prefix) async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      final keysToDelete =
          box.keys.where((key) => key.toString().startsWith(prefix)).toList();

      for (final key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cache removeByPrefix error: $e');
      }
    }
  }

  /// Clears all expired cache entries
  Future<void> clearExpired() async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      final keysToDelete = <dynamic>[];

      for (final key in box.keys) {
        final cached = box.get(key);
        if (cached != null) {
          try {
            final json = jsonDecode(cached) as Map<String, dynamic>;
            final cachedAt = DateTime.parse(json['cachedAt'] as String);
            final ttlMs = json['ttlMs'] as int;
            final ttl = Duration(milliseconds: ttlMs);

            if (DateTime.now().isAfter(cachedAt.add(ttl))) {
              keysToDelete.add(key);
            }
          } catch (_) {
            keysToDelete.add(key);
          }
        }
      }

      for (final key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cache clearExpired error: $e');
      }
    }
  }

  /// Clears all cache entries
  Future<void> clearAll() async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      await box.clear();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cache clearAll error: $e');
      }
    }
  }

  /// Clears non-essential cache entries (for memory pressure)
  Future<void> clearNonEssential() async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      final now = DateTime.now();
      final keysToDelete = <dynamic>[];

      for (final key in box.keys) {
        final cached = box.get(key);
        if (cached != null) {
          try {
            final json = jsonDecode(cached) as Map<String, dynamic>;
            final cachedAt = DateTime.parse(json['cachedAt'] as String);

            // Delete if older than 1 hour
            if (now.difference(cachedAt) > const Duration(hours: 1)) {
              keysToDelete.add(key);
            }
          } catch (_) {
            keysToDelete.add(key);
          }
        }
      }

      for (final key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Cache clearNonEssential error: $e');
      }
    }
  }

  /// Gets cache statistics
  Future<CacheStats> getStats() async {
    try {
      final box = await Hive.openBox<String>(_cacheBoxName);
      var totalSize = 0;
      var expiredCount = 0;
      final now = DateTime.now();

      for (final key in box.keys) {
        final cached = box.get(key);
        if (cached != null) {
          totalSize += cached.length;

          try {
            final json = jsonDecode(cached) as Map<String, dynamic>;
            final cachedAt = DateTime.parse(json['cachedAt'] as String);
            final ttlMs = json['ttlMs'] as int;
            final ttl = Duration(milliseconds: ttlMs);

            if (now.isAfter(cachedAt.add(ttl))) {
              expiredCount++;
            }
          } catch (_) {
            expiredCount++;
          }
        }
      }

      return CacheStats(
        entryCount: box.length,
        expiredCount: expiredCount,
        totalSizeBytes: totalSize,
      );
    } catch (e) {
      return const CacheStats(
        entryCount: 0,
        expiredCount: 0,
        totalSizeBytes: 0,
      );
    }
  }
}

/// Cache statistics
class CacheStats {
  /// Creates CacheStats
  const CacheStats({
    required this.entryCount,
    required this.expiredCount,
    required this.totalSizeBytes,
  });

  /// Total number of cache entries
  final int entryCount;

  /// Number of expired entries
  final int expiredCount;

  /// Total size in bytes
  final int totalSizeBytes;

  /// Number of valid (non-expired) entries
  int get validCount => entryCount - expiredCount;

  /// Total size in kilobytes
  double get totalSizeKB => totalSizeBytes / 1024;

  /// Total size in megabytes
  double get totalSizeMB => totalSizeBytes / (1024 * 1024);
}
