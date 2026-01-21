/// Defines caching strategies for data fetching
enum CachePolicy {
  /// Always fetch from network, cache for offline use
  networkFirst,

  /// Use cache if available and valid, refresh in background
  cacheFirst,

  /// Only use cache, never make network requests
  cacheOnly,

  /// Only use network, never use cache
  networkOnly,

  /// Use stale cache immediately while fetching fresh data
  staleWhileRevalidate,
}

/// Cache entry with expiration
class CacheEntry<T> {
  /// Creates a CacheEntry
  CacheEntry({
    required this.data,
    required this.cachedAt,
    this.ttl = const Duration(hours: 1),
  });

  /// Creates a CacheEntry from JSON
  factory CacheEntry.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return CacheEntry(
      data: fromJson(json['data'] as Map<String, dynamic>),
      cachedAt: DateTime.parse(json['cachedAt'] as String),
      ttl: Duration(milliseconds: json['ttlMs'] as int),
    );
  }

  /// The cached data
  final T data;

  /// When the data was cached
  final DateTime cachedAt;

  /// Time to live for the cache entry
  final Duration ttl;

  /// Whether the cache entry has expired
  bool get isExpired => DateTime.now().isAfter(cachedAt.add(ttl));

  /// Whether the cache entry is still valid
  bool get isValid => !isExpired;

  /// Time remaining until expiration
  Duration get timeRemaining {
    final expiry = cachedAt.add(ttl);
    final remaining = expiry.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Converts to JSON
  Map<String, dynamic> toJson(Map<String, dynamic> Function(T) toJson) {
    return {
      'data': toJson(data),
      'cachedAt': cachedAt.toIso8601String(),
      'ttlMs': ttl.inMilliseconds,
    };
  }
}
