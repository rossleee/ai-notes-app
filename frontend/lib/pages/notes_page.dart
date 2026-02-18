import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Color _getTagColor(dynamic tag) {
    final tagColors = {
      'work': const Color(0xFF3B82F6),
      'personal': const Color(0xFF10B981),
      'shopping': const Color(0xFFF59E0B),
      'health': const Color(0xFFEF4444),
      'meeting': const Color(0xFF8B5CF6),
      'urgent': const Color(0xFFEC4899),
      'ideas': const Color(0xFF06B6D4),
      'learning': const Color(0xFF8B5CF6),
      'finance': const Color(0xFF10B981),
      'travel': const Color(0xFFF59E0B),
    };
    final tagStr = tag?.toString().toLowerCase() ?? '';
    return tagColors[tagStr] ?? const Color(0xFF6B7280);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final accentColor = const Color(0xFF8B5CF6);
    final gradientColors = [
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
    ];

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0F0F1A) : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '我的记事',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: isDarkMode ? Colors.white : Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_filteredNotes.length} 条记录',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode
                              ? Colors.white.withOpacity(0.5)
                              : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF1A1A2E)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.refresh, size: 22),
                      onPressed: _fetchTodos,
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.7)
                          : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),

            // Tag Filter Chips
            if (_allTags.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 16, bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildFilterChip('全部', null, isDarkMode),
                      const SizedBox(width: 10),
                      ..._allTags.map((tag) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: _buildFilterChip(tag, tag, isDarkMode),
                        );
                      }),
                    ],
                  ),
                ),
              ),

            // Notes List
            Expanded(
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                              color: accentColor,
                              strokeWidth: 3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '加载中...',
                            style: TextStyle(
                              color: isDarkMode
                                  ? Colors.white.withOpacity(0.5)
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _filteredNotes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: (isDarkMode
                                          ? const Color(0xFF1A1A2E)
                                          : Colors.white)
                                      .withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Icon(
                                  Icons.note_add,
                                  size: 64,
                                  color: accentColor.withOpacity(0.5),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                _selectedTag == null
                                    ? '还没有记录'
                                    : '没有找到相关记录',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDarkMode
                                      ? Colors.white.withOpacity(0.7)
                                      : Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '点击下方 + 按钮添加第一条记录',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDarkMode
                                      ? Colors.white.withOpacity(0.4)
                                      : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _filteredNotes.length,
                          itemBuilder: (context, index) {
                            final note = _filteredNotes[index];
                            final createdAt = note['created_at'] as String?;
                            final tags = note['tags'] as List<dynamic>?;

                            return _buildNoteCard(note, createdAt, tags, isDarkMode);
                          },
                        ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Future<void> _fetchTodos() async {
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

  Widget _buildFilterChip(String label, String? tag, bool isDarkMode) {
    final isSelected = _selectedTag == tag;
    final accentColor = const Color(0xFF8B5CF6);
    final color = tag != null ? _getTagColor(tag) : accentColor;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTag = isSelected ? null : tag;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    color.withOpacity(0.8),
                    color,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected
              ? null
              : (isDarkMode ? const Color(0xFF1A1A2E) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: isSelected
              ? null
              : Border.all(
                  color: (isDarkMode
                          ? Colors.white
                          : Colors.grey.shade300)
                      .withOpacity(0.3),
                ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tag != null)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            if (tag != null) const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard(
    Map<String, dynamic> note,
    String? createdAt,
    List<dynamic>? tags,
    bool isDarkMode,
  ) {
    final accentColor = const Color(0xFF8B5CF6);
    final gradientColors = [
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main content
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time badge
                if (createdAt != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradientColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatDate(createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  note['content'] as String,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.6,
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.9)
                        : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),

          // Tags row
          if (tags != null && tags.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags.map((tag) {
                  final color = _getTagColor(tag);
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: color.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tag as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      
      if (date.year == now.year && date.month == now.month) {
        if (date.day == now.day) {
          return '今天';
        } else if (date.day == now.day - 1) {
          return '昨天';
        } else if (date.day == now.day + 1) {
          return '明天';
        }
      }
      
      return DateFormat('M月d日').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
