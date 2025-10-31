// lib/model/user_model.dart

class User {
  final String id;
  final String displayName;
  final String email;
  final String photoUrl;

  User({
    required this.id,
    required this.displayName,
    required this.email,
    required this.photoUrl,
  });
}
