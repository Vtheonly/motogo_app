class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final double rating;
  final int tripsCount;
  final bool isDriver;
  final double walletBalance;
  final String avatarUrl;
  final int yearsActive;

  // Getter alias to resolve NoSuchMethodError on legacy screens
  String get photoUrl => avatarUrl.isEmpty ? 'https://placeholder.co/150' : avatarUrl;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.rating,
    required this.tripsCount,
    required this.isDriver,
    required this.walletBalance,
    required this.avatarUrl,
    required this.yearsActive,
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    double? rating,
    int? tripsCount,
    bool? isDriver,
    double? walletBalance,
    String? avatarUrl,
    int? yearsActive,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      rating: rating ?? this.rating,
      tripsCount: tripsCount ?? this.tripsCount,
      isDriver: isDriver ?? this.isDriver,
      walletBalance: walletBalance ?? this.walletBalance,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      yearsActive: yearsActive ?? this.yearsActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'rating': rating,
      'tripsCount': tripsCount,
      'isDriver': isDriver,
      'walletBalance': walletBalance,
      'avatarUrl': avatarUrl,
      'photoUrl': photoUrl,
      'yearsActive': yearsActive,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      rating: (map['rating'] ?? 4.8).toDouble(),
      tripsCount: map['tripsCount'] ?? 0,
      isDriver: map['isDriver'] ?? false,
      walletBalance: (map['walletBalance'] ?? 0.0).toDouble(),
      avatarUrl: map['avatarUrl'] ?? map['photoUrl'] ?? '',
      yearsActive: map['yearsActive'] ?? 1,
    );
  }
}