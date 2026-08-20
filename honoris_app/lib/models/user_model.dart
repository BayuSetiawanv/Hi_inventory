class UserModel {
  final int id;
  final String username;
  final String name;
  final String? token;

  UserModel({
    required this.id,
    required this.username,
    required this.name,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return UserModel(
      id: parseInt(json['id']),
      username: json['username'] ?? '',
      name: json['name'] ?? '',
      token: json['token'],
    );
  }
}
