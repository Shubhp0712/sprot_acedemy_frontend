import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';
import 'dart:io';
import '../models/test_type.dart';
import '../models/test_result.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../services/ml_service.dart';
import 'result_screen.dart';

class VideoRecordingScreen extends StatefulWidget {
  final TestType testType;

  const VideoRecordingScreen({super.key, required this.testType});

  @override
  State<VideoRecordingScreen> createState() => _VideoRecordingScreenState();
}

class _VideoRecordingScreenState extends State<VideoRecordingScreen> {
  CameraController? _cameraController;
  bool _isRecording = false;
  bool _isProcessing = false;
  int _countdown = 3;
  int _recordingTime = 0;
  Timer? _timer;
  String? _videoPath;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No camera available')),
          );
        }
        return;
      }

      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: true,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    // Countdown
    setState(() => _countdown = 3);
    for (int i = 3; i > 0; i--) {
      setState(() => _countdown = i);
      await Future.delayed(const Duration(seconds: 1));
    }

    try {
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/${const Uuid().v4()}.mp4';

      await _cameraController!.startVideoRecording();

      setState(() {
        _isRecording = true;
        _recordingTime = 0;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => _recordingTime++);

        // Auto-stop after test duration
        if (_recordingTime >= widget.testType.durationSeconds) {
          _stopRecording();
        }
      });
    } catch (e) {
      print('Error starting recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording) return;

    _timer?.cancel();

    try {
      final videoFile = await _cameraController!.stopVideoRecording();
      _videoPath = videoFile.path;

      setState(() {
        _isRecording = false;
        _isProcessing = true;
      });

      await _processVideo();
    } catch (e) {
      print('Error stopping recording: $e');
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _processVideo() async {
    if (_videoPath == null) return;

    try {
      // Analyze video with ML
      final mlService = MLService();
      final analysisResult = await mlService.analyzeTest(
        _videoPath!,
        widget.testType.name,
      );

      // Get score based on test type
      double score = 0;
      if (widget.testType == TestType.verticalJump) {
        score = analysisResult['jumpHeight'] ?? 0;
      } else if (widget.testType == TestType.sitUps) {
        score = (analysisResult['count'] ?? 0).toDouble();
      } else if (widget.testType == TestType.shuttleRun) {
        score = analysisResult['totalTime'] ?? 0;
      }

      // Check for cheating
      final cheatDetection = analysisResult['cheatDetection'];
      final isCheating = cheatDetection['isCheating'] ?? false;

      if (isCheating) {
        if (!mounted) return;
        _showCheatingAlert();
        setState(() => _isProcessing = false);
        return;
      }

      // Create test result
      final storageService = StorageService();
      final currentUser = await storageService.getCurrentUser();

      if (currentUser == null) return;

      final testResult = TestResult(
        id: const Uuid().v4(),
        userId: currentUser.id,
        testTypeName: widget.testType.name,
        datePerformed: DateTime.now(),
        score: score,
        videoPath: _videoPath,
        analysisData: analysisResult,
        isVerified: true,
        pointsEarned: _calculatePoints(score),
      );

      await storageService.saveTestResult(testResult);
      await storageService.updateUserPoints(currentUser.id, testResult.pointsEarned);

      // Check for badges
      await _checkAndAwardBadges(currentUser, testResult);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(testResult: testResult),
        ),
      );
    } catch (e) {
      print('Error processing video: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error processing video: $e')),
      );
      setState(() => _isProcessing = false);
    }
  }

  int _calculatePoints(double score) {
    // Base points
    int points = 50;

    // Bonus based on performance
    if (score > 0) {
      points += (score * 2).round();
    }

    return points;
  }

  Future<void> _checkAndAwardBadges(UserModel user, TestResult result) async {
    final storageService = StorageService();
    final allResults = await storageService.getAllTestResults(user.id);

    // First test badge
    if (allResults.length == 1) {
      await storageService.addBadge(user.id, 'First Test');
    }

    // 10 tests badge
    if (allResults.length >= 10) {
      await storageService.addBadge(user.id, 'Dedicated Athlete');
    }

    // All tests completed badge
    final testTypes = allResults.map((r) => r.testTypeName).toSet();
    if (testTypes.length >= TestType.values.length) {
      await storageService.addBadge(user.id, 'All-Rounder');
    }
  }

  void _showCheatingAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Verification Failed'),
        content: const Text(
          'Our AI detected irregularities in the video. Please ensure:\n\n'
          '• No video manipulation\n'
          '• Continuous recording\n'
          '• Proper form and technique\n'
          '• No external assistance',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          Center(
            child: AspectRatio(
              aspectRatio: _cameraController!.value.aspectRatio,
              child: CameraPreview(_cameraController!),
            ),
          ),

          // Top info bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.testType.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Recording indicator
          if (_isRecording)
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 80),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.circle, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _formatTime(_recordingTime),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Countdown
          if (_countdown > 0 && !_isRecording)
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$_countdown',
                    style: const TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

          // Processing indicator
          if (_isProcessing)
            Container(
              color: Colors.black87,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 24),
                    Text(
                      'Analyzing video...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'AI is verifying your performance',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom controls
          if (!_isProcessing)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.all(32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FloatingActionButton(
                      onPressed: _isRecording ? _stopRecording : _startRecording,
                      backgroundColor: _isRecording ? Colors.red : Colors.white,
                      child: Icon(
                        _isRecording ? Icons.stop : Icons.videocam,
                        color: _isRecording ? Colors.white : Colors.red,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
