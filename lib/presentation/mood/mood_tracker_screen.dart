import 'package:flutter/material.dart';
import '../../core/services/mood_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/models/mood_model.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  MoodType? _selectedMood;
  final _noteController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _userId;
  String? _partnerId;
  String? _coupleId;

  @override
  void initState() {
    super.initState();
    _initializeUserIds();
  }

  Future<void> _initializeUserIds() async {
    final currentUser = AuthService().currentUser;
    if (currentUser != null) {
      _userId = currentUser.id;
      _partnerId = await _getPartnerId(currentUser.id);
      if (_partnerId != null) {
        _coupleId = _generateCoupleId(currentUser.id, _partnerId!);
        setState(() {});
      }
    }
  }

  Future<String?> _getPartnerId(String userId) async {
    return await AuthService().getPartnerId(userId);
  }

  String _generateCoupleId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitMood() async {
    if (_selectedMood == null || _isSubmitting) return;
    setState(() { _isSubmitting = true; _errorMessage = null; });
    try {
      await MoodService().setTodayMood(
        userId: _userId!,
        coupleId: _coupleId!,
        mood: _selectedMood!,
        note: _noteController.text.trim(),
      );
      _noteController.clear();
      setState(() { _selectedMood = null; });
    } catch (e) {
      setState(() { _errorMessage = e.toString(); });
    } finally {
      setState(() { _isSubmitting = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null || _coupleId == null) {
      return const Scaffold(
        body: Center(child: Text('User or couple not found.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Tracker')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('How are you feeling today?'),
                Wrap(
                  spacing: 8,
                  children: MoodType.values.map((mood) => ChoiceChip(
                    label: Text(MoodModel(id: '', userId: '', coupleId: '', mood: mood, timestamp: DateTime.now(), createdAt: DateTime.now(), updatedAt: DateTime.now()).moodEmoji),
                    selected: _selectedMood == mood,
                    onSelected: (selected) => setState(() => _selectedMood = mood),
                  )).toList(),
                ),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(labelText: 'Add a note (optional)'),
                ),
                const SizedBox(height: 8),
                if (_errorMessage != null)
                  Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitMood,
                  child: _isSubmitting ? const CircularProgressIndicator() : const Text('Log Mood'),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<List<MoodModel>>(
              stream: MoodService().getMoodStream(_coupleId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final moods = snapshot.data ?? [];
                if (moods.isEmpty) {
                  return const Center(child: Text('No mood entries yet.'));
                }
                return ListView.builder(
                  itemCount: moods.length,
                  itemBuilder: (context, i) {
                    final mood = moods[i];
                    return ListTile(
                      leading: Text(mood.moodEmoji, style: const TextStyle(fontSize: 24)),
                      title: Text(mood.moodText),
                      subtitle: Text(mood.note ?? ''),
                      trailing: Text(mood.timestamp.toLocal().toString().substring(0, 16)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
} 