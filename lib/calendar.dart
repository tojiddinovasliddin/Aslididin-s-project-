import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_strings.dart';
import 'database_helper.dart';
import 'notification_service.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    required this.languageCode,
    required this.categories,
    required this.userName,
    this.showBottomNavigation = true,
    this.isVisible = false,
  });

  final String languageCode;
  final List<String> categories;
  final String userName;
  final bool showBottomNavigation;
  final bool isVisible;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  static const List<String> _statuses = ['pending', 'completed', 'overdue'];
  bool _isLoading = true;
  List<Task> _tasks = [];
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  DateTime _weekAnchor = DateUtils.dateOnly(DateTime.now());
  int _selectedBottomIndex = 1;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatusFilter = 'all';
  String _selectedSort = 'date';

  AppStrings get strings => AppStrings(widget.languageCode);
  DateFormat get _monthFormat =>
      DateFormat('MMMM yyyy', strings.intlLocaleCode);
  DateFormat get _fullDateFormat =>
      DateFormat('EEEE, d MMMM yyyy', strings.intlLocaleCode);
  DateFormat get _weekDayFormat => DateFormat('EEE', strings.intlLocaleCode);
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
    _weekAnchor = _startOfWeek(_selectedDate);
    _loadTasks();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void didUpdateWidget(CalendarPage oldWidget) {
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

  DateTime _startOfWeek(DateTime date) {
    final normalized = DateUtils.dateOnly(date);
    final weekday = normalized.weekday;
    return normalized.subtract(Duration(days: weekday - 1));
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<DateTime> get _visibleWeek {
    return List.generate(
      7,
      (index) => DateUtils.dateOnly(_weekAnchor.add(Duration(days: index))),
    );
  }

  List<Task> get _selectedTasks {
    final items = _tasks
        .where((task) => _isSameDate(task.dateTime, _selectedDate))
        .toList();
    items.retainWhere((task) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery) ||
          task.category.toLowerCase().contains(_searchQuery) ||
          task.description.toLowerCase().contains(_searchQuery);
      final matchesStatus =
          _selectedStatusFilter == 'all' ||
          task.status == _selectedStatusFilter;
      return matchesSearch && matchesStatus;
    });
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

  int get _pendingCount =>
      _selectedTasks.where((task) => task.status == 'pending').length;

  int get _completedCount =>
      _selectedTasks.where((task) => task.status == 'completed').length;

  int get _overdueCount {
    final now = DateTime.now();
    return _selectedTasks
        .where(
          (task) => task.status == 'overdue' || task.dateTime.isBefore(now),
        )
        .length;
  }

  int _taskCountForDate(DateTime date) {
    return _tasks.where((task) => _isSameDate(task.dateTime, date)).length;
  }

  Color _accentForStatus(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF22C55E);
      case 'overdue':
        return const Color(0xFFF43F5E);
      default:
        return _primary;
    }
  }

  Color _softColorForStatus(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFFEAFBF0);
      case 'overdue':
        return const Color(0xFFFFEEF2);
      default:
        return _primary.withValues(alpha: 0.14);
    }
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Design':
        return Icons.brush_outlined;
      case 'Development':
        return Icons.folder_open_outlined;
      case 'Important':
        return Icons.event_note_outlined;
      case 'Personal':
        return Icons.favorite_border_rounded;
      default:
        return Icons.people_outline_rounded;
    }
  }

  Future<void> _saveTask({
    required String title,
    required String description,
    required DateTime dateTime,
    required String status,
    required String category,
    required String priority,
    required bool reminderEnabled,
    Task? existingTask,
  }) async {
    if (existingTask == null) {
      final id = await _dbHelper.insertTask(
        Task(
          title: title,
          description: description,
          dateTime: dateTime,
          status: status,
          category: category,
          priority: priority,
          reminderEnabled: reminderEnabled,
          userName: widget.userName,
        ),
      );
      await NotificationService.instance.scheduleTaskReminder(
        Task(
          id: id,
          title: title,
          description: description,
          dateTime: dateTime,
          status: status,
          category: category,
          priority: priority,
          reminderEnabled: reminderEnabled,
          userName: widget.userName,
        ),
      );
    } else {
      existingTask
        ..title = title
        ..description = description
        ..dateTime = dateTime
        ..status = status
        ..category = category
        ..priority = priority
        ..reminderEnabled = reminderEnabled;
      await _dbHelper.updateTask(existingTask);
      if (existingTask.id != null) {
        await NotificationService.instance.cancelTaskReminder(existingTask.id!);
        await NotificationService.instance.scheduleTaskReminder(existingTask);
      }
    }

    await _loadTasks();

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedDate = DateUtils.dateOnly(dateTime);
      _weekAnchor = _startOfWeek(dateTime);
    });
  }

  Future<void> _deleteTask(Task task) async {
    if (task.id == null) {
      return;
    }

    await _dbHelper.deleteTask(task.id!);
    await NotificationService.instance.cancelTaskReminder(task.id!);
    await _loadTasks();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" ${strings.get('deleted')}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

    if (shouldDelete == true) {
      await _deleteTask(task);
    }
  }

  Future<void> _pickAnyDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate == null || !mounted) {
      return;
    }

    setState(() {
      _selectedDate = DateUtils.dateOnly(pickedDate);
      _weekAnchor = _startOfWeek(_selectedDate);
    });
  }

  Future<void> _showTaskDialog([Task? task]) async {
    final titleController = TextEditingController(text: task?.title ?? '');
    final descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    DateTime selectedDate = DateUtils.dateOnly(task?.dateTime ?? _selectedDate);
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(
      task?.dateTime ?? DateTime.now(),
    );
    String selectedStatus = task?.status ?? 'pending';
    String selectedCategory =
        task?.category ??
        (widget.categories.contains('General')
            ? 'General'
            : (widget.categories.isNotEmpty
                  ? widget.categories.first
                  : 'General'));
    String selectedPriority = task?.priority ?? 'medium';
    bool reminderEnabled = task?.reminderEnabled ?? true;

    await showModalBottomSheet<bool>(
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
                          ? strings.get('addNewTask')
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
                      hint: strings.get('taskTitleHintCalendar'),
                      icon: Icons.edit_note_rounded,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: descriptionController,
                      label: strings.get('description'),
                      hint: strings.get('optionalTaskDetails'),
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
                            icon: Icons.calendar_month_rounded,
                            onTap: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (pickedDate != null) {
                                setModalState(() {
                                  selectedDate = DateUtils.dateOnly(pickedDate);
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
                            items: _statuses,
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(strings.get('reminder')),
                            value: reminderEnabled,
                            onChanged: (value) {
                              setModalState(() {
                                reminderEnabled = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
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
                                behavior: SnackBarBehavior.floating,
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

                          if (!mounted || !sheetContext.mounted) {
                            return;
                          }

                          Navigator.pop(sheetContext, true);

                          await _saveTask(
                            title: title,
                            description: descriptionController.text.trim(),
                            dateTime: taskDateTime,
                            status: selectedStatus,
                            category: selectedCategory,
                            priority: selectedPriority,
                            reminderEnabled: reminderEnabled,
                            existingTask: task,
                          );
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
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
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
      initialValue: value,
      items: items
          .map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(_translatedOption(item)),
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
        return strings.categoryLabel(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedTasks = _selectedTasks;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadTasks,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: 14),
                    _buildToolbar(),
                    const SizedBox(height: 18),
                    _buildWeekCalendar(),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _fullDateFormat.format(_selectedDate),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _onSurface,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedDate = DateUtils.dateOnly(
                                DateTime.now(),
                              );
                              _weekAnchor = _startOfWeek(_selectedDate);
                            });
                          },
                          child: Text(
                            strings.get('today'),
                            style: TextStyle(
                              color: _primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildStatsRow(selectedTasks),
                    const SizedBox(height: 20),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (selectedTasks.isEmpty)
                      _buildEmptyCard()
                    else
                      ...selectedTasks.map(_buildTaskCard),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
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
                        onPressed: _showTaskDialog,
                        icon: const Icon(Icons.add_rounded),
                        label: Text(strings.get('addNewTask')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.showBottomNavigation) _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Expanded(
          child: Text(
            strings.get('calendar'),
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: _onSurface,
            ),
          ),
        ),
        IconButton(
          onPressed: _pickAnyDate,
          icon: Icon(Icons.calendar_today_outlined, color: _primary),
        ),
      ],
    );
  }

  Widget _buildToolbar() {
    return Column(
      children: [
        Row(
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
                          hintText: strings.get('searchInCalendar'),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            DropdownButton<String>(
              value: _selectedSort,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'date', child: Text('Date')),
                DropdownMenuItem(value: 'status', child: Text('Status')),
                DropdownMenuItem(value: 'category', child: Text('Category')),
                DropdownMenuItem(value: 'priority', child: Text('Priority')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedSort = value;
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['all', 'pending', 'completed', 'overdue'].map((status) {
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
      ],
    );
  }

  Widget _buildWeekCalendar() {
    final monthLabel = _monthFormat.format(_selectedDate);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _primary,
            Color.lerp(_primary, Colors.black, 0.15) ?? _primary,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _weekAnchor = _weekAnchor.subtract(const Duration(days: 7));
                    if (_selectedDate.isBefore(_weekAnchor) ||
                        _selectedDate.isAfter(
                          _weekAnchor.add(const Duration(days: 6)),
                        )) {
                      _selectedDate = _weekAnchor;
                    }
                  });
                },
                icon: const Icon(Icons.chevron_left, color: Colors.white),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    monthLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _weekAnchor = _weekAnchor.add(const Duration(days: 7));
                    if (_selectedDate.isBefore(_weekAnchor) ||
                        _selectedDate.isAfter(
                          _weekAnchor.add(const Duration(days: 6)),
                        )) {
                      _selectedDate = _weekAnchor;
                    }
                  });
                },
                icon: const Icon(Icons.chevron_right, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: _visibleWeek.map((date) {
              final isSelected = _isSameDate(date, _selectedDate);
              final hasTasks = _taskCountForDate(date) > 0;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  child: Column(
                    children: [
                      Text(
                        _weekDayFormat.format(date),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isSelected ? _primary : Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: hasTasks
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(List<Task> selectedTasks) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            count: selectedTasks.length,
            label: strings.get('allTasks'),
            icon: Icons.check_circle,
            color: _primary,
            backgroundColor: _primary.withValues(alpha: 0.14),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            count: _pendingCount,
            label: strings.get('pending'),
            icon: Icons.access_time_filled_rounded,
            color: const Color(0xFFF59E0B),
            backgroundColor: const Color(0xFFFFF5E7),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            count: _completedCount,
            label: strings.get('completed'),
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF22C55E),
            backgroundColor: const Color(0xFFEFFBF3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            count: _overdueCount,
            label: strings.get('overdue'),
            icon: Icons.chat_bubble_rounded,
            color: const Color(0xFFF43F5E),
            backgroundColor: const Color(0xFFFFEFF3),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required int count,
    required String label,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    final accent = _accentForStatus(task.status);
    final chipBackground = _softColorForStatus(task.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.18 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 118,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(22),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _timeFormat.format(task.dateTime),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: _onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const SizedBox.shrink(),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 70,
                    color: _onSurfaceVariant.withValues(alpha: 0.18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: _onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              _iconForCategory(task.category),
                              size: 18,
                              color: _onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                strings.categoryLabel(task.category),
                                style: TextStyle(
                                  color: _primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${strings.get('priority')}: ${strings.priorityLabel(task.priority)}',
                          style: TextStyle(
                            color: _onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            task.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _onSurfaceVariant,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: chipBackground,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          strings.statusLabel(task.status),
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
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
          Icon(Icons.calendar_today_rounded, color: _primary, size: 40),
          const SizedBox(height: 12),
          Text(
            strings.get('noTasksOnDate'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.get('chooseAnotherDay'),
            textAlign: TextAlign.center,
            style: TextStyle(color: _onSurfaceVariant, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final items = [
      _NavItemData(icon: Icons.home_outlined, label: strings.get('home')),
      _NavItemData(
        icon: Icons.calendar_month_rounded,
        label: strings.get('calendar'),
      ),
      _NavItemData(icon: Icons.check_box_outlined, label: strings.get('tasks')),
      _NavItemData(
        icon: Icons.settings_outlined,
        label: strings.get('settings'),
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = _selectedBottomIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedBottomIndex = index;
              });
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item.icon,
                  color: isSelected ? _primary : _onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  style: TextStyle(
                    color: isSelected ? _primary : _onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final String label;

  const _NavItemData({required this.icon, required this.label});
}
