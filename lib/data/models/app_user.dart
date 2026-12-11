class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.createdAt,
    this.id = '',
    this.bio = '',
  });

  final String id;
  final String name;
  final String email;
  final String bio;
  final DateTime createdAt;

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? bio,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'bio': bio,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Traveler',
      email: json['email'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
