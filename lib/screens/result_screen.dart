import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/test_result.dart';
import '../models/benchmark.dart';
import '../services/storage_service.dart';
import '../models/test_type.dart';

class ResultScreen extends StatefulWidget {
  final TestResult testResult;

  const ResultScreen({super.key, required this.testResult});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  Benchmark? _benchmark;
  String _performanceLevel = '';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();
    _loadBenchmark();
  }

  Future<void> _loadBenchmark() async {
    final storageService = StorageService();
    final user = await storageService.getCurrentUser();

    if (user != null) {
      final benchmark = BenchmarkData.getBenchmark(
        widget.testResult.testTypeName,
        user.gender,
        user.age,
      );

      if (benchmark != null) {
        final level = benchmark.getPerformanceLevel(widget.testResult.score);
        setState(() {
          _benchmark = benchmark;
          _performanceLevel = level;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Results'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildScoreCard(),
            _buildPerformanceCard(),
            _buildAnalysisDetails(),
            _buildVerificationStatus(),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.testResult.isVerified
              ? [Colors.green.shade400, Colors.green.shade700]
              : [Colors.orange.shade400, Colors.orange.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.testResult.isVerified ? Icons.check_circle : Icons.pending,
                size: 60,
                color: widget.testResult.isVerified ? Colors.green : Colors.orange,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.testResult.isVerified ? 'Test Completed!' : 'Processing...',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.testResult.testTypeName,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Your Score',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.testResult.score.toStringAsFixed(1)}',
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E88E5),
              ),
            ),
            Text(
              _getScoreUnit(),
              style: const TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.stars, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  '+${widget.testResult.pointsEarned} Points',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceCard() {
    if (_performanceLevel.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Performance Level',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _getPerformanceColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _getPerformanceColor(), width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_getPerformanceIcon(), color: _getPerformanceColor()),
                  const SizedBox(width: 12),
                  Text(
                    _performanceLevel,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _getPerformanceColor(),
                    ),
                  ),
                ],
              ),
            ),
            if (_benchmark != null) ...[
              const SizedBox(height: 20),
              _buildBenchmarkChart(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBenchmarkChart() {
    if (_benchmark == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Benchmark Comparison',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: _benchmark!.excellent * 1.2,
              barGroups: [
                _makeBarGroup(0, widget.testResult.score, Colors.blue),
                _makeBarGroup(1, _benchmark!.excellent, Colors.green),
                _makeBarGroup(2, _benchmark!.good, Colors.orange),
                _makeBarGroup(3, _benchmark!.average, Colors.amber),
              ],
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const titles = ['You', 'Excellent', 'Good', 'Average'];
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          titles[value.toInt()],
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(show: true),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ],
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 20,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }

  Widget _buildAnalysisDetails() {
    final analysis = widget.testResult.analysisData;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Analysis',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildAnalysisRow(
              Icons.check_circle,
              'Form Validation',
              analysis['isValidForm'] == true ? 'Valid' : 'Invalid',
              analysis['isValidForm'] == true ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 12),
            _buildAnalysisRow(
              Icons.trending_up,
              'Confidence',
              '${((analysis['confidence'] ?? 0) * 100).toStringAsFixed(0)}%',
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildAnalysisRow(
              Icons.security,
              'Anomaly Score',
              '${((analysis['anomalyScore'] ?? 0) * 100).toStringAsFixed(0)}%',
              (analysis['anomalyScore'] ?? 0) > 0.3 ? Colors.red : Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildVerificationStatus() {
    final cheatDetection = widget.testResult.analysisData['cheatDetection'];
    final flags = cheatDetection?['flags'] as List? ?? [];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  widget.testResult.isVerified ? Icons.verified : Icons.pending,
                  color: widget.testResult.isVerified ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.testResult.isVerified ? 'Verified' : 'Pending Verification',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (flags.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Flags:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...flags.map((flag) => Text('• $flag')),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              child: const Text('Back to Home'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                // Share results
              },
              child: const Text('Share Results'),
            ),
          ),
        ],
      ),
    );
  }

  String _getScoreUnit() {
    switch (widget.testResult.testType) {
      case TestType.verticalJump:
        return 'cm';
      case TestType.sitUps:
        return 'reps';
      case TestType.shuttleRun:
        return 'seconds';
      case TestType.enduranceRun:
        return 'seconds';
      default:
        return 'points';
    }
  }

  Color _getPerformanceColor() {
    switch (_performanceLevel) {
      case 'Excellent':
        return Colors.green;
      case 'Good':
        return Colors.blue;
      case 'Average':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  IconData _getPerformanceIcon() {
    switch (_performanceLevel) {
      case 'Excellent':
        return Icons.emoji_events;
      case 'Good':
        return Icons.thumb_up;
      case 'Average':
        return Icons.trending_flat;
      default:
        return Icons.trending_down;
    }
  }
}
