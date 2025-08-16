import 'dart:math';

enum Gender { male, female }

extension GenderX on Gender {
  String get displayName => this == Gender.male ? 'Male' : 'Female';
}

enum ActivityLevel {
  sedentary(1.2, 'Sedentary'),
  lightlyActive(1.375, 'Lightly active'),
  moderatelyActive(1.55, 'Moderately active'),
  veryActive(1.725, 'Very active'),
  extraActive(1.9, 'Extra active');

  final double multiplier;
  final String displayName;
  const ActivityLevel(this.multiplier, this.displayName);
}

enum Goal {
  loseWeight(-500, 'Lose weight'),
  maintainWeight(0, 'Maintain weight'),
  gainWeight(300, 'Gain weight');

  final int calorieAdjustment;
  final String displayName;
  const Goal(this.calorieAdjustment, this.displayName);
}

class User {
  final String id;
  final String name;
  final int age;
  final Gender gender;
  final double weight; // kg
  final double height; // cm
  final ActivityLevel activityLevel;
  final Goal goal;

  const User({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.weight,
    required this.height,
    required this.activityLevel,
    required this.goal,
  });

  factory User.create({
    required String name,
    required int age,
    required Gender gender,
    required double weight,
    required double height,
    required ActivityLevel activityLevel,
    required Goal goal,
  }) {
    return User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      age: age,
      gender: gender,
      weight: weight,
      height: height,
      activityLevel: activityLevel,
      goal: goal,
    );
  }

  double calculateBMR() {
    final base = 10 * weight + 6.25 * height - 5 * age;
    return gender == Gender.male ? base + 5 : base - 161;
  }

  double calculateTDEE() => calculateBMR() * activityLevel.multiplier;

  double calculateDailyCalorieGoal() =>
      calculateTDEE() + goal.calorieAdjustment;

  double calculateBMI() {
    final h = height / 100.0;
    return weight / pow(h, 2);
  }

  String getBMICategory() {
    final bmi = calculateBMI();
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 24.9) return 'Normal weight';
    if (bmi < 29.9) return 'Overweight';
    return 'Obese';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender.name,
        'weight': weight,
        'height': height,
        'activityLevel': activityLevel.name,
        'goal': goal.name,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        age: json['age'] as int,
        gender:
            (json['gender'] as String) == 'male' ? Gender.male : Gender.female,
        weight: (json['weight'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        activityLevel: ActivityLevel.values
            .firstWhere((e) => e.name == json['activityLevel']),
        goal: Goal.values.firstWhere((e) => e.name == json['goal']),
      );
}
