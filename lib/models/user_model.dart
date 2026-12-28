class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String role;
  final String photoUrl;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.role = 'Étudiants',
    this.photoUrl = '',
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullName: map['FullName'] ?? '',
      email: map['email'] ?? '',
      role: map['rôle'] ?? 'Étudiants',
      photoUrl: map['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'FullName': fullName,
      'email': email,
      'rôle': role,
      'photoUrl': photoUrl,
    };
  }
}