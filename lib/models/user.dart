class User {
  const User({required this.name});

  static const User empty = User(name: '');

  final String name;

  String get displayName => name.trim().isEmpty ? 'traveller' : name.trim();

  String get initials {
    final List<String> parts = name
        .trim()
        .split(' ')
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'T';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(name: json['name'] as String? ?? '');
  }

  Map<String, dynamic> toJson() => <String, dynamic>{'name': name};
}
