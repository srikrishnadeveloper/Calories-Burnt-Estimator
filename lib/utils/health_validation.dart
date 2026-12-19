class HealthInputValidation {
  static const int minAge = 19;
  static const int maxAge = 120;
  static const double minWeightKg = 20;
  static const double maxWeightKg = 500;
  static const double minHeightCm = 100;
  static const double maxHeightCm = 250;
  static const int maxManualDurationMinutes = 1440;

  static String? age(String? value) {
    final age = int.tryParse((value ?? '').trim());
    if (age == null) return 'Enter age in whole years';
    if (age < minAge || age > maxAge) return 'Use $minAge–$maxAge years';
    return null;
  }

  static String? weightKg(String? value) {
    final weight = double.tryParse((value ?? '').trim());
    if (weight == null || !weight.isFinite) return 'Enter weight in kg';
    if (weight < minWeightKg || weight > maxWeightKg) {
      return 'Use ${minWeightKg.toStringAsFixed(0)}–${maxWeightKg.toStringAsFixed(0)} kg';
    }
    return null;
  }

  static String? heightCm(String? value) {
    final height = double.tryParse((value ?? '').trim());
    if (height == null || !height.isFinite) return 'Enter height in cm';
    if (height < minHeightCm || height > maxHeightCm) {
      return 'Use ${minHeightCm.toStringAsFixed(0)}–${maxHeightCm.toStringAsFixed(0)} cm';
    }
    return null;
  }

  static int? manualDurationMinutes(String? value) {
    final minutes = int.tryParse((value ?? '').trim());
    if (minutes == null || minutes < 1 || minutes > maxManualDurationMinutes) {
      return null;
    }
    return minutes;
  }

  static String? manualDuration(String? value) {
    if (manualDurationMinutes(value) != null) return null;
    return 'Use 1–$maxManualDurationMinutes minutes';
  }
}
