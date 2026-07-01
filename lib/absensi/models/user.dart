class User {
  const User({
    this.id,
    required this.name,
    required this.email,
    this.batch,
    this.training,
    this.profilePhoto,
  });

  final int? id;
  final String name;
  final String email;
  final String? batch;
  final String? training;
  final String? profilePhoto;

  factory User.fromJson(Map<String, dynamic> json) {
    final trainingValue = json['training'];
    final batchValue = json['batch'];

    return User(
      id: _asInt(json['id']),
      name: _asString(json['name']) ?? '-',
      email: _asString(json['email']) ?? '-',
      batch:
          _extractLabel(batchValue) ??
          _asString(json['batch_name']) ??
          _asString(json['batch_id']),
      training:
          _extractLabel(trainingValue) ??
          _asString(json['training_title']) ??
          _asString(json['training_name']) ??
          _asString(json['training_id']),
      profilePhoto:
          _asString(json['profile_photo']) ?? _asString(json['photo_profile']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'batch': batch,
    'training': training,
    'profile_photo': profilePhoto,
  };

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? batch,
    String? training,
    String? profilePhoto,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      batch: batch ?? this.batch,
      training: training ?? this.training,
      profilePhoto: profilePhoto ?? this.profilePhoto,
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

String? _extractLabel(Object? value) {
  if (value == null) return null;
  if (value is Map<String, dynamic>) {
    return _asString(value['title']) ??
        _asString(value['name']) ??
        _asString(value['batch_ke']) ??
        _asString(value['id']);
  }
  return _asString(value);
}
