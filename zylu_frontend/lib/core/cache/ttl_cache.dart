/// Clock-injectable in-memory TTL cache with max-entry eviction and
/// hit/miss observability counters.
class TtlCache<V> {
  TtlCache({
    this.defaultTtl = const Duration(seconds: 60),
    this.maxEntries = 100,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration defaultTtl;
  final int maxEntries;
  final DateTime Function() _clock;
  final Map<String, _CacheEntry<V>> _entries = <String, _CacheEntry<V>>{};

  int _hits = 0;
  int _misses = 0;

  int get hits => _hits;
  int get misses => _misses;
  int get length => _entries.length;

  /// Returns cached value when present and unexpired; otherwise records a miss.
  V? get(String key) {
    final entry = _entries[key];
    if (entry == null) {
      _misses++;
      return null;
    }
    if (!_clock().isBefore(entry.expiresAt)) {
      _entries.remove(key);
      _misses++;
      return null;
    }
    _hits++;
    return entry.value;
  }

  void put(String key, V value, {Duration? ttl}) {
    final duration = ttl ?? defaultTtl;
    if (duration <= Duration.zero) {
      _entries.remove(key);
      return;
    }
    if (_entries.length >= maxEntries && !_entries.containsKey(key)) {
      _entries.remove(_entries.keys.first);
    }
    _entries[key] = _CacheEntry<V>(
      value: value,
      expiresAt: _clock().add(duration),
    );
  }

  Future<V> getOrLoad(
    String key,
    Future<V> Function() loader, {
    Duration? ttl,
  }) async {
    final cached = get(key);
    if (cached != null) return cached;
    final loaded = await loader();
    put(key, loaded, ttl: ttl);
    return loaded;
  }

  void invalidatePrefix(String prefix) {
    _entries.removeWhere((k, _) => k.startsWith(prefix));
  }

  void clear() {
    _entries.clear();
  }
}

class _CacheEntry<V> {
  const _CacheEntry({required this.value, required this.expiresAt});

  final V value;
  final DateTime expiresAt;
}
