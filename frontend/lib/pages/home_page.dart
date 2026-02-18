import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/supabase_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Map<String, dynamic>> _todos = [];
  List<Map<String, dynamic>> _selectedDayTodos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _fetchTodos();
  }

  Future<void> _fetchTodos() async {
    setState(() => _isLoading = true);
    try {
      final todos = await SupabaseService.fetchTodos();
      setState(() {
        _todos = todos;
        _updateSelectedDayTodos();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to load todos');
    }
  }

  void _updateSelectedDayTodos() {
    if (_selectedDay == null) return;
    
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDay!);
    _selectedDayTodos = _todos.where((todo) {
      final todoDate = todo['due_date'] as String?;
      return todoDate != null && todoDate == dateStr;
    }).toList();
  }

  Future<void> _toggleTodoCompletion(String id, bool currentStatus) async {
    try {
      await SupabaseService.updateTodo(id, isCompleted: !currentStatus);
      await _fetchTodos();
    } catch (e) {
      _showError('Failed to update todo');
    }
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
        title: const Text('AI Notes - Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchTodos,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) {
                    return isSameDay(_selectedDay, day);
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                      _updateSelectedDayTodos();
                    });
                  },
                  onFormatChanged: (format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  },
                  eventLoader: (day) {
                    final dateStr = DateFormat('yyyy-MM-dd').format(day);
                    return _todos
                        .where((todo) => todo['due_date'] == dateStr)
                        .toList();
                  },
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Icon(Icons.event),
                      const SizedBox(width: 8),
                      Text(
                        '${DateFormat('yyyy-MM-dd').format(_selectedDay ?? DateTime.now())} Tasks',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _selectedDayTodos.isEmpty
                      ? const Center(
                          child: Text('No tasks for this day'),
                        )
                      : ListView.builder(
                          itemCount: _selectedDayTodos.length,
                          itemBuilder: (context, index) {
                            final todo = _selectedDayTodos[index];
                            final isCompleted = todo['is_completed'] as bool;
                            
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              child: ListTile(
                                leading: Checkbox(
                                  value: isCompleted,
                                  onChanged: (value) {
                                    _toggleTodoCompletion(
                                      todo['id'] as String,
                                      isCompleted,
                                    );
                                  },
                                ),
                                title: Text(
                                  todo['content'] as String,
                                  style: TextStyle(
                                    decoration: isCompleted
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                subtitle: todo['tags'] != null
                                    ? Wrap(
                                        spacing: 4,
                                        children:
                                            (todo['tags'] as List<dynamic>)
                                                .map((tag) => Chip(
                                                      label: Text(
                                                        tag as String,
                                                        style:
                                                            const TextStyle(
                                                          fontSize: 10,
                                                        ),
                                                      ),
                                                      materialTapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ))
                                                .toList(),
                                      )
                                    : null,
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
