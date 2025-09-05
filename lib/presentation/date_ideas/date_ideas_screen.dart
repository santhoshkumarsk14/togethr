import 'package:flutter/material.dart';
import '../../core/services/date_idea_service.dart';
import '../../core/models/date_idea_model.dart';

class DateIdeasScreen extends StatefulWidget {
  const DateIdeasScreen({super.key});

  @override
  State<DateIdeasScreen> createState() => _DateIdeasScreenState();
}

class _DateIdeasScreenState extends State<DateIdeasScreen> {
  DateIdeaModel? _randomIdea;
  bool _loadingRandom = false;

  void _getRandomIdea() async {
    setState(() => _loadingRandom = true);
    try {
      final idea = await DateIdeaService().getRandomDateIdea();
      setState(() => _randomIdea = idea);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch: \\${e.toString()}')),
      );
    } finally {
      setState(() => _loadingRandom = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Date Ideas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _loadingRandom ? null : _getRandomIdea,
                    icon: const Icon(Icons.casino),
                    label: const Text('Surprise Me!'),
                  ),
                ),
              ],
            ),
          ),
          if (_randomIdea != null)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                title: Text(_randomIdea!.title),
                subtitle: Text(_randomIdea!.description),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () async {
                    try {
                      await DateIdeaService().addFavorite(_randomIdea!.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Added to favorites!')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed: \\${e.toString()}')),
                      );
                    }
                  },
                ),
              ),
            ),
          Expanded(
            child: StreamBuilder<List<DateIdeaModel>>(
              stream: DateIdeaService().getDateIdeas(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: \\${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final ideas = snapshot.data!;
                if (ideas.isEmpty) {
                  return const Center(child: Text('No date ideas yet.'));
                }
                return ListView.builder(
                  itemCount: ideas.length,
                  itemBuilder: (context, i) {
                    final idea = ideas[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(idea.title),
                        subtitle: Text(idea.description),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite_border),
                          onPressed: () async {
                            try {
                              await DateIdeaService().addFavorite(idea.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Added to favorites!')),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed: \\${e.toString()}')),
                              );
                            }
                          },
                        ),
                      ),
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