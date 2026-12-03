/// Data plus where it came from. [cachedAt] is set when the network failed
/// and the value was served from the encrypted offline cache.
class Fetched<T> {
  const Fetched(this.data, {this.cachedAt});

  final T data;
  final DateTime? cachedAt;

  bool get isFromCache => cachedAt != null;
}
