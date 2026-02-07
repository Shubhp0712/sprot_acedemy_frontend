class Benchmark {
  final String testType;
  final String gender;
  final int ageMin;
  final int ageMax;
  final double excellent;
  final double good;
  final double average;
  final double belowAverage;

  Benchmark({
    required this.testType,
    required this.gender,
    required this.ageMin,
    required this.ageMax,
    required this.excellent,
    required this.good,
    required this.average,
    required this.belowAverage,
  });

  String getPerformanceLevel(double score) {
    if (score >= excellent) return 'Excellent';
    if (score >= good) return 'Good';
    if (score >= average) return 'Average';
    if (score >= belowAverage) return 'Below Average';
    return 'Needs Improvement';
  }

  Map<String, dynamic> toJson() => {
        'testType': testType,
        'gender': gender,
        'ageMin': ageMin,
        'ageMax': ageMax,
        'excellent': excellent,
        'good': good,
        'average': average,
        'belowAverage': belowAverage,
      };

  factory Benchmark.fromJson(Map<String, dynamic> json) => Benchmark(
        testType: json['testType'],
        gender: json['gender'],
        ageMin: json['ageMin'],
        ageMax: json['ageMax'],
        excellent: json['excellent'].toDouble(),
        good: json['good'].toDouble(),
        average: json['average'].toDouble(),
        belowAverage: json['belowAverage'].toDouble(),
      );
}

// Static benchmark data
class BenchmarkData {
  static List<Benchmark> getBenchmarks() {
    return [
      // Vertical Jump (in cm)
      Benchmark(
        testType: 'Vertical Jump',
        gender: 'Male',
        ageMin: 15,
        ageMax: 20,
        excellent: 65,
        good: 55,
        average: 45,
        belowAverage: 35,
      ),
      Benchmark(
        testType: 'Vertical Jump',
        gender: 'Female',
        ageMin: 15,
        ageMax: 20,
        excellent: 50,
        good: 40,
        average: 30,
        belowAverage: 25,
      ),
      // Sit-ups (count per minute)
      Benchmark(
        testType: 'Sit-ups',
        gender: 'Male',
        ageMin: 15,
        ageMax: 20,
        excellent: 50,
        good: 40,
        average: 30,
        belowAverage: 20,
      ),
      Benchmark(
        testType: 'Sit-ups',
        gender: 'Female',
        ageMin: 15,
        ageMax: 20,
        excellent: 45,
        good: 35,
        average: 25,
        belowAverage: 18,
      ),
      // Shuttle Run (time in seconds, lower is better - inverted scoring)
      Benchmark(
        testType: 'Shuttle Run',
        gender: 'Male',
        ageMin: 15,
        ageMax: 20,
        excellent: 9.5,
        good: 10.5,
        average: 11.5,
        belowAverage: 12.5,
      ),
      Benchmark(
        testType: 'Shuttle Run',
        gender: 'Female',
        ageMin: 15,
        ageMax: 20,
        excellent: 10.5,
        good: 11.5,
        average: 12.5,
        belowAverage: 13.5,
      ),
    ];
  }

  static Benchmark? getBenchmark(String testType, String gender, int age) {
    final benchmarks = getBenchmarks();
    for (var benchmark in benchmarks) {
      if (benchmark.testType == testType &&
          benchmark.gender == gender &&
          age >= benchmark.ageMin &&
          age <= benchmark.ageMax) {
        return benchmark;
      }
    }
    return null;
  }
}
