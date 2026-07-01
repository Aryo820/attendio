class Training {
  const Training({required this.id, required this.title, this.description});

  final int id;
  final String title;
  final String? description;

  factory Training.fromJson(Map<String, dynamic> json) {
    return Training(
      id: _asInt(json['id']) ?? 0,
      title: _asString(json['title']) ?? _asString(json['name']) ?? '-',
      description: _asString(json['description']),
    );
  }
}

class Batch {
  const Batch({required this.id, required this.name});

  final int id;
  final String name;

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      id: _asInt(json['id']) ?? 0,
      name:
          _asString(json['name']) ??
          _asString(json['title']) ??
          _asString(json['batch_ke']) ??
          'Batch ${json['id'] ?? '-'}',
    );
  }
}

int? _asInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

String? _asString(Object? value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}
