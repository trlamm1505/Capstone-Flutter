class UserProfile {
  int id;
  String email;
  String password;
  String name;
  String phone;
  String birthday;
  String avatarUrl;
  bool gender;
  String role;
  List<String> skills;
  List<String> certifications;
  List<String> education;
  List<dynamic>? bookingJob;

  UserProfile({
    required this.id,
    required this.email,
    required this.password,
    required this.name,
    required this.phone,
    required this.birthday,
    required this.avatarUrl,
    required this.gender,
    required this.role,
    required this.skills,
    required this.certifications,
    required this.education,
    this.bookingJob,
  });

  List<dynamic> get safeBookingJob => bookingJob ?? const [];

  factory UserProfile.fromApiJson(Map<String, dynamic> json) {
    final List<dynamic> skillRaw = json['skill'] ?? json['skills'] ?? [];
    final List<dynamic> certRaw = json['certification'] ?? json['certifications'] ?? [];
    final List<dynamic> bookingRaw = json['bookingJob'] ?? [];
    final avatar = json['avatar']?.toString() ?? '';
    return UserProfile(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      birthday: json['birthday']?.toString() ?? '',
      avatarUrl: avatar,
      gender: json['gender'] is bool ? json['gender'] : true,
      role: json['role']?.toString() ?? 'USER',
      skills: skillRaw.map((e) => e.toString()).toList(),
      certifications: certRaw.map((e) => e.toString()).toList(),
      education: const [],
      bookingJob: bookingRaw,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'birthday': birthday,
      'avatar': avatarUrl.startsWith('http') && !avatarUrl.contains('unsplash.com') ? avatarUrl : '',
      'gender': gender,
      'role': role,
      'skill': skills,
      'certification': certifications,
      'bookingJob': bookingJob ?? const [],
    };
  }

  UserProfile copyWith({
    int? id,
    String? email,
    String? password,
    String? name,
    String? phone,
    String? birthday,
    String? avatarUrl,
    bool? gender,
    String? role,
    List<String>? skills,
    List<String>? certifications,
    List<String>? education,
    List<dynamic>? bookingJob,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      birthday: birthday ?? this.birthday,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      role: role ?? this.role,
      skills: skills ?? List.from(this.skills),
      certifications: certifications ?? List.from(this.certifications),
      education: education ?? List.from(this.education),
      bookingJob: bookingJob ?? (this.bookingJob != null ? List.from(this.bookingJob!) : const []),
    );
  }
}

final UserProfile defaultProfile = UserProfile(
  id: 0,
  email: 'user@example.com',
  password: 'password123',
  name: 'Test',
  phone: '0123456789',
  birthday: '10-12-1022',
  avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
  gender: true,
  role: 'USER',
  skills: const ['Flutter', 'Dart', 'UI/UX Design', 'Git & GitHub'],
  certifications: const ['Google UX Design Certificate', 'Flutter Developer Associate'],
  education: const ['B.S. in Computer Science at University of Technology'],
  bookingJob: const [],
);
