import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/settings_provider.dart';
import '../../core/utils/unit_converter.dart';

/// Widget to display weight with proper unit conversion based on user settings
class WeightDisplay extends ConsumerWidget {
  final double weightInKg;
  final TextStyle? style;
  final int decimals;

  const WeightDisplay({
    super.key,
    required this.weightInKg,
    this.style,
    this.decimals = 1,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final formattedWeight = UnitConverter.formatWeight(
      weightInKg,
      settings.unitSystem,
      decimals: decimals,
    );

    return Text(formattedWeight, style: style);
  }
}

/// Helper function to get weight text with unit conversion
String getWeightText(double weightInKg, WidgetRef ref, {int decimals = 1}) {
  final settings = ref.watch(settingsProvider);
  return UnitConverter.formatWeight(weightInKg, settings.unitSystem, decimals: decimals);
}
