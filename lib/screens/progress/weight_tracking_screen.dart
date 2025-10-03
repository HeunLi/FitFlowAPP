import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/progress_model.dart';
import '../../providers/progress_provider.dart';

class WeightTrackingScreen extends ConsumerStatefulWidget {
  const WeightTrackingScreen({super.key});

  @override
  ConsumerState<WeightTrackingScreen> createState() => _WeightTrackingScreenState();
}

class _WeightTrackingScreenState extends ConsumerState<WeightTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressEntriesAsync = ref.watch(progressEntriesProvider);

    return Scaffold(
      body: progressEntriesAsync.when(
        data: (entries) {
          final weightEntries = entries.where((e) => e.weight != null).toList();

          if (weightEntries.isEmpty) {
            return _buildEmptyState(theme);
          }

          return Column(
            children: [
              // Weight Chart
              Container(
                height: 200,
                margin: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    child: _WeightChart(entries: weightEntries),
                  ),
                ),
              ),

              // Weight Statistics
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    child: _WeightStats(entries: weightEntries),
                  ),
                ),
              ),

              // Weight Entries List
              Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Weight History',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showAddWeightDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Entry'),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
                  itemCount: weightEntries.length,
                  itemBuilder: (context, index) {
                    final entry = weightEntries[index];
                    return _WeightEntryCard(
                      entry: entry,
                      onEdit: () => _showEditWeightDialog(context, entry),
                      onDelete: () => _deleteEntry(entry),
                    );
                  },
                ),
              ),
            ],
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
                'Error loading weight data',
                style: theme.textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddWeightDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.monitor_weight,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'No weight entries yet',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Start tracking your weight to monitor your progress',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.largePadding),
          FilledButton.icon(
            onPressed: () => _showAddWeightDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add First Entry'),
          ),
        ],
      ),
    );
  }

  void _showAddWeightDialog(BuildContext context) {
    _showWeightDialog(context, null);
  }

  void _showEditWeightDialog(BuildContext context, ProgressEntry entry) {
    _showWeightDialog(context, entry);
  }

  void _showWeightDialog(BuildContext context, ProgressEntry? existingEntry) {
    final weightController = TextEditingController(
      text: existingEntry?.weight?.toString() ?? '',
    );
    final notesController = TextEditingController(
      text: existingEntry?.notes ?? '',
    );
    DateTime selectedDate = existingEntry?.date ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(existingEntry != null ? 'Edit Weight Entry' : 'Add Weight Entry'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Weight Input
                TextField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    prefixIcon: Icon(Icons.monitor_weight),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),

                // Date Selector
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Date'),
                  subtitle: Text(_formatDate(selectedDate)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedDate = picked;
                      });
                    }
                  },
                ),
                const SizedBox(height: AppConstants.smallPadding),

                // Notes Input
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    prefixIcon: Icon(Icons.note),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => _saveWeightEntry(
                context,
                existingEntry,
                weightController.text,
                selectedDate,
                notesController.text,
              ),
              child: Text(existingEntry != null ? 'Update' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveWeightEntry(
    BuildContext context,
    ProgressEntry? existingEntry,
    String weightText,
    DateTime date,
    String notes,
  ) {
    final weight = double.tryParse(weightText);
    if (weight == null || weight <= 0) {
      return; // Invalid weight, stay on dialog
    }

    final now = DateTime.now();
    final entry = ProgressEntry(
      id: existingEntry?.id ?? now.millisecondsSinceEpoch.toString(),
      date: date,
      weight: weight,
      notes: notes.isEmpty ? null : notes,
      userId: 'current_user', // TODO: Get actual user ID
      createdAt: existingEntry?.createdAt ?? now,
      updatedAt: now,
    );

    if (existingEntry != null) {
      ref.read(progressEntriesProvider.notifier).updateEntry(entry);
    } else {
      ref.read(progressEntriesProvider.notifier).addEntry(entry);
    }

    Navigator.of(context).pop();
  }

  void _deleteEntry(ProgressEntry entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this weight entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(progressEntriesProvider.notifier).deleteEntry(entry.id);
              Navigator.of(context).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _WeightChart extends StatelessWidget {
  final List<ProgressEntry> entries;

  const _WeightChart({required this.entries});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (entries.length < 2) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 48,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'Add more entries to see your progress chart',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Simple line chart representation
    final sortedEntries = List<ProgressEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final weightValues = sortedEntries.map((e) => e.weight).where((w) => w != null).cast<double>();
    if (weightValues.isEmpty) {
      return const Center(child: Text('No weight data available'));
    }
    final minWeight = weightValues.reduce((a, b) => a < b ? a : b);
    final maxWeight = weightValues.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.show_chart,
              color: theme.colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Weight Progress',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(12),
            child: CustomPaint(
              painter: _WeightChartPainter(
                entries: sortedEntries,
                minWeight: minWeight,
                maxWeight: maxWeight,
                primaryColor: theme.colorScheme.primary,
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${sortedEntries.first.weight!.toStringAsFixed(1)} kg',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            Text(
              '${sortedEntries.last.weight!.toStringAsFixed(1)} kg',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  final List<ProgressEntry> entries;
  final double minWeight;
  final double maxWeight;
  final Color primaryColor;

  _WeightChartPainter({
    required this.entries,
    required this.minWeight,
    required this.maxWeight,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.length < 2) return;

    final paint = Paint()
      ..color = primaryColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final path = Path();

    // Filter entries with weight data
    final weightEntries = entries.where((e) => e.weight != null).toList();

    for (int i = 0; i < weightEntries.length; i++) {
      final x = (i / (weightEntries.length - 1)) * size.width;
      final normalizedWeight = (weightEntries[i].weight! - minWeight) / (maxWeight - minWeight == 0 ? 1 : maxWeight - minWeight);
      final y = size.height - (normalizedWeight * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      // Draw point
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _WeightStats extends StatelessWidget {
  final List<ProgressEntry> entries;

  const _WeightStats({required this.entries});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (entries.isEmpty) return const SizedBox.shrink();

    final sortedEntries = List<ProgressEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));

    // Filter entries with weight data
    final weightEntries = sortedEntries.where((e) => e.weight != null).toList();
    if (weightEntries.isEmpty) return const SizedBox.shrink();

    final currentWeight = weightEntries.last.weight!;
    final startWeight = weightEntries.first.weight!;
    final totalChange = currentWeight - startWeight;

    final weightValues = weightEntries.map((e) => e.weight!).toList();
    final minWeight = weightValues.reduce((a, b) => a < b ? a : b);
    final maxWeight = weightValues.reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        Text(
          'Statistics',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        Row(
          children: [
            Expanded(
              child: _StatItem(
                label: 'Current',
                value: '${currentWeight.toStringAsFixed(1)} kg',
                color: theme.colorScheme.primary,
              ),
            ),
            Expanded(
              child: _StatItem(
                label: 'Change',
                value: '${totalChange >= 0 ? '+' : ''}${totalChange.toStringAsFixed(1)} kg',
                color: totalChange >= 0 ? Colors.red : Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.smallPadding),

        Row(
          children: [
            Expanded(
              child: _StatItem(
                label: 'Highest',
                value: '${maxWeight.toStringAsFixed(1)} kg',
                color: Colors.orange,
              ),
            ),
            Expanded(
              child: _StatItem(
                label: 'Lowest',
                value: '${minWeight.toStringAsFixed(1)} kg',
                color: Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}

class _WeightEntryCard extends StatelessWidget {
  final ProgressEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _WeightEntryCard({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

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
          '${entry.weight!.toStringAsFixed(1)} kg',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_formatDate(entry.date)),
            if (entry.notes?.isNotEmpty == true) ...[
              const SizedBox(height: 4),
              Text(
                entry.notes!,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                onEdit();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
          icon: const Icon(Icons.more_vert),
        ),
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