import 'package:demiand_ai/core/cache/cache_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CachePolicy', () {
    test('should have all expected values', () {
      expect(CachePolicy.values, hasLength(5));
      expect(CachePolicy.values, contains(CachePolicy.networkFirst));
      expect(CachePolicy.values, contains(CachePolicy.cacheFirst));
      expect(CachePolicy.values, contains(CachePolicy.cacheOnly));
      expect(CachePolicy.values, contains(CachePolicy.networkOnly));
      expect(CachePolicy.values, contains(CachePolicy.staleWhileRevalidate));
    });
  });

  group('CacheEntry', () {
    group('constructor', () {
      test('should create with required parameters', () {
        // arrange
        final data = {'id': '1', 'name': 'Test'};
        final cachedAt = DateTime(2024, 1, 1, 12, 0);

        // act
        final entry = CacheEntry(
          data: data,
          cachedAt: cachedAt,
        );

        // assert
        expect(entry.data, data);
        expect(entry.cachedAt, cachedAt);
        expect(entry.ttl, const Duration(hours: 1)); // default TTL
      });

      test('should create with custom TTL', () {
        // arrange
        final data = {'id': '1'};
        final cachedAt = DateTime.now();
        const ttl = Duration(minutes: 30);

        // act
        final entry = CacheEntry(
          data: data,
          cachedAt: cachedAt,
          ttl: ttl,
        );

        // assert
        expect(entry.ttl, ttl);
      });
    });

    group('isExpired', () {
      test('should return false for non-expired entry', () {
        // arrange
        final entry = CacheEntry(
          data: {'id': '1'},
          cachedAt: DateTime.now(),
          ttl: const Duration(hours: 1),
        );

        // assert
        expect(entry.isExpired, false);
      });

      test('should return true for expired entry', () {
        // arrange
        final entry = CacheEntry(
          data: {'id': '1'},
          cachedAt: DateTime.now().subtract(const Duration(hours: 2)),
          ttl: const Duration(hours: 1),
        );

        // assert
        expect(entry.isExpired, true);
      });
    });

    group('isValid', () {
      test('should return true for non-expired entry', () {
        // arrange
        final entry = CacheEntry(
          data: {'id': '1'},
          cachedAt: DateTime.now(),
          ttl: const Duration(hours: 1),
        );

        // assert
        expect(entry.isValid, true);
      });

      test('should return false for expired entry', () {
        // arrange
        final entry = CacheEntry(
          data: {'id': '1'},
          cachedAt: DateTime.now().subtract(const Duration(hours: 2)),
          ttl: const Duration(hours: 1),
        );

        // assert
        expect(entry.isValid, false);
      });
    });

    group('timeRemaining', () {
      test('should return positive duration for non-expired entry', () {
        // arrange
        final entry = CacheEntry(
          data: {'id': '1'},
          cachedAt: DateTime.now(),
          ttl: const Duration(hours: 1),
        );

        // act
        final remaining = entry.timeRemaining;

        // assert
        expect(remaining.inMinutes, greaterThan(50));
        expect(remaining.inMinutes, lessThanOrEqualTo(60));
      });

      test('should return zero duration for expired entry', () {
        // arrange
        final entry = CacheEntry(
          data: {'id': '1'},
          cachedAt: DateTime.now().subtract(const Duration(hours: 2)),
          ttl: const Duration(hours: 1),
        );

        // act
        final remaining = entry.timeRemaining;

        // assert
        expect(remaining, Duration.zero);
      });
    });

    group('toJson', () {
      test('should serialize to JSON correctly', () {
        // arrange
        final data = {'id': '1', 'name': 'Test'};
        final cachedAt = DateTime(2024, 1, 1, 12, 0);
        const ttl = Duration(hours: 2);
        final entry = CacheEntry(
          data: data,
          cachedAt: cachedAt,
          ttl: ttl,
        );

        // act
        final json = entry.toJson((d) => d);

        // assert
        expect(json['data'], data);
        expect(json['cachedAt'], cachedAt.toIso8601String());
        expect(json['ttlMs'], ttl.inMilliseconds);
      });

      test('should use custom toJson function', () {
        // arrange
        final data = TestData('1', 'Test');
        final cachedAt = DateTime.now();
        final entry = CacheEntry(
          data: data,
          cachedAt: cachedAt,
        );

        // act
        final json = entry.toJson((d) => d.toJson());

        // assert
        expect(json['data']['id'], '1');
        expect(json['data']['name'], 'Test');
      });
    });

    group('fromJson', () {
      test('should deserialize from JSON correctly', () {
        // arrange
        final cachedAt = DateTime(2024, 1, 1, 12, 0);
        final json = {
          'data': {'id': '1', 'name': 'Test'},
          'cachedAt': cachedAt.toIso8601String(),
          'ttlMs': const Duration(hours: 2).inMilliseconds,
        };

        // act
        final entry = CacheEntry.fromJson(
          json,
          (data) => data,
        );

        // assert
        expect(entry.data['id'], '1');
        expect(entry.data['name'], 'Test');
        expect(entry.cachedAt, cachedAt);
        expect(entry.ttl, const Duration(hours: 2));
      });

      test('should use custom fromJson function', () {
        // arrange
        final cachedAt = DateTime.now();
        final json = {
          'data': {'id': '1', 'name': 'Test'},
          'cachedAt': cachedAt.toIso8601String(),
          'ttlMs': const Duration(hours: 1).inMilliseconds,
        };

        // act
        final entry = CacheEntry<TestData>.fromJson(
          json,
          (data) => TestData.fromJson(data),
        );

        // assert
        expect(entry.data.id, '1');
        expect(entry.data.name, 'Test');
      });
    });

    group('roundtrip', () {
      test('should serialize and deserialize correctly', () {
        // arrange
        final originalData = {'id': '123', 'value': 'test'};
        final cachedAt = DateTime.now();
        const ttl = Duration(minutes: 45);
        final original = CacheEntry(
          data: originalData,
          cachedAt: cachedAt,
          ttl: ttl,
        );

        // act
        final json = original.toJson((d) => d);
        final restored = CacheEntry<Map<String, dynamic>>.fromJson(
          json,
          (data) => data,
        );

        // assert
        expect(restored.data, originalData);
        expect(
          restored.cachedAt.toIso8601String(),
          cachedAt.toIso8601String(),
        );
        expect(restored.ttl, ttl);
      });
    });
  });
}

// Test helper class
class TestData {
  TestData(this.id, this.name);

  factory TestData.fromJson(Map<String, dynamic> json) {
    return TestData(
      json['id'] as String,
      json['name'] as String,
    );
  }

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
