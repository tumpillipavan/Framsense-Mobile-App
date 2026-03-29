/// User model for authentication
class User {
  final int id;
  final String email;
  final String username; // Added username
  final String firstName;
  final String lastName;
  final String farmName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final int? ownedFarm;
  final int? labourerProfile;
  final String status; // Added status
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.farmName,
    this.phoneNumber,
    this.profileImageUrl,
    this.ownedFarm,
    this.labourerProfile,
    required this.status, // Added status
    required this.createdAt,
  });

  /// Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    // Helper to safely parse int
    int parseInt(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? -1;
      return -1;
    }
    
    // Helper for nullable int
    int? parseNullableInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    // Debug print
    print('USER_MODEL_DEBUG: Receiving JSON -> $json');

    return User(
      id: parseInt(json['id']),
      email: (json['email'] ?? json['user_email'] ?? json['email_address'] ?? json['username'] ?? '').toString(),
      username: (json['username'] ?? json['user_name'] ?? json['name'] ?? json['first_name'] ?? 'User').toString(),
      firstName: (json['first_name'] ?? json['firstName'] ?? '').toString(),
      lastName: (json['last_name'] ?? json['lastName'] ?? '').toString(),
      farmName: (json['farm_name'] ?? json['farmName'] ?? '').toString(),
      phoneNumber: json['phone_number'] as String?,
      profileImageUrl: json['profile_image'] as String?,
      ownedFarm: parseNullableInt(json['owned_farm']),
      labourerProfile: parseNullableInt(json['labourer_profile']),
      // If owner or labourer profile exists, treat as active for sync parity
      status: (json['owned_farm'] != null || json['labourer_profile'] != null) 
          ? 'active' 
          : (json['status'] ?? 'pending').toString(),
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'farm_name': farmName,
      'phone_number': phoneNumber,
      'profile_image': profileImageUrl,
      'owned_farm': ownedFarm,
      'labourer_profile': labourerProfile,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Get full name
  String get fullName {
    if (firstName.isNotEmpty || lastName.isNotEmpty) {
      return '$firstName $lastName'.trim();
    }
    if (username.isNotEmpty && username != 'User') {
      return username;
    }
    return email.isNotEmpty ? email : 'Unknown User';
  }
  
  /// Check if user is an owner
  bool get isOwner => ownedFarm != null;
  
  /// Check if user is a labourer
  bool get isLabourer => labourerProfile != null;

  /// Create a copy with modified fields
  User copyWith({
    int? id,
    String? email,
    String? username,
    String? firstName,
    String? lastName,
    String? farmName,
    String? phoneNumber,
    String? profileImageUrl,
    int? ownedFarm,
    int? labourerProfile,
    String? status,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      farmName: farmName ?? this.farmName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      ownedFarm: ownedFarm ?? this.ownedFarm,
      labourerProfile: labourerProfile ?? this.labourerProfile,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Authentication response model
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final User? user;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access'] ?? json['access_token'] ?? '',
      refreshToken: json['refresh'] ?? json['refresh_token'] ?? '',
      user: json['user'] != null
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      if (user != null) 'user': user!.toJson(),
    };
  }
}

/// Login request model
class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {'email': email, 'password': password};
  }
}

/// Register request model
class RegisterRequest {
  final String username;
  final String email;
  final String password;
  final String? phoneNumber;

  RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    this.phoneNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      if (phoneNumber != null) 'phone_number': phoneNumber,
    };
  }
}
