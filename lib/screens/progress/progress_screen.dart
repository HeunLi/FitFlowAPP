import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/progress_model.dart';
import '../../providers/progress_provider.dart';
import 'weight_tracking_screen.dart';
import 'personal_records_screen.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Weight'),
            Tab(text: 'Measurements'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          const WeightTrackingScreen(),
          _buildMeasurementsTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    final theme = Theme.of(context);
    final progressEntriesAsync = ref.watch(progressEntriesProvider);

    return progressEntriesAsync.when(
      data: (entries) {
        if (entries.isEmpty) {
          return _buildEmptyOverview(theme);
        }

        final latestEntry = entries.first;
        final weeklyEntries = entries.where((entry) {
          final weekAgo = DateTime.now().subtract(const Duration(days: 7));
          return entry.date.isAfter(weekAgo);
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick Stats Cards
              Text(
                'Current Stats',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppConstants.defaultPadding),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Weight',
                      value: latestEntry.weight != null
                          ? '${latestEntry.weight!.toStringAsFixed(1)} kg'
                          : 'Not set',
                      icon: Icons.monitor_weight,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: AppConstants.defaultPadding),
                  Expanded(
                    child: _StatCard(
                      title: 'BMI',
                      value: _calculateBMI(latestEntry) != null
                          ? _calculateBMI(latestEntry)!.toStringAsFixed(1)
                          : 'Not available',
                      icon: Icons.analytics,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),

              // Personal Records Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PersonalRecordsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.emoji_events),
                  label: const Text('View Personal Records'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.largePadding),

              // Weekly Progress
              if (weeklyEntries.length > 1) ...[
                Text(
                  'This Week',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWeeklyProgress(weeklyEntries),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.largePadding),
              ],

              // Recent Entries
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Entries',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _tabController.animateTo(1); // Switch to Weight tab
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),

              ...entries.take(5).map((entry) => _ProgressEntryCard(entry: entry)),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'Error loading progress data',
              style: theme.textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyOverview(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.trending_up,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Start tracking your progress',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Record your first measurement to see your progress here',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.largePadding),
          FilledButton.icon(
            onPressed: () => _tabController.animateTo(1),
            icon: const Icon(Icons.add),
            label: const Text('Add Weight Entry'),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyProgress(List<ProgressEntry> weeklyEntries) {
    final theme = Theme.of(context);
    final oldest = weeklyEntries.last;
    final newest = weeklyEntries.first;

    if (oldest.weight == null || newest.weight == null) {
      return const Text('Insufficient data for weekly progress');
    }

    final weightChange = newest.weight! - oldest.weight!;
    final isPositive = weightChange > 0;
    final changeColor = isPositive ? Colors.red : Colors.green;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Weight Change',
              style: theme.textTheme.titleMedium,
            ),
            Row(
              children: [
                Icon(
                  isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                  color: changeColor,
                  size: 16,
                ),
                Text(
                  '${isPositive ? '+' : ''}${weightChange.toStringAsFixed(1)} kg',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: changeColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'From ${oldest.weight!.toStringAsFixed(1)} kg to ${newest.weight!.toStringAsFixed(1)} kg',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildMeasurementsTab() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.straighten,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Body Measurements',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Body measurement tracking coming soon!',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  double? _calculateBMI(ProgressEntry entry) {
    if (entry.weight == null || entry.height == null) return null;
    final heightInMeters = entry.height! / 100; // Convert cm to meters
    return entry.weight! / (heightInMeters * heightInMeters);
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressEntryCard extends StatelessWidget {
  final ProgressEntry entry;

  const _ProgressEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.smallPadding),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.monitor_weight,
            color: theme.colorScheme.onPrimaryContainer,
            size: 20,
          ),
        ),
        title: Text(
          entry.weight != null
              ? '${entry.weight!.toStringAsFixed(1)} kg'
              : 'No weight recorded',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(_formatDate(entry.date)),
        trailing: entry.notes?.isNotEmpty == true
            ? Icon(
                Icons.note,
                size: 16,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              )
            : null,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '${difference} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}