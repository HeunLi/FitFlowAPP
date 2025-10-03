import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/common/bottom_navigation.dart';
import 'dashboard_tab.dart';
import '../workout/workout_tab.dart';
import '../progress/progress_tab.dart';
import '../nutrition/nutrition_tab.dart';
import '../profile/profile_tab.dart';

final selectedIndexProvider = StateProvider<int>((ref) => 0);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static final List<Widget> _pages = [
    const DashboardTab(),
    const WorkoutTab(),
    const ProgressTab(),
    const NutritionTab(),
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedIndexProvider);

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: const FitFlowBottomNavigation(),
    );
  }
}