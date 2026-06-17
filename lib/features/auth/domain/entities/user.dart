class User {
  final String uid;
  final String email;
  final String name;
  final String idToken;
  final String? refreshToken;
  final String? expiresIn;

  const User({
    required this.uid,
    required this.email,
    required this.name,
    required this.idToken,
    this.refreshToken,
    this.expiresIn,
  });

  User copyWith({
    String? uid,
    String? email,
    String? name,
    String? idToken,
    String? refreshToken,
    String? expiresIn,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      idToken: idToken ?? this.idToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresIn: expiresIn ?? this.expiresIn,
    );
  }
}
