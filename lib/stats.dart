import 'package:flutter/material.dart';

import 'app_strings.dart';
import 'database_helper.dart';
import 'notification_service.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({
    super.key,
    required this.languageCode,
    required this.userName,
    this.isVisible = false,
  });

  final String languageCode;
  final String userName;
  final bool isVisible;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  List<Task> _tasks = [];
  String _selectedFilter = 'all';
  String _selectedSort = 'date';
  String _searchQuery = '';

  AppStrings get strings => AppStrings(widget.languageCode);
  Color get _primary => Theme.of(context).colorScheme.primary;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _onSurface => Theme.of(context).colorScheme.onSurface;
  Color get _onSurfaceVariant => Theme.of(context).colorScheme.onSurfaceVariant;
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void didUpdateWidget(StatsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.languageCode != widget.languageCode) {
      setState(() {
        // Trigger rebuild to apply new language
      });
    }
    if (!oldWidget.isVisible && widget.isVisible) {
      _loadTasks();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final tasks = await _dbHelper.getTasks(userName: widget.userName);
    if (!mounted) {
      return;
    }

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  int _countForStatus(String status) {
    return _tasks.where((task) => task.status == status).length;
  }

  int _priorityWeight(String priority) {
    switch (priority) {
      case 'high':
        return 3;
      case 'low':
        return 1;
      default:
        return 2;
    }
  }

  List<Task> get _filteredTasks {
    final tasks = _tasks.where((task) {
      final matchesFilter = _searchQuery.isNotEmpty
          ? true
          : (_selectedFilter == 'all' || task.status == _selectedFilter);
      final matchesSearch =
          _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery);
      return matchesFilter && matchesSearch;
    }).toList();

    if (_searchQuery.isEmpty) {
      switch (_selectedSort) {
        case 'status':
          tasks.sort((a, b) => a.status.compareTo(b.status));
          break;
        case 'category':
          tasks.sort((a, b) => a.category.compareTo(b.category));
          break;
        case 'priority':
          tasks.sort(
            (a, b) => _priorityWeight(
              b.priority,
            ).compareTo(_priorityWeight(a.priority)),
          );
          break;
        default:
          tasks.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      }
    }

    return tasks;
  }

  Future<void> _toggleTaskCompletion(Task task) async {
    task.status = task.status == 'completed' ? 'pending' : 'completed';
    await _dbHelper.updateTask(task);
    if (task.id != null) {
      if (task.status == 'completed') {
        await NotificationService.instance.cancelTaskReminder(task.id!);
      } else {
        await NotificationService.instance.scheduleTaskReminder(task);
      }
    }
    await _loadTasks();
  }

  Future<void> _confirmDeleteTask(Task task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(strings.get('deleteTaskTitle')),
        content: Text(strings.get('deleteTaskMessage')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.get('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.get('confirmDelete')),
          ),
        ],
      ),
    );

    if (shouldDelete != true || task.id == null) {
      return;
    }

    await _dbHelper.deleteTask(task.id!);
    await NotificationService.instance.cancelTaskReminder(task.id!);
    await _loadTasks();
  }

  Color _colorForFilter(String filterKey) {
    switch (filterKey) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'completed':
        return const Color(0xFF22C55E);
      case 'overdue':
        return const Color(0xFFF43F5E);
      default:
        return _primary;
    }
  }

  String _titleForFilter(String filterKey) {
    switch (filterKey) {
      case 'pending':
        return strings.get('pending');
      case 'completed':
        return strings.get('completed');
      case 'overdue':
        return strings.get('overdue');
      default:
        return strings.get('allTasks');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = _filteredTasks;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTasks,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                strings.get('stats'),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.get('statsSummary'),
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 18),
              _buildToolbar(),
              const SizedBox(height: 20),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 120),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_searchQuery.isNotEmpty) ...[
                Text(
                  strings.get('allTasks'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: _onSurface,
                  ),
                ),
                const SizedBox(height: 14),
                if (filteredTasks.isEmpty)
                  _buildEmptyCard()
                else
                  ...filteredTasks.map(_buildTaskCard),
              ] else ...[
                _buildFilterCard(
                  filterKey: 'all',
                  title: strings.get('allTasks'),
                  value: '${_tasks.length}',
                ),
                const SizedBox(height: 14),
                _buildFilterCard(
                  filterKey: 'pending',
                  title: strings.get('pending'),
                  value: '${_countForStatus('pending')}',
                ),
                const SizedBox(height: 14),
                _buildFilterCard(
                  filterKey: 'completed',
                  title: strings.get('completed'),
                  value: '${_countForStatus('completed')}',
                ),
                const SizedBox(height: 14),
                _buildFilterCard(
                  filterKey: 'overdue',
                  title: strings.get('overdue'),
                  value: '${_countForStatus('overdue')}',
                ),
                const SizedBox(height: 28),
                Text(
                  _titleForFilter(_selectedFilter),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: _onSurface,
                  ),
                ),
                const SizedBox(height: 14),
                if (filteredTasks.isEmpty)
                  _buildEmptyCard()
                else
                  ...filteredTasks.map(_buildTaskCard),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                Icon(Icons.search_rounded, color: _onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: strings.get('searchInStats'),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterCard({
    required String filterKey,
    required String title,
    required String value,
  }) {
    final color = _colorForFilter(filterKey);
    final isSelected = _selectedFilter == filterKey;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        setState(() {
          _selectedFilter = filterKey;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.14)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isDark ? 0.18 : 0.05),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(Icons.insights_rounded, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _onSurface,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    final statusColor = _colorForFilter(task.status);
    final isDone = task.status == 'completed';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.18 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _toggleTaskCompletion(task),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? statusColor : Colors.transparent,
                border: Border.all(color: statusColor, width: 2),
              ),
              child: isDone
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _onSurface,
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _confirmDeleteTask(task);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(strings.get('delete')),
              ),
            ],
            icon: Icon(Icons.more_vert, color: _onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.18 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.insights_rounded, color: _primary, size: 40),
          const SizedBox(height: 12),
          Text(
            strings.get('noTasksYet'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.get('statsSummary'),
            textAlign: TextAlign.center,
            style: TextStyle(color: _onSurfaceVariant, height: 1.4),
          ),
        ],
      ),
    );
  }
}
