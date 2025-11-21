class UserModel {
  final String userId;
  final String name;
  final String surname;
  final String email;
  final int age;
  final String gender;
  final String city;
  final String activityLevel;

  UserModel({
    required this.userId,
    required this.name,
    required this.surname,
    required this.email,
    required this.age,
    required this.gender,
    required this.city,
    required this.activityLevel,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'],
      name: json['name'],
      surname: json['surname'],
      email: json['email'],
      age: json['age'],
      gender: json['gender'],
      city: json['city'],
      activityLevel: json['activityLevel'],
    );
  }
}
