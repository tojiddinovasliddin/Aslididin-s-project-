import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app_preferences.dart';
import 'app_strings.dart';
import 'calendar.dart';
import 'database_helper.dart';
import 'home.dart';
import 'notification_service.dart';
import 'onboarding_page.dart';
import 'setting.dart';
import 'stats.dart';

class TasksNotifier extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = true;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    final tasks = await DatabaseHelper().getTasks();
    _tasks = tasks;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final id = await DatabaseHelper().insertTask(task);
    task.id = id;
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await DatabaseHelper().updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    await DatabaseHelper().deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await NotificationService.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;
  bool notificationsEnabled = true;
  Color selectedColor = const Color(0xFF6D4CFF);
  String language = 'en';
  int selectedTab = 0;
  bool _isReady = false;
  String? userName;
  List<String> categories = List<String>.from(AppPreferences.defaultCategories);
  ValueNotifier<List<Task>> tasksNotifier = ValueNotifier([]);

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final isInitialized = await AppPreferences.isInitialized();

    if (!isInitialized) {
      await DatabaseHelper().deleteAllTasks();
      await AppPreferences.setInitialized(true);
    }

    final savedName = await AppPreferences.getUserName();
    final savedDarkMode = await AppPreferences.getDarkMode();
    final savedLanguage = await AppPreferences.getLanguage();
    final savedThemeColor = await AppPreferences.getThemeColor();
    final savedNotifications = await AppPreferences.getNotificationsEnabled();
    final savedCategories = await AppPreferences.getCategories();

    if (!mounted) {
      return;
    }

    setState(() {
      userName = savedName;
      isDarkMode = savedDarkMode;
      language = savedLanguage;
      selectedColor = savedThemeColor;
      notificationsEnabled = savedNotifications;
      categories = savedCategories;
      _isReady = true;
    });
  }

  Future<void> _saveUserName(String name) async {
    await AppPreferences.saveUserName(name);

    if (!mounted) {
      return;
    }

    setState(() {
      userName = name;
    });
  }

  Future<void> updateSettings({
    required bool darkMode,
    required Color color,
    required String lang,
    required bool notifications,
  }) async {
    final languageChanged = language != lang;
    List<String> updatedCategories = categories;
    
    await AppPreferences.saveDarkMode(darkMode);
    await AppPreferences.saveThemeColor(color);
    await AppPreferences.saveLanguage(lang);
    await AppPreferences.saveNotificationsEnabled(notifications);

    if (notifications) {
      await NotificationService.instance.requestPermissions();
    } else {
      await NotificationService.instance.cancelAll();
    }

    if (languageChanged) {
      // Update categories to new language
      final oldStrings = AppStrings(language);
      final newStrings = AppStrings(lang);
      updatedCategories = categories.map((category) {
        final key = oldStrings.categoryLabelToKey(category);
        return newStrings.categoryKeyToLabel(key);
      }).toList();
      
      await AppPreferences.saveCategories(updatedCategories);
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isDarkMode = darkMode;
      selectedColor = color;
      language = lang;
      notificationsEnabled = notifications;
      categories = updatedCategories;
    });
  }

  Future<void> updateUserName(String name) async {
    await AppPreferences.saveUserName(name);
    if (!mounted) {
      return;
    }
    setState(() {
      userName = name;
    });
  }

  Future<void> updateCategories(List<String> updatedCategories) async {
    await AppPreferences.saveCategories(updatedCategories);
    if (!mounted) {
      return;
    }
    setState(() {
      categories = updatedCategories;
    });
  }

  Future<void> logout() async {
    await AppPreferences.saveUserName('');
    if (!mounted) {
      return;
    }
    setState(() {
      userName = null;
    });
  }

  void changeTab(int index) {
    setState(() {
      selectedTab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(language);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(strings.materialLocaleCode),
      supportedLocales: const [
        Locale('en'),
        Locale('uz'),
        Locale('ru'),
        Locale('tg'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: _buildTheme(Brightness.light, selectedColor),
      darkTheme: _buildTheme(Brightness.dark, selectedColor),
      home: _buildHome(strings),
    );
  }

  Widget _buildHome(AppStrings strings) {
    if (!_isReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userName == null || userName!.trim().isEmpty) {
      return OnboardingPage(
        languageCode: language,
        onSubmit: _saveUserName,
      );
    }

    final pages = [
      HomePage(
        languageCode: language,
        userName: userName!,
        categories: categories,
        onOpenCalendar: () => changeTab(1),
        onOpenStats: () => changeTab(2),
        onOpenSettings: () => changeTab(3),
      ),
      CalendarPage(
        languageCode: language,
        categories: categories,
        showBottomNavigation: false,
      ),
      StatsPage(languageCode: language),
      SettingsPage(
        isDarkMode: isDarkMode,
        notificationsEnabled: notificationsEnabled,
        selectedColor: selectedColor,
        currentLanguage: language,
        currentUserName: userName!,
        categories: categories,
        onSettingsChanged: updateSettings,
        onUserNameChanged: updateUserName,
        onCategoriesChanged: updateCategories,
        onLogout: logout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: _AppBottomNavigation(
        selectedIndex: selectedTab,
        onSelected: changeTab,
        strings: strings,
      ),
    );
  }
}

class _AppBottomNavigation extends StatelessWidget {
  const _AppBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    required this.strings,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final items = [
      _NavItemData(icon: Icons.home_rounded, label: strings.get('home')),
      _NavItemData(
        icon: Icons.calendar_month_rounded,
        label: strings.get('calendar'),
      ),
      _NavItemData(icon: Icons.bar_chart_rounded, label: strings.get('stats')),
      _NavItemData(icon: Icons.settings_rounded, label: strings.get('settings')),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 22),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = selectedIndex == index;

          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => onSelected(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

ThemeData _buildTheme(Brightness brightness, Color seedColor) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: colorScheme,
    useMaterial3: true,
    scaffoldBackgroundColor: brightness == Brightness.dark
        ? const Color(0xFF111827)
        : const Color(0xFFFCFBFF),
    cardColor: colorScheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: false,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surface,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surface,
      modalBackgroundColor: colorScheme.surface,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: brightness == Brightness.dark
          ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : const Color(0xFFF8F7FF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
