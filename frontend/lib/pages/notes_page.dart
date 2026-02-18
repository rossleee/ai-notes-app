import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<Map<String, dynamic>> _notes = [];
  bool _isLoading = true;
  String? _selectedTag;

  @override
  void initState() {
    super.initState();
    _fetchNotes();
  }

  Future<void> _fetchNotes() async {
    setState(() => _isLoading = true);
    try {
      final notes = await SupabaseService.fetchNotes();
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to load notes');
    }
  }

  List<String> get _allTags {
    final tags = <String>{};
    for (final note in _notes) {
      final noteTags = note['tags'] as List<dynamic>?;
      if (noteTags != null) {
        tags.addAll(noteTags.cast<String>());
      }
    }
    return tags.toList()..sort();
  }

  List<Map<String, dynamic>> get _filteredNotes {
    if (_selectedTag == null) return _notes;
    return _notes.where((note) {
      final tags = note['tags'] as List<dynamic>?;
      return tags?.contains(_selectedTag) ?? false;
    }).toList();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Notes - Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchNotes,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_allTags.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedTag == null,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTag = selected ? null : _selectedTag;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  ..._allTags.map((tag) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(tag),
                        selected: _selectedTag == tag,
                        onSelected: (selected) {
                          setState(() {
                            _selectedTag = selected ? tag : null;
                          });
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredNotes.isEmpty
                    ? const Center(
                        child: Text('No notes yet. Add your first note!'),
                      )
                    : ListView.builder(
                        itemCount: _filteredNotes.length,
                        itemBuilder: (context, index) {
                          final note = _filteredNotes[index];
                          final createdAt = note['created_at'] as String?;
                          final tags = note['tags'] as List<dynamic>?;

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListTile(
                                  title: Text(
                                    note['content'] as String,
                                    style: const TextStyle(
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: createdAt != null
                                      ? Text(
                                          DateTime.parse(createdAt)
                                              .toLocal()
                                              .toString()
                                              .split(' ')[0],
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        )
                                      : null,
                                ),
                                if (tags != null && tags.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 0, 16, 12),
                                    child: Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: tags.map((tag) {
                                        return Chip(
                                          label: Text(
                                            tag as String,
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                          ),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        );
                                      }).toList(),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
