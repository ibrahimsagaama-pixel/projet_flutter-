class User {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final String? token;
  final DateTime createdAt;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.token,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'token': token,
      'created_at': createdAt.toIso8601String(),
    };
    // N'inclure l'id que s'il est non null (évite conflit INSERT)
    if (id != null) map['id'] = id;
    return map;
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
      token: map['token'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? passwordHash,
    String? token,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
