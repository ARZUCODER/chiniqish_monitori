class StudentModel {
  final String uid;
  final String email;
  final String name;
  final String photoUrl;
  final String gender;
  final DateTime? birthDate;
  final double weight;
  final double height;
  final String school;
  final String region;
  final double lastTotalScore;
  final String role;

  StudentModel({
    required this.uid,
    required this.email,
    required this.name,
    this.photoUrl = '',
    this.gender = 'Erkak',
    this.birthDate,
    this.weight = 0.0,
    this.height = 0.0,
    this.school = '',
    this.region = '',
    this.lastTotalScore = 0.0,
    this.role = 'user',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'gender': gender,
      'birthDate': birthDate?.millisecondsSinceEpoch,
      'weight': weight,
      'height': height,
      'school': school,
      'region': region,
      'lastTotalScore': lastTotalScore,
      'role': role,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      gender: map['gender'] ?? 'Erkak',
      birthDate: map['birthDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['birthDate'])
          : null,
      weight: (map['weight'] ?? 0.0).toDouble(),
      height: (map['height'] ?? 0.0).toDouble(),
      school: map['school'] ?? '',
      region: map['region'] ?? '',
      lastTotalScore: (map['lastTotalScore'] ?? 0.0).toDouble(),
      role: map['role'] ?? 'user',
    );
  }
}