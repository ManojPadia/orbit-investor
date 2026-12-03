/// Safe, typed reads from raw decoded JSON.
///
/// API models do not use these: they parse with generated `json_serializable`
/// code. These helpers are for code that handles raw maps without a model
/// (the mock backend). A missing or wrongly typed required field throws a
/// [FormatException] naming the field (never its value, which may be
/// sensitive). Nullable fields return `null` instead.
extension JsonReader on Map<String, dynamic> {
  Never _invalid(String key) => throw FormatException('Invalid field: $key');

  String str(String key) {
    final v = this[key];
    if (v is String) return v;
    _invalid(key);
  }

  String? strOrNull(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is String) return v;
    _invalid(key);
  }

  double dbl(String key) => dblOrNull(key) ?? _invalid(key);

  double? dblOrNull(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? _invalid(key);
    _invalid(key);
  }

  int integer(String key) => intOrNull(key) ?? _invalid(key);

  int? intOrNull(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is int) return v;
    if (v is num && v == v.roundToDouble()) return v.toInt();
    _invalid(key);
  }

  bool boolean(String key, {bool? fallback}) {
    final v = this[key];
    if (v is bool) return v;
    if (v == null && fallback != null) return fallback;
    _invalid(key);
  }

  DateTime date(String key) => dateOrNull(key) ?? _invalid(key);

  DateTime? dateOrNull(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is String) return DateTime.tryParse(v) ?? _invalid(key);
    _invalid(key);
  }

  Map<String, dynamic> obj(String key) => objOrNull(key) ?? _invalid(key);

  Map<String, dynamic>? objOrNull(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return v.cast<String, dynamic>();
    _invalid(key);
  }

  /// A list of objects, each parsed with [parse]. A missing list is empty.
  List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) {
    final v = this[key];
    if (v == null) return <T>[];
    if (v is! List) _invalid(key);
    return [
      for (final item in v)
        if (item is Map) parse(item.cast<String, dynamic>()) else _invalid(key),
    ];
  }
}

/// Casts a decoded JSON body to an object, or throws [FormatException].
Map<String, dynamic> asJsonObject(Object? body) {
  if (body is Map<String, dynamic>) return body;
  if (body is Map) return body.cast<String, dynamic>();
  throw const FormatException('Expected a JSON object');
}
