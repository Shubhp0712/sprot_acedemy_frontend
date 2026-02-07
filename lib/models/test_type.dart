enum TestType {
  verticalJump,
  shuttleRun,
  sitUps,
  enduranceRun,
  sprint,
  flexibility
}

extension TestTypeExtension on TestType {
  String get name {
    switch (this) {
      case TestType.verticalJump:
        return 'Vertical Jump';
      case TestType.shuttleRun:
        return 'Shuttle Run';
      case TestType.sitUps:
        return 'Sit-ups';
      case TestType.enduranceRun:
        return 'Endurance Run';
      case TestType.sprint:
        return 'Sprint Test';
      case TestType.flexibility:
        return 'Flexibility Test';
    }
  }

  String get description {
    switch (this) {
      case TestType.verticalJump:
        return 'Measure your jumping height and explosive power';
      case TestType.shuttleRun:
        return 'Test your agility and speed with shuttle runs';
      case TestType.sitUps:
        return 'Assess your core strength with timed sit-ups';
      case TestType.enduranceRun:
        return 'Test your cardiovascular endurance';
      case TestType.sprint:
        return 'Measure your speed over short distances';
      case TestType.flexibility:
        return 'Evaluate your flexibility and range of motion';
    }
  }

  String get icon {
    switch (this) {
      case TestType.verticalJump:
        return '🦘';
      case TestType.shuttleRun:
        return '🏃';
      case TestType.sitUps:
        return '💪';
      case TestType.enduranceRun:
        return '🏃‍♂️';
      case TestType.sprint:
        return '⚡';
      case TestType.flexibility:
        return '🧘';
    }
  }

  String get instructions {
    switch (this) {
      case TestType.verticalJump:
        return '1. Stand beside a wall\n2. Jump as high as you can\n3. Ensure the camera captures your full body\n4. Perform 3 jumps';
      case TestType.shuttleRun:
        return '1. Mark two points 20m apart\n2. Run between them continuously\n3. Touch the line each time\n4. Continue for the specified duration';
      case TestType.sitUps:
        return '1. Lie on your back, knees bent\n2. Perform sit-ups for 1 minute\n3. Ensure proper form\n4. Camera should capture full movement';
      case TestType.enduranceRun:
        return '1. Run at a steady pace\n2. Complete the specified distance\n3. Track your time\n4. Maintain consistent speed';
      case TestType.sprint:
        return '1. Mark your starting point\n2. Sprint for the specified distance\n3. Run at maximum speed\n4. Record from the side';
      case TestType.flexibility:
        return '1. Sit and reach forward\n2. Hold the position\n3. Ensure camera captures full stretch\n4. Perform 3 attempts';
    }
  }

  int get durationSeconds {
    switch (this) {
      case TestType.verticalJump:
        return 30;
      case TestType.shuttleRun:
        return 120;
      case TestType.sitUps:
        return 60;
      case TestType.enduranceRun:
        return 300;
      case TestType.sprint:
        return 20;
      case TestType.flexibility:
        return 30;
    }
  }
}
