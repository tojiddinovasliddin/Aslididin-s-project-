import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_strings.dart';
import 'database_helper.dart';
import 'notification_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.languageCode,
    required this.userName,
    required this.categories,
    required this.onOpenCalendar,
    required this.onOpenStats,
    required this.onOpenSettings,
  });

  final String languageCode;
  final String userName;
  final List<String> categories;
  final VoidCallback onOpenCalendar;
  final VoidCallback onOpenStats;
  final VoidCallback onOpenSettings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  List<Task> _tasks = [];
  String _selectedStatusFilter = 'all';
  String _selectedCategoryFilter = 'all';
  DateTime? _selectedDateFilter;
  String _selectedSort = 'date';
  String _searchQuery = '';

  AppStrings get strings => AppStrings(widget.languageCode);
  DateFormat get _dateFormat =>
      DateFormat('dd MMM yyyy', strings.intlLocaleCode);
  DateFormat get _timeFormat => DateFormat('HH:mm', strings.intlLocaleCode);
  Color get _primary => Theme.of(context).colorScheme.primary;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _surfaceAlt =>
      Theme.of(context).colorScheme.surfaceContainerHighest;
  Color get _onSurface => Theme.of(context).colorScheme.onSurface;
  Color get _onSurfaceVariant => Theme.of(context).colorScheme.onSurfaceVariant;
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
    _loadTasks();
  }

  @override
  void didUpdateWidget(HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.languageCode != widget.languageCode) {
      setState(() {
        // Trigger rebuild to apply new language
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final tasks = await _dbHelper.getTasks(userName: widget.userName);
    if (!mounted) {
      return;
    }

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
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

  int get _pendingCount =>
      _tasks.where((task) => task.status == 'pending').length;

  int get _completedCount =>
      _tasks.where((task) => task.status == 'completed').length;

  int get _overdueCount {
    final now = DateTime.now();
    return _tasks
        .where(
          (task) => task.status == 'overdue' || task.dateTime.isBefore(now),
        )
        .length;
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
    final items = _tasks.where((task) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery);
      final matchesStatus =
          _selectedStatusFilter == 'all' ||
          task.status == _selectedStatusFilter;
      final matchesCategory =
          _selectedCategoryFilter == 'all' ||
          task.category == _selectedCategoryFilter;
      final matchesDate =
          _selectedDateFilter == null ||
          task.dateTime.isAfter(
            _selectedDateFilter!.subtract(const Duration(days: 1)),
          );
      return matchesSearch && matchesStatus && matchesCategory && matchesDate;
    }).toList();

    switch (_selectedSort) {
      case 'status':
        items.sort((a, b) => a.status.compareTo(b.status));
        break;
      case 'category':
        items.sort((a, b) => a.category.compareTo(b.category));
        break;
      case 'priority':
        items.sort(
          (a, b) => _priorityWeight(
            b.priority,
          ).compareTo(_priorityWeight(a.priority)),
        );
        break;
      default:
        items.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    }

    return items;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF22C55E);
      case 'overdue':
        return const Color(0xFFF43F5E);
      default:
        return _primary;
    }
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'design':
        return _primary.withValues(alpha: 0.15);
      case 'development':
        return const Color(0xFFE8F1FF);
      case 'setup':
        return const Color(0xFFE6F9EC);
      case 'testing':
        return const Color(0xFFFFF1E5);
      default:
        return _surfaceAlt.withValues(alpha: _isDark ? 0.55 : 1);
    }
  }

  Color _categoryTextColor(String category) {
    switch (category) {
      case 'design':
        return _primary;
      case 'development':
        return const Color(0xFF2563EB);
      case 'setup':
        return const Color(0xFF16A34A);
      case 'testing':
        return const Color(0xFFD97706);
      default:
        return _onSurfaceVariant;
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'high':
        return const Color(0xFFF43F5E);
      case 'low':
        return const Color(0xFF22C55E);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  Future<void> _showTaskDialog([Task? task]) async {
    final titleController = TextEditingController(text: task?.title ?? '');
    final descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    DateTime selectedDate = DateUtils.dateOnly(
      task?.dateTime ?? DateTime.now(),
    );
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(
      task?.dateTime ?? DateTime.now(),
    );
    String selectedStatus = task?.status ?? 'pending';
    String selectedCategory =
        task?.category ??
        (widget.categories.contains('development')
            ? 'development'
            : (widget.categories.isNotEmpty
                  ? widget.categories.first
                  : 'general'));
    String selectedPriority = task?.priority ?? 'medium';
    bool reminderEnabled = task?.reminderEnabled ?? true;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 54,
                          height: 5,
                          decoration: BoxDecoration(
                            color: _onSurfaceVariant.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        task == null
                            ? strings.get('createTask')
                            : strings.get('editTask'),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: _onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: titleController,
                        label: strings.get('taskTitle'),
                        hint: strings.get('taskTitleHintHome'),
                        icon: Icons.edit_note_rounded,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: descriptionController,
                        label: strings.get('description'),
                        hint: strings.get('optionalDetails'),
                        icon: Icons.notes_rounded,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildSelectorTile(
                              label: strings.get('date'),
                              value: DateFormat(
                                'd MMM yyyy',
                                strings.intlLocaleCode,
                              ).format(selectedDate),
                              icon: Icons.calendar_today_rounded,
                              onTap: () async {
                                final pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: selectedDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2100),
                                );
                                if (pickedDate != null) {
                                  setModalState(() {
                                    selectedDate = DateUtils.dateOnly(
                                      pickedDate,
                                    );
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSelectorTile(
                              label: strings.get('time'),
                              value: selectedTime.format(context),
                              icon: Icons.schedule_rounded,
                              onTap: () async {
                                final pickedTime = await showTimePicker(
                                  context: context,
                                  initialTime: selectedTime,
                                );
                                if (pickedTime != null) {
                                  setModalState(() {
                                    selectedTime = pickedTime;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDropdownField(
                              label: strings.get('status'),
                              value: selectedStatus,
                              items: const ['pending', 'completed', 'overdue'],
                              onChanged: (value) {
                                if (value != null) {
                                  setModalState(() {
                                    selectedStatus = value;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDropdownField(
                              label: strings.get('priority'),
                              value: selectedPriority,
                              items: const ['low', 'medium', 'high'],
                              onChanged: (value) {
                                if (value != null) {
                                  setModalState(() {
                                    selectedPriority = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildDropdownField(
                        label: strings.get('category'),
                        value: selectedCategory,
                        items: widget.categories,
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() {
                              selectedCategory = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.get('reminder')),
                        value: reminderEnabled,
                        onChanged: (value) {
                          setModalState(() {
                            reminderEnabled = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: () async {
                            final title = titleController.text.trim();
                            if (title.isEmpty) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(
                                  content: Text(strings.get('enterTaskTitle')),
                                ),
                              );
                              return;
                            }

                            final taskDateTime = DateTime(
                              selectedDate.year,
                              selectedDate.month,
                              selectedDate.day,
                              selectedTime.hour,
                              selectedTime.minute,
                            );

                            if (task == null) {
                              final newId = await _dbHelper.insertTask(
                                Task(
                                  title: title,
                                  description: descriptionController.text
                                      .trim(),
                                  dateTime: taskDateTime,
                                  status: selectedStatus,
                                  category: selectedCategory,
                                  priority: selectedPriority,
                                  reminderEnabled: reminderEnabled,
                                  userName: widget.userName,
                                ),
                              );
                              await NotificationService.instance
                                  .scheduleTaskReminder(
                                    Task(
                                      id: newId,
                                      title: title,
                                      description: descriptionController.text
                                          .trim(),
                                      dateTime: taskDateTime,
                                      status: selectedStatus,
                                      category: selectedCategory,
                                      priority: selectedPriority,
                                      reminderEnabled: reminderEnabled,
                                      userName: widget.userName,
                                    ),
                                  );
                            } else {
                              task
                                ..title = title
                                ..description = descriptionController.text
                                    .trim()
                                ..dateTime = taskDateTime
                                ..status = selectedStatus
                                ..category = selectedCategory
                                ..priority = selectedPriority
                                ..reminderEnabled = reminderEnabled;
                              await _dbHelper.updateTask(task);
                              if (task.id != null) {
                                await NotificationService.instance
                                    .cancelTaskReminder(task.id!);
                                await NotificationService.instance
                                    .scheduleTaskReminder(task);
                              }
                            }

                            if (!mounted || !sheetContext.mounted) {
                              return;
                            }

                            Navigator.pop(sheetContext, true);
                          },
                          child: Text(
                            task == null
                                ? strings.get('saveTask')
                                : strings.get('updateTask'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();

    if (!mounted || saved != true) {
      return;
    }

    await _loadTasks();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: _primary),
      ),
    );
  }

  Widget _buildSelectorTile({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surfaceAlt.withValues(alpha: _isDark ? 0.45 : 1),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _primary),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: _onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.w700, color: _onSurface),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: items.contains(value)
          ? value
          : (items.isNotEmpty ? items.first : null),
      items: items
          .map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(
                label == strings.get('category')
                    ? strings.categoryKeyToLabel(item)
                    : _translatedOption(item),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }

  String _translatedOption(String value) {
    switch (value) {
      case 'pending':
      case 'completed':
      case 'overdue':
        return strings.statusLabel(value);
      case 'low':
      case 'medium':
      case 'high':
        return strings.priorityLabel(value);
      default:
        return value; // For categories, handled separately
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _filteredTasks;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showTaskDialog,
        backgroundColor: _primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        child: const Icon(Icons.add_rounded, size: 34),
      ),
      body: RefreshIndicator(
        onRefresh: _loadTasks,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildHeroHeader(),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    _buildStatsRow(),
                    const SizedBox(height: 20),
                    _buildTaskToolbar(),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.get('myTasks'),
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onOpenCalendar,
                          child: Text(
                            strings.get('viewAll'),
                            style: TextStyle(
                              color: _primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (tasks.isEmpty)
                      _buildEmptyState()
                    else
                      ...tasks.take(6).map(_buildTaskTile),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? strings.get('goodMorning')
        : hour < 18
        ? strings.get('goodAfternoon')
        : strings.get('goodEvening');
    final gradientEnd = Color.lerp(_primary, Colors.black, 0.15) ?? _primary;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 56),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_primary, gradientEnd],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Text(
              '$greeting, ${widget.userName} 👋',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 29,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.get('letsGetTasksDone'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  Icon(Icons.search_rounded, color: _onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: strings.get('searchTasks'),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onOpenStats,
                    icon: Icon(Icons.tune_rounded, color: _onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskToolbar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['all', 'pending', 'completed', 'overdue'].map((
                    status,
                  ) {
                    final selected = _selectedStatusFilter == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          status == 'all'
                              ? strings.get('allTasks')
                              : strings.statusLabel(status),
                        ),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedStatusFilter = status;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            count: _tasks.length,
            label: strings.get('allTasks'),
            icon: Icons.assignment_rounded,
            iconColor: _primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            count: _pendingCount,
            label: strings.get('pending'),
            icon: Icons.access_time_filled_rounded,
            iconColor: const Color(0xFFF59E0B),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            count: _completedCount,
            label: strings.get('completed'),
            icon: Icons.check_circle_rounded,
            iconColor: const Color(0xFF22C55E),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            count: _overdueCount,
            label: strings.get('overdue'),
            icon: Icons.flag_rounded,
            iconColor: const Color(0xFFF43F5E),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required int count,
    required String label,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.18 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(
            '$count',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: _onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTile(Task task) {
    final statusColor = _statusColor(task.status);
    final categoryColor = _categoryColor(task.category);
    final categoryTextColor = _categoryTextColor(task.category);
    final priorityColor = _priorityColor(task.priority);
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _onSurface,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: _onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${_dateFormat.format(task.dateTime)}  •  ${_timeFormat.format(task.dateTime)}',
                        style: TextStyle(
                          color: _onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: categoryColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        strings.categoryKeyToLabel(task.category),
                        style: TextStyle(
                          color: categoryTextColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        strings.priorityLabel(task.priority),
                        style: TextStyle(
                          color: priorityColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _showTaskDialog(task);
              } else {
                _confirmDeleteTask(task);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'edit',
                child: Text(strings.get('edit')),
              ),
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

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.18 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.task_alt_rounded, size: 42, color: _primary),
          const SizedBox(height: 14),
          Text(
            strings.get('noTasksYet'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.get('createFirstTask'),
            textAlign: TextAlign.center,
            style: TextStyle(color: _onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: widget.onOpenSettings,
            child: Text(strings.get('openSettings')),
          ),
        ],
      ),
    );
  }
}
