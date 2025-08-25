class UserModel {
  final String id;
  final String email;
  final String username;
  final List<String> roles;
  final bool isEmailVerified;
  final int totalScore;
  final String level;
  final String avatar;
  final String bio;
  final String status;
  final DateTime? lastLoginAt;
  final String? lastLoginIp;
  final String? lastLoginDevice;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.roles,
    required this.isEmailVerified,
    required this.totalScore,
    required this.level,
    required this.avatar,
    required this.bio,
    required this.status,
    this.lastLoginAt,
    this.lastLoginIp,
    this.lastLoginDevice,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'],
      email: json['email'],
      username: json['username'],
      roles: List<String>.from(json['role'] ?? []),
      isEmailVerified: json['isEmailVerified'] ?? false,
      totalScore: json['totalScore'] ?? 0,
      level: json['level'] ?? '',
      avatar: json['avatar'] ?? '',
      bio: json['bio'] ?? '',
      status: json['status'] ?? '',
      lastLoginAt:
          json['lastLoginAt'] != null
              ? DateTime.tryParse(json['lastLoginAt'])
              : null,
      lastLoginIp: json['lastLoginIp'],
      lastLoginDevice: json['lastLoginDevice'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'role': roles,
      'isEmailVerified': isEmailVerified,
      'totalScore': totalScore,
      'level': level,
      'avatar': avatar,
      'bio': bio,
      'status': status,
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'lastLoginIp': lastLoginIp,
      'lastLoginDevice': lastLoginDevice,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? avatar,
    String? bio,
    String? username,
    String? email,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      username: username ?? this.username,
      roles: roles,
      isEmailVerified: isEmailVerified,
      totalScore: totalScore,
      level: level,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      status: status,
      lastLoginAt: lastLoginAt,
      lastLoginIp: lastLoginIp,
      lastLoginDevice: lastLoginDevice,
      createdAt: createdAt,
    );
  }
}
