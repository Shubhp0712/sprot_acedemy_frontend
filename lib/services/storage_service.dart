import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/test_result.dart';

class StorageService {
  static const String userBoxName = 'users';
  static const String resultsBoxName = 'test_results';
  static const String currentUserKey = 'current_user_id';

  // Initialize Hive
  static Future<void> init() async {
    try {
      await Hive.initFlutter();
      
      // Register adapters if not already registered
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(UserModelAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(TestResultAdapter());
      }

      // Open boxes
      if (!Hive.isBoxOpen(userBoxName)) {
        await Hive.openBox<UserModel>(userBoxName);
      }
      if (!Hive.isBoxOpen(resultsBoxName)) {
        await Hive.openBox<TestResult>(resultsBoxName);
      }
      
      print('✅ Hive initialized successfully');
    } catch (e) {
      print('❌ Error initializing Hive: $e');
      rethrow;
    }
  }

  // User methods
  Future<void> saveUser(UserModel user) async {
    final box = Hive.box<UserModel>(userBoxName);
    await box.put(user.id, user);
  }

  Future<UserModel?> getUser(String userId) async {
    final box = Hive.box<UserModel>(userBoxName);
    return box.get(userId);
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(currentUserKey);
    if (userId != null) {
      return getUser(userId);
    }
    return null;
  }

  Future<void> setCurrentUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(currentUserKey, userId);
  }

  Future<void> updateUserPoints(String userId, int points) async {
    final user = await getUser(userId);
    if (user != null) {
      user.totalPoints += points;
      await saveUser(user);
    }
  }

  Future<void> addBadge(String userId, String badge) async {
    final user = await getUser(userId);
    if (user != null && !user.badges.contains(badge)) {
      user.badges.add(badge);
      await saveUser(user);
    }
  }

  // Test result methods
  Future<void> saveTestResult(TestResult result) async {
    final box = Hive.box<TestResult>(resultsBoxName);
    await box.put(result.id, result);
  }

  Future<TestResult?> getTestResult(String id) async {
    final box = Hive.box<TestResult>(resultsBoxName);
    return box.get(id);
  }

  Future<List<TestResult>> getAllTestResults(String userId) async {
    final box = Hive.box<TestResult>(resultsBoxName);
    return box.values
        .where((result) => result.userId == userId)
        .toList()
      ..sort((a, b) => b.datePerformed.compareTo(a.datePerformed));
  }

  Future<List<TestResult>> getUnsyncedResults(String userId) async {
    final box = Hive.box<TestResult>(resultsBoxName);
    return box.values
        .where((result) => result.userId == userId && !result.isSynced)
        .toList();
  }

  Future<void> markResultAsSynced(String resultId) async {
    final result = await getTestResult(resultId);
    if (result != null) {
      result.isSynced = true;
      await saveTestResult(result);
    }
  }

  Future<void> deleteTestResult(String id) async {
    final box = Hive.box<TestResult>(resultsBoxName);
    await box.delete(id);
  }

  // Clear all data
  Future<void> clearAll() async {
    await Hive.box<UserModel>(userBoxName).clear();
    await Hive.box<TestResult>(resultsBoxName).clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Statistics
  Future<Map<String, dynamic>> getUserStatistics(String userId) async {
    final results = await getAllTestResults(userId);
    
    Map<String, List<TestResult>> resultsByType = {};
    for (var result in results) {
      if (!resultsByType.containsKey(result.testTypeName)) {
        resultsByType[result.testTypeName] = [];
      }
      resultsByType[result.testTypeName]!.add(result);
    }

    Map<String, dynamic> stats = {
      'totalTests': results.length,
      'testsByType': resultsByType.map(
        (key, value) => MapEntry(key, value.length),
      ),
      'averageScores': resultsByType.map(
        (key, value) => MapEntry(
          key,
          value.isEmpty
              ? 0.0
              : value.map((r) => r.score).reduce((a, b) => a + b) /
                  value.length,
        ),
      ),
      'bestScores': resultsByType.map(
        (key, value) => MapEntry(
          key,
          value.isEmpty ? 0.0 : value.map((r) => r.score).reduce(
                (a, b) => a > b ? a : b,
              ),
        ),
      ),
    };

    return stats;
  }
}
