import 'package:flutter/material.dart';
import 'package:carelink_app/models/models.dart';
import 'package:carelink_app/services/database_service.dart';
import 'package:carelink_app/config/health_standards.dart';
import 'package:intl/intl.dart';

class MoodJournalScreen extends StatefulWidget {
  const MoodJournalScreen({super.key});

  @override
  State<MoodJournalScreen> createState() => _MoodJournalScreenState();
}

class _MoodJournalScreenState extends State<MoodJournalScreen> {
  List<MoodEntry> _moodEntries = [];

  final List<Map<String, dynamic>> _moods = [
    {'name': 'Happy', 'emoji': '😊', 'color': Colors.yellow},
    {'name': 'Sad', 'emoji': '😢', 'color': Colors.blue},
    {'name': 'Anxious', 'emoji': '😰', 'color': Colors.red},
    {'name': 'Calm', 'emoji': '😌', 'color': Colors.green},
    {'name': 'Excited', 'emoji': '🤩', 'color': Colors.orange},
    {'name': 'Angry', 'emoji': '😠', 'color': Colors.redAccent},
    {'name': 'Confused', 'emoji': '😕', 'color': Colors.grey},
    {'name': 'Grateful', 'emoji': '🙏', 'color': Colors.purple},
  ];

  @override
  void initState() {
    super.initState();
    _loadMoodEntries();
  }

  Future<void> _loadMoodEntries() async {
    final entries = await DatabaseService.instance.getMoodEntries();
    setState(() {
      _moodEntries = entries;
    });
  }

  Future<void> _addMoodEntry() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddMoodEntryDialog(moods: _moods),
    );

    if (result != null) {
      final entry = MoodEntry(
        mood: result['mood'],
        notes: result['notes'],
        rating: result['rating'],
        timestamp: DateTime.now(),
      );

      await DatabaseService.instance.insertMoodEntry(entry);
      _loadMoodEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Journal'),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              // TODO: Navigate to mood analytics
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildMoodOverview(),
          Expanded(child: _buildMoodEntriesList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMoodEntry,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMoodOverview() {
    if (_moodEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    final todayEntries = _moodEntries.where((entry) {
      final today = DateTime.now();
      return entry.timestamp.day == today.day &&
          entry.timestamp.month == today.month &&
          entry.timestamp.year == today.year;
    }).toList();

    final weekEntries = _moodEntries.where((entry) {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      return entry.timestamp.isAfter(weekAgo);
    }).toList();

    final averageWeeklyMood = weekEntries.isNotEmpty
        ? weekEntries.map((e) => e.rating).reduce((a, b) => a + b) / weekEntries.length
        : 0.0;

    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.1),
            Theme.of(context).primaryColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'Today',
                todayEntries.length.toString(),
                'entries',
              ),
              _buildStatItem(
                'This Week',
                weekEntries.length.toString(),
                'entries',
              ),
              _buildStatItem(
                'Average',
                averageWeeklyMood.toStringAsFixed(1),
                'rating',
              ),
            ],
          ),
          if (todayEntries.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Today\'s Moods',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: todayEntries.map((entry) {
                final moodData = _moods.firstWhere(
                  (m) => m['name'] == entry.mood,
                  orElse: () => _moods.first,
                );
                return Chip(
                  avatar: Text(moodData['emoji']),
                  label: Text(entry.mood),
                  backgroundColor: moodData['color'].withOpacity(0.2),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String title, String value, String subtitle) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildMoodEntriesList() {
    if (_moodEntries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mood, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No mood entries yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Start tracking your mood to see patterns',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _moodEntries.length,
      itemBuilder: (context, index) {
        final entry = _moodEntries[index];
        final moodData = _moods.firstWhere(
          (m) => m['name'] == entry.mood,
          orElse: () => _moods.first,
        );

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: moodData['color'].withOpacity(0.2),
              child: Text(
                moodData['emoji'],
                style: const TextStyle(fontSize: 20),
              ),
            ),
            title: Row(
              children: [
                Text(entry.mood),
                const SizedBox(width: 8),
                ...List.generate(
                  5,
                  (i) => Icon(
                    Icons.star,
                    size: 16,
                    color: i < entry.rating / 2
                        ? Colors.amber
                        : Colors.grey.shade300,
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.notes != null && entry.notes!.isNotEmpty)
                  Text(entry.notes!),
                const SizedBox(height: 4),
                Text(
                  DateFormat('MMM d, y • h:mm a').format(entry.timestamp),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  // TODO: Implement edit mood entry
                } else if (value == 'delete') {
                  // TODO: Implement delete mood entry
                }
              },
            ),
          ),
        );
      },
    );
  }
}

class AddMoodEntryDialog extends StatefulWidget {
  final List<Map<String, dynamic>> moods;

  const AddMoodEntryDialog({super.key, required this.moods});

  @override
  State<AddMoodEntryDialog> createState() => _AddMoodEntryDialogState();
}

class _AddMoodEntryDialogState extends State<AddMoodEntryDialog> {
  String? _selectedMood;
  int _rating = 5;
  final _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('How are you feeling?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select your mood:'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.moods.map((mood) {
                final isSelected = _selectedMood == mood['name'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedMood = mood['name'];
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? mood['color'].withOpacity(0.3)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? mood['color']
                            : Colors.grey.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(mood['emoji'], style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 4),
                        Text(mood['name']),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Rate your mood (1-10):'),
            const SizedBox(height: 8),
            Slider(
              value: _rating.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: _rating.toString(),
              onChanged: (value) {
                setState(() {
                  _rating = value.round();
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedMood != null
              ? () {
                  Navigator.of(context).pop({
                    'mood': _selectedMood,
                    'rating': _rating,
                    'notes': _notesController.text,
                  });
                }
              : null,
          child: const Text('Save'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
}