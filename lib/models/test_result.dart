import 'package:hive/hive.dart';
import 'test_type.dart';

part 'test_result.g.dart';

@HiveType(typeId: 1)
class TestResult extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String testTypeName;

  @HiveField(3)
  DateTime datePerformed;

  @HiveField(4)
  double score;

  @HiveField(5)
  String? videoPath;

  @HiveField(6)
  Map<String, dynamic> analysisData;

  @HiveField(7)
  bool isVerified;

  @HiveField(8)
  bool isSynced;

  @HiveField(9)
  int pointsEarned;

  @HiveField(10)
  String? feedback;

  TestResult({
    required this.id,
    required this.userId,
    required this.testTypeName,
    required this.datePerformed,
    required this.score,
    this.videoPath,
    Map<String, dynamic>? analysisData,
    this.isVerified = false,
    this.isSynced = false,
    this.pointsEarned = 0,
    this.feedback,
  }) : analysisData = analysisData ?? {};

  TestType get testType {
    switch (testTypeName) {
      case 'Vertical Jump':
        return TestType.verticalJump;
      case 'Shuttle Run':
        return TestType.shuttleRun;
      case 'Sit-ups':
        return TestType.sitUps;
      case 'Endurance Run':
        return TestType.enduranceRun;
      case 'Sprint Test':
        return TestType.sprint;
      case 'Flexibility Test':
        return TestType.flexibility;
      default:
        return TestType.verticalJump;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'testType': testTypeName,
        'datePerformed': datePerformed.toIso8601String(),
        'score': score,
        'videoPath': videoPath,
        'analysisData': analysisData,
        'isVerified': isVerified,
        'isSynced': isSynced,
        'pointsEarned': pointsEarned,
        'feedback': feedback,
      };

  factory TestResult.fromJson(Map<String, dynamic> json) => TestResult(
        id: json['id'],
        userId: json['userId'],
        testTypeName: json['testType'],
        datePerformed: DateTime.parse(json['datePerformed']),
        score: json['score'].toDouble(),
        videoPath: json['videoPath'],
        analysisData: Map<String, dynamic>.from(json['analysisData'] ?? {}),
        isVerified: json['isVerified'] ?? false,
        isSynced: json['isSynced'] ?? false,
        pointsEarned: json['pointsEarned'] ?? 0,
        feedback: json['feedback'],
      );
}
