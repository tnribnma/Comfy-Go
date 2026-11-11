class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.createdAt,
    this.bio = '',
  });

  final String name;
  final String email;
  final String bio;
  final DateTime createdAt;

  AppUser copyWith({
    String? name,
    String? email,
    String? bio,
    DateTime? createdAt,
  }) {
    return AppUser(
      name: name ?? this.name,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'bio': bio,
    'createdAt': createdAt.toIso8601String(),
  };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      name: json['name'] as String? ?? 'Traveler',
      email: json['email'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
