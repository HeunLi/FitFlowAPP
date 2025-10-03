import '../../models/settings_model.dart';

class UnitConverter {
  // Weight conversions
  static const double kgToLbsFactor = 2.20462;
  static const double lbsToKgFactor = 0.453592;

  /// Convert kilograms to pounds
  static double kgToLbs(double kg) {
    return kg * kgToLbsFactor;
  }

  /// Convert pounds to kilograms
  static double lbsToKg(double lbs) {
    return lbs * lbsToKgFactor;
  }

  /// Format weight according to unit system
  static String formatWeight(double kg, UnitSystem system, {int decimals = 1}) {
    if (system == UnitSystem.imperial) {
      final lbs = kgToLbs(kg);
      return '${lbs.toStringAsFixed(decimals)} lbs';
    } else {
      return '${kg.toStringAsFixed(decimals)} kg';
    }
  }

  /// Convert weight to display value (kg or lbs)
  static double toDisplayWeight(double kg, UnitSystem system) {
    if (system == UnitSystem.imperial) {
      return kgToLbs(kg);
    }
    return kg;
  }

  /// Convert display value to kg (for storage)
  static double toStorageWeight(double displayValue, UnitSystem system) {
    if (system == UnitSystem.imperial) {
      return lbsToKg(displayValue);
    }
    return displayValue;
  }

  /// Get weight unit label
  static String getWeightUnit(UnitSystem system) {
    return system == UnitSystem.imperial ? 'lbs' : 'kg';
  }

  // Distance conversions (for future use)
  static const double kmToMilesFactor = 0.621371;
  static const double milesToKmFactor = 1.60934;

  /// Convert kilometers to miles
  static double kmToMiles(double km) {
    return km * kmToMilesFactor;
  }

  /// Convert miles to kilometers
  static double milesToKm(double miles) {
    return miles * milesToKmFactor;
  }

  /// Format distance according to unit system
  static String formatDistance(double km, UnitSystem system, {int decimals = 2}) {
    if (system == UnitSystem.imperial) {
      final miles = kmToMiles(km);
      return '${miles.toStringAsFixed(decimals)} mi';
    } else {
      return '${km.toStringAsFixed(decimals)} km';
    }
  }

  // Height conversions (for future use)
  static const double cmToInchFactor = 0.393701;
  static const double inchToCmFactor = 2.54;

  /// Convert centimeters to inches
  static double cmToInches(double cm) {
    return cm * cmToInchFactor;
  }

  /// Convert inches to centimeters
  static double inchesToCm(double inches) {
    return inches * inchToCmFactor;
  }

  /// Format height according to unit system
  static String formatHeight(double cm, UnitSystem system) {
    if (system == UnitSystem.imperial) {
      final totalInches = cmToInches(cm);
      final feet = (totalInches / 12).floor();
      final inches = (totalInches % 12).round();
      return '$feet\' $inches"';
    } else {
      return '${cm.toStringAsFixed(0)} cm';
    }
  }
}
