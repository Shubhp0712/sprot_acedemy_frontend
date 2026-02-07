import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int age;

  @HiveField(3)
  String gender;

  @HiveField(4)
  double height;

  @HiveField(5)
  double weight;

  @HiveField(6)
  String? profileImage;

  @HiveField(7)
  int totalPoints;

  @HiveField(8)
  List<String> badges;

  @HiveField(9)
  DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    this.profileImage,
    this.totalPoints = 0,
    List<String>? badges,
    DateTime? createdAt,
  })  : badges = badges ?? [],
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'height': height,
        'weight': weight,
        'profileImage': profileImage,
        'totalPoints': totalPoints,
        'badges': badges,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'],
        name: json['name'],
        age: json['age'],
        gender: json['gender'],
        height: json['height'].toDouble(),
        weight: json['weight'].toDouble(),
        profileImage: json['profileImage'],
        totalPoints: json['totalPoints'] ?? 0,
        badges: List<String>.from(json['badges'] ?? []),
        createdAt: DateTime.parse(json['createdAt']),
      );
}
