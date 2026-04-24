import 'package:flutter/material.dart';

import 'app_strings.dart';
import 'notification_service.dart';

class SettingsPage extends StatefulWidget {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final Color selectedColor;
  final String currentLanguage;
  final String currentUserName;
  final List<String> categories;
  final Future<void> Function({
    required bool darkMode,
    required Color color,
    required String lang,
    required bool notifications,
  }) onSettingsChanged;
  final Future<void> Function(String) onUserNameChanged;
  final Future<void> Function(List<String>) onCategoriesChanged;
  final Future<void> Function() onLogout;

  const SettingsPage({
    super.key,
    required this.isDarkMode,
    required this.notificationsEnabled,
    required this.selectedColor,
    required this.currentLanguage,
    required this.currentUserName,
    required this.categories,
    required this.onSettingsChanged,
    required this.onUserNameChanged,
    required this.onCategoriesChanged,
    required this.onLogout,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool isDarkMode;
  late bool notificationsEnabled;
  late String languageCode;
  late Color selectedColor;
  late String userName;
  late List<String> categories;

  AppStrings get strings => AppStrings(languageCode);

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.isDarkMode;
    notificationsEnabled = widget.notificationsEnabled;
    selectedColor = widget.selectedColor;
    languageCode = widget.currentLanguage;
    userName = widget.currentUserName;
    categories = List<String>.from(widget.categories);
  }

  @override
  void didUpdateWidget(covariant SettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDarkMode != widget.isDarkMode) {
      isDarkMode = widget.isDarkMode;
    }
    if (oldWidget.notificationsEnabled != widget.notificationsEnabled) {
      notificationsEnabled = widget.notificationsEnabled;
    }
    if (oldWidget.selectedColor != widget.selectedColor) {
      selectedColor = widget.selectedColor;
    }
    if (oldWidget.currentLanguage != widget.currentLanguage) {
      languageCode = widget.currentLanguage;
    }
    if (oldWidget.currentUserName != widget.currentUserName) {
      userName = widget.currentUserName;
    }
    if (oldWidget.categories != widget.categories) {
      categories = List<String>.from(widget.categories);
    }
  }

  Future<void> _saveSettings() async {
    await widget.onSettingsChanged(
      darkMode: isDarkMode,
      color: selectedColor,
      lang: languageCode,
      notifications: notificationsEnabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.get('settings')),
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: Text(strings.get('editName')),
              subtitle: Text(userName),
              onTap: _showEditNameDialog,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: SwitchListTile(
              title: Text(strings.get('darkMode')),
              value: isDarkMode,
              onChanged: (value) async {
                setState(() {
                  isDarkMode = value;
                });
                await _saveSettings();
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: SwitchListTile(
              title: Text(strings.get('taskReminders')),
              value: notificationsEnabled,
              onChanged: (value) async {
                setState(() {
                  notificationsEnabled = value;
                });
                if (value) {
                  await NotificationService.instance.requestPermissions();
                }
                await _saveSettings();
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              title: Text(strings.get('themeColor')),
              trailing: CircleAvatar(backgroundColor: selectedColor),
              onTap: _showColorDialog,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              title: Text(strings.get('language')),
              subtitle: Text(strings.languageLabel(languageCode)),
              onTap: _showLanguageDialog,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(strings.get('manageCategories')),
              subtitle: Text('${categories.length}'),
              onTap: _showCategoriesSheet,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              leading: const Icon(Icons.logout),
              title: Text(strings.get('logout')),
              onTap: () async {
                await widget.onLogout();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showColorDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(strings.get('chooseColor')),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _colorOption(Colors.deepPurple),
              _colorOption(Colors.blue),
              _colorOption(Colors.green),
              _colorOption(Colors.orange),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorOption(Color color) {
    return GestureDetector(
      onTap: () async {
        setState(() {
          selectedColor = color;
        });
        await _saveSettings();
        if (mounted) {
          Navigator.pop(context);
        }
      },
      child: CircleAvatar(backgroundColor: color),
    );
  }

  void _showLanguageDialog() {
    const languageCodes = ['en', 'uz', 'ru', 'tg'];

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.get('selectLanguage')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: languageCodes
              .map(
                (code) => ListTile(
                  title: Text(strings.languageLabel(code)),
                  onTap: () async {
                    setState(() {
                      languageCode = code;
                    });
                    await _saveSettings();
                    if (mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Future<void> _showEditNameDialog() async {
    final controller = TextEditingController(text: userName);

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(strings.get('editName')),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: strings.get('yourName'),
            hintText: strings.get('yourNameHint'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.get('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              final value = controller.text.trim();
              if (value.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.get('enterYourName'))),
                );
                return;
              }
              await widget.onUserNameChanged(value);
              if (!mounted) {
                return;
              }
              setState(() {
                userName = value;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.get('nameUpdated'))),
              );
            },
            child: Text(strings.get('save')),
          ),
        ],
      ),
    );

    controller.dispose();
  }

  Future<void> _showCategoriesSheet() async {
    final controller = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.get('manageCategories'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        labelText: strings.get('categoryName'),
                        hintText: strings.get('addCategoryHint'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final value = controller.text.trim();
                          if (value.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(strings.get('enterCategoryName')),
                              ),
                            );
                            return;
                          }
                          if (categories.any(
                            (item) => item.toLowerCase() == value.toLowerCase(),
                          )) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(strings.get('duplicateCategory')),
                              ),
                            );
                            return;
                          }
                          final updated = [...categories, value];
                          await widget.onCategoriesChanged(updated);
                          if (!mounted) {
                            return;
                          }
                          setState(() {
                            categories = updated;
                          });
                          setModalState(() {});
                          controller.clear();
                        },
                        child: Text(strings.get('addCategory')),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            tileColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest
                                .withValues(alpha: 0.35),
                            title: Text(strings.categoryKeyToLabel(category)),
                            trailing: IconButton(
                              onPressed: () async {
                                final updated = List<String>.from(categories)
                                  ..removeAt(index);
                                await widget.onCategoriesChanged(updated);
                                if (!mounted) {
                                  return;
                                }
                                setState(() {
                                  categories = updated;
                                });
                                setModalState(() {});
                              },
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          );
                        },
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

    controller.dispose();
  }
}
