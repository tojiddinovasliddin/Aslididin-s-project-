class AppStrings {
  const AppStrings(this.languageCode);

  final String languageCode;

  static const supportedLanguages = ['en', 'uz', 'ru', 'tg'];

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'home': 'Home',
      'calendar': 'Calendar',
      'stats': 'Stats',
      'settings': 'Settings',
      'tasks': 'Tasks',
      'goodMorning': 'Good Morning',
      'goodAfternoon': 'Good Afternoon',
      'goodEvening': 'Good Evening',
      'letsGetTasksDone': 'Let\'s get your tasks done!',
      'searchTasks': 'Search tasks...',
      'myTasks': 'My Tasks',
      'viewAll': 'View All',
      'allTasks': 'All Tasks',
      'pending': 'Pending',
      'completed': 'Completed',
      'overdue': 'Overdue',
      'createTask': 'Create Task',
      'addNewTask': 'Add New Task',
      'editTask': 'Edit Task',
      'saveTask': 'Save Task',
      'updateTask': 'Update Task',
      'taskTitle': 'Task title',
      'taskTitleHintHome': 'UI review, team sync...',
      'taskTitleHintCalendar': 'UI review, meeting, deadline...',
      'description': 'Description',
      'optionalDetails': 'Optional details',
      'optionalTaskDetails': 'Optional task details',
      'date': 'Date',
      'time': 'Time',
      'status': 'Status',
      'category': 'Category',
      'enterTaskTitle': 'Please enter task title',
      'noTasksYet': 'No tasks yet',
      'createFirstTask':
          'Tap the plus button to create your first task and it will show here.',
      'openSettings': 'Open Settings',
      'statsSummary': 'A quick summary of your current task progress.',
      'today': 'Today',
      'noTasksOnDate': 'No tasks on this date',
      'chooseAnotherDay':
          'Choose another day or add a new task for this calendar date.',
      'edit': 'Edit',
      'delete': 'Delete',
      'deleted': 'deleted',
      'darkMode': 'Dark Mode',
      'themeColor': 'Theme Color',
      'language': 'Language',
      'chooseColor': 'Choose Color',
      'selectLanguage': 'Select Language',
      'english': 'English',
      'uzbek': 'Uzbek',
      'russian': 'Russian',
      'tajik': 'Tajik',
      'design': 'Design',
      'development': 'Development',
      'setup': 'Setup',
      'testing': 'Testing',
      'general': 'General',
      'important': 'Important',
      'personal': 'Personal',
      'welcomeTitle': 'Welcome',
      'welcomeSubtitle':
          'Tell us your name so we can personalize your task app.',
      'yourName': 'Your name',
      'yourNameHint': 'Enter your name',
      'continue': 'Continue',
      'enterYourName': 'Please enter your name',
      'notifications': 'Notifications',
      'taskReminders': 'Task reminders',
      'editName': 'Edit Name',
      'manageCategories': 'Manage Categories',
      'categories': 'Categories',
      'addCategory': 'Add Category',
      'categoryName': 'Category name',
      'save': 'Save',
      'cancel': 'Cancel',
      'deleteTaskTitle': 'Delete task?',
      'deleteTaskMessage': 'This task will be removed permanently.',
      'confirmDelete': 'Delete',
      'priority': 'Priority',
      'low': 'Low',
      'medium': 'Medium',
      'high': 'High',
      'reminder': 'Reminder',
      'sortBy': 'Sort by',
      'sortDate': 'Date',
      'sortStatus': 'Status',
      'sortCategory': 'Category',
      'sortPriority': 'Priority',
      'searchInCalendar': 'Search tasks in calendar...',
      'searchInStats': 'Search task in stats',
      'showAll': 'Show all',
      'addCategoryHint': 'Design, Study, Work...',
      'enterCategoryName': 'Please enter category name',
      'duplicateCategory': 'This category already exists',
      'nameUpdated': 'Name updated',
      'categoryDeleted': 'Category deleted',
      'cannotDeleteCategory': 'This category is being used by tasks',
      'settingsSaved': 'Settings saved',
      'logout': 'Logout',
    },
    'uz': {
      'home': 'Bosh sahifa',
      'calendar': 'Kalendar',
      'stats': 'Statistika',
      'settings': 'Sozlamalar',
      'tasks': 'Vazifalar',
      'goodMorning': 'Xayrli tong',
      'goodAfternoon': 'Xayrli kun',
      'goodEvening': 'Xayrli kech',
      'letsGetTasksDone': 'Keling, vazifalaringizni bajaramiz!',
      'searchTasks': 'Vazifalarni qidirish...',
      'myTasks': 'Mening vazifalarim',
      'allTasks': 'Barcha vazifalar',
      'pending': 'Kutilmoqda',
      'completed': 'Bajarildi',
      'overdue': 'Kechikkan',
      'createTask': 'Vazifa yaratish',
      'addNewTask': 'Yangi vazifa qo\'shish',
      'editTask': 'Vazifani tahrirlash',
      'saveTask': 'Saqlash',
      'updateTask': 'Yangilash',
      'taskTitle': 'Vazifa nomi',
      'taskTitleHintHome': 'UI ko\'rib chiqish, jamoa uchrashuvi...',
      'taskTitleHintCalendar': 'UI ko\'rib chiqish, uchrashuv, muddat...',
      'description': 'Tavsif',
      'optionalDetails': 'Ixtiyoriy tafsilotlar',
      'optionalTaskDetails': 'Ixtiyoriy vazifa tafsilotlari',
      'date': 'Sana',
      'time': 'Vaqt',
      'status': 'Holat',
      'category': 'Kategoriya',
      'enterTaskTitle': 'Vazifa nomini kiriting',
      'noTasksYet': 'Hozircha vazifalar yo\'q',
      'createFirstTask':
          'Birinchi vazifani yaratish uchun plus tugmasini bosing, u shu yerda ko\'rinadi.',
      'openSettings': 'Sozlamalarni ochish',
      'statsSummary': 'Joriy vazifalaringiz bo\'yicha qisqa hisobot.',
      'today': 'Bugun',
      'noTasksOnDate': 'Bu sanada vazifalar yo\'q',
      'chooseAnotherDay':
          'Boshqa kunni tanlang yoki shu sana uchun yangi vazifa qo\'shing.',
      'edit': 'Tahrirlash',
      'delete': 'O\'chirish',
      'deleted': 'o\'chirildi',
      'darkMode': 'Qorong\'i rejim',
      'themeColor': 'Mavzu rangi',
      'language': 'Til',
      'chooseColor': 'Rangni tanlang',
      'selectLanguage': 'Tilni tanlang',
      'english': 'Inglizcha',
      'uzbek': 'O\'zbekcha',
      'russian': 'Ruscha',
      'tajik': 'Tojikcha',
      'design': 'Dizayn',
      'development': 'Dasturlash',
      'setup': 'Sozlash',
      'testing': 'Sinov',
      'general': 'Umumiy',
      'important': 'Muhim',
      'personal': 'Shaxsiy',
      'welcomeTitle': 'Xush kelibsiz',
      'welcomeSubtitle':
          'Ilovani siz uchun moslashimiz uchun ismingizni kiriting.',
      'yourName': 'Ismingiz',
      'yourNameHint': 'Ismingizni kiriting',
      'continue': 'Davom etish',
      'enterYourName': 'Iltimos, ismingizni kiriting',
      'notifications': 'Bildirishnomalar',
      'taskReminders': 'Vazifa eslatmalari',
      'editName': 'Ismni tahrirlash',
      'manageCategories': 'Kategoriyalarni boshqarish',
      'categories': 'Kategoriyalar',
      'addCategory': 'Kategoriya qo\'shish',
      'categoryName': 'Kategoriya nomi',
      'save': 'Saqlash',
      'cancel': 'Bekor qilish',
      'deleteTaskTitle': 'Vazifani o\'chirish?',
      'deleteTaskMessage': 'Bu vazifa butunlay o\'chiriladi.',
      'confirmDelete': 'O\'chirish',
      'priority': 'Muhimlik',
      'low': 'Past',
      'medium': 'O\'rta',
      'high': 'Yuqori',
      'reminder': 'Eslatma',
      'sortBy': 'Saralash',
      'sortDate': 'Sana',
      'sortStatus': 'Holat',
      'sortCategory': 'Kategoriya',
      'sortPriority': 'Muhimlik',
      'searchInCalendar': 'Kalendar vazifalarini qidirish...',
      'searchInStats': 'Statistikada vazifani qidirish',
      'showAll': 'Hammasini ko\'rsatish',
      'addCategoryHint': 'Dizayn, O\'qish, Ish...',
      'enterCategoryName': 'Kategoriya nomini kiriting',
      'duplicateCategory': 'Bu kategoriya allaqachon mavjud',
      'nameUpdated': 'Ism yangilandi',
      'categoryDeleted': 'Kategoriya o\'chirildi',
      'cannotDeleteCategory': 'Bu kategoriya vazifalar tomonidan ishlatilmoqda',
      'settingsSaved': 'Sozlamalar saqlandi',
      'logout': 'Chiqish',
    },
    'ru': {
      'home': 'Главная',
      'calendar': 'Календарь',
      'stats': 'Статистика',
      'settings': 'Настройки',
      'tasks': 'Задачи',
      'goodMorning': 'Доброе утро',
      'goodAfternoon': 'Добрый день',
      'goodEvening': 'Добрый вечер',
      'letsGetTasksDone': 'Давайте завершим ваши задачи!',
      'searchTasks': 'Поиск задач...',
      'myTasks': 'Мои задачи',
      'viewAll': 'Смотреть все',
      'allTasks': 'Все задачи',
      'pending': 'В ожидании',
      'completed': 'Завершено',
      'overdue': 'Просрочено',
      'createTask': 'Создать задачу',
      'addNewTask': 'Добавить задачу',
      'editTask': 'Редактировать задачу',
      'saveTask': 'Сохранить',
      'updateTask': 'Обновить',
      'taskTitle': 'Название задачи',
      'taskTitleHintHome': 'Проверка UI, созвон с командой...',
      'taskTitleHintCalendar': 'Проверка UI, встреча, дедлайн...',
      'description': 'Описание',
      'optionalDetails': 'Необязательные детали',
      'optionalTaskDetails': 'Необязательные детали задачи',
      'date': 'Дата',
      'time': 'Время',
      'status': 'Статус',
      'category': 'Категория',
      'enterTaskTitle': 'Введите название задачи',
      'noTasksYet': 'Пока нет задач',
      'createFirstTask':
          'Нажмите кнопку плюс, чтобы создать первую задачу, и она появится здесь.',
      'openSettings': 'Открыть настройки',
      'statsSummary': 'Краткая сводка по текущему прогрессу задач.',
      'today': 'Сегодня',
      'noTasksOnDate': 'На эту дату задач нет',
      'chooseAnotherDay':
          'Выберите другой день или добавьте новую задачу на эту дату.',
      'edit': 'Редактировать',
      'delete': 'Удалить',
      'deleted': 'удалено',
      'darkMode': 'Тёмный режим',
      'themeColor': 'Цвет темы',
      'language': 'Язык',
      'chooseColor': 'Выберите цвет',
      'selectLanguage': 'Выберите язык',
      'english': 'Английский',
      'uzbek': 'Узбекский',
      'russian': 'Русский',
      'tajik': 'Таджикский',
      'design': 'Дизайн',
      'development': 'Разработка',
      'setup': 'Настройка',
      'testing': 'Тестирование',
      'general': 'Общее',
      'important': 'Важное',
      'personal': 'Личное',
      'welcomeTitle': 'Добро пожаловать',
      'welcomeSubtitle':
          'Введите ваше имя, чтобы мы персонализировали приложение.',
      'yourName': 'Ваше имя',
      'yourNameHint': 'Введите ваше имя',
      'continue': 'Продолжить',
      'enterYourName': 'Пожалуйста, введите ваше имя',
      'notifications': 'Уведомления',
      'taskReminders': 'Напоминания о задачах',
      'editName': 'Изменить имя',
      'manageCategories': 'Управление категориями',
      'categories': 'Категории',
      'addCategory': 'Добавить категорию',
      'categoryName': 'Название категории',
      'save': 'Сохранить',
      'cancel': 'Отмена',
      'deleteTaskTitle': 'Удалить задачу?',
      'deleteTaskMessage': 'Эта задача будет удалена навсегда.',
      'confirmDelete': 'Удалить',
      'priority': 'Приоритет',
      'low': 'Низкий',
      'medium': 'Средний',
      'high': 'Высокий',
      'reminder': 'Напоминание',
      'sortBy': 'Сортировать по',
      'sortDate': 'Дата',
      'sortStatus': 'Статус',
      'sortCategory': 'Категория',
      'sortPriority': 'Приоритет',
      'searchInCalendar': 'Поиск задач в календаре...',
      'searchInStats': 'Поиск задачи в статистике',
      'showAll': 'Показать все',
      'addCategoryHint': 'Дизайн, Учеба, Работа...',
      'enterCategoryName': 'Введите название категории',
      'duplicateCategory': 'Эта категория уже существует',
      'nameUpdated': 'Имя обновлено',
      'categoryDeleted': 'Категория удалена',
      'cannotDeleteCategory': 'Эта категория используется задачами',
      'settingsSaved': 'Настройки сохранены',
      'logout': 'Выйти',
    },
    'tg': {
      'home': 'Асосӣ',
      'calendar': 'Тақвим',
      'stats': 'Омор',
      'settings': 'Танзимот',
      'tasks': 'Вазифаҳо',
      'goodMorning': 'Субҳ ба хайр',
      'goodAfternoon': 'Рӯз ба хайр',
      'goodEvening': 'Шаб ба хайр',
      'letsGetTasksDone': 'Биёед вазифаҳои шуморо анҷом диҳем!',
      'searchTasks': 'Ҷустуҷӯи вазифаҳо...',
      'myTasks': 'Вазифаҳои ман',
      'viewAll': 'Ҳамаро бинед',
      'allTasks': 'Ҳамаи вазифаҳо',
      'pending': 'Дар интизор',
      'completed': 'Иҷрошуда',
      'overdue': 'Деркарда',
      'createTask': 'Эҷоди вазифа',
      'addNewTask': 'Иловаи вазифа',
      'editTask': 'Таҳрири вазифа',
      'saveTask': 'Захира',
      'updateTask': 'Навсозӣ',
      'taskTitle': 'Номи вазифа',
      'taskTitleHintHome': 'Санҷиши UI, вохӯрии даста...',
      'taskTitleHintCalendar': 'Санҷиши UI, вохӯрӣ, муҳлат...',
      'description': 'Тавсиф',
      'optionalDetails': 'Тафсилоти ихтиёрӣ',
      'optionalTaskDetails': 'Тафсилоти ихтиёрии вазифа',
      'date': 'Сана',
      'time': 'Вақт',
      'status': 'Ҳолат',
      'category': 'Категория',
      'enterTaskTitle': 'Номи вазифаро ворид кунед',
      'noTasksYet': 'Ҳоло вазифа нест',
      'createFirstTask':
          'Тугмаи плюсро пахш кунед, то вазифаи аввалро эҷод кунед ва он дар ин ҷо нишон дода мешавад.',
      'openSettings': 'Кушодани танзимот',
      'statsSummary': 'Хулосаи кӯтоҳи пешрафти вазифаҳои ҷорӣ.',
      'today': 'Имрӯз',
      'noTasksOnDate': 'Дар ин сана вазифа нест',
      'chooseAnotherDay':
          'Рӯзи дигарро интихоб кунед ё барои ин сана вазифаи нав илова кунед.',
      'edit': 'Таҳрир',
      'delete': 'Нест кардан',
      'deleted': 'нест карда шуд',
      'darkMode': 'Реҷаи торик',
      'themeColor': 'Ранги мавзӯъ',
      'language': 'Забон',
      'chooseColor': 'Рангро интихоб кунед',
      'selectLanguage': 'Забонро интихоб кунед',
      'english': 'Англисӣ',
      'uzbek': 'Ӯзбекӣ',
      'russian': 'Русӣ',
      'tajik': 'Тоҷикӣ',
      'design': 'Дизайн',
      'development': 'Рушд',
      'setup': 'Танзим',
      'testing': 'Санҷиш',
      'general': 'Умумӣ',
      'important': 'Муҳим',
      'personal': 'Шахсӣ',
      'welcomeTitle': 'Хуш омадед',
      'welcomeSubtitle':
          'Номи худро нависед, то барнома барои шумо шахсӣ шавад.',
      'yourName': 'Номи шумо',
      'yourNameHint': 'Номи худро ворид кунед',
      'continue': 'Давом додан',
      'enterYourName': 'Лутфан номи худро ворид кунед',
      'notifications': 'Огоҳиҳо',
      'taskReminders': 'Ёдрасҳои вазифа',
      'editName': 'Таҳрири ном',
      'manageCategories': 'Идоракунии категорияҳо',
      'categories': 'Категорияҳо',
      'addCategory': 'Иловаи категория',
      'categoryName': 'Номи категория',
      'save': 'Захира',
      'cancel': 'Бекор кардан',
      'deleteTaskTitle': 'Вазифаро нест кунед?',
      'deleteTaskMessage': 'Ин вазифа барои ҳамеша нест карда мешавад.',
      'confirmDelete': 'Нест кардан',
      'priority': 'Аҳамият',
      'low': 'Паст',
      'medium': 'Миёна',
      'high': 'Баланд',
      'reminder': 'Ёдрас',
      'sortBy': 'Мураттаб кардан',
      'sortDate': 'Сана',
      'sortStatus': 'Ҳолат',
      'sortCategory': 'Категория',
      'sortPriority': 'Аҳамият',
      'searchInCalendar': 'Ҷустуҷӯи вазифаҳо дар тақвим...',
      'searchInStats': 'Ҷустуҷӯи вазифа дар омор',
      'showAll': 'Ҳамаро нишон додан',
      'addCategoryHint': 'Дизайн, Хондан, Кор...',
      'enterCategoryName': 'Номи категорияро ворид кунед',
      'duplicateCategory': 'Ин категория аллакай вуҷуд дорад',
      'nameUpdated': 'Ном навсозӣ шуд',
      'categoryDeleted': 'Категория нест карда шуд',
      'cannotDeleteCategory':
          'Ин категория аз ҷониби вазифаҳо истифода мешавад',
      'settingsSaved': 'Танзимот захира шуд',
      'logout': 'Баромадан',
    },
  };

  String get localeCode =>
      supportedLanguages.contains(languageCode) ? languageCode : 'en';
  String get intlLocaleCode => localeCode == 'tg' ? 'ru' : localeCode;
  String get materialLocaleCode => localeCode == 'tg' ? 'ru' : localeCode;

  String get(String key) =>
      _values[localeCode]?[key] ?? _values['en']![key] ?? key;

  String languageLabel(String code) {
    switch (code) {
      case 'uz':
        return get('uzbek');
      case 'ru':
        return get('russian');
      case 'tg':
        return get('tajik');
      default:
        return get('english');
    }
  }

  String statusLabel(String status) {
    switch (status) {
      case 'completed':
        return get('completed');
      case 'overdue':
        return get('overdue');
      default:
        return get('pending');
    }
  }

  String categoryLabel(String category) {
    // Handle both lowercase keys and custom categories
    switch (category.toLowerCase()) {
      case 'design':
        return get('design');
      case 'development':
        return get('development');
      case 'setup':
        return get('setup');
      case 'testing':
        return get('testing');
      case 'important':
        return get('important');
      case 'personal':
        return get('personal');
      case 'general':
        return get('general');
      default:
        return category; // Return custom categories as-is
    }
  }

  String categoryKeyToLabel(String key) {
    switch (key) {
      case 'design':
        return get('design');
      case 'development':
        return get('development');
      case 'setup':
        return get('setup');
      case 'testing':
        return get('testing');
      case 'important':
        return get('important');
      case 'personal':
        return get('personal');
      case 'general':
        return get('general');
      default:
        return key; // For custom categories
    }
  }

  String categoryLabelToKey(String label) {
    final normalizedLabel = label.trim().toLowerCase();

    for (final key in [
      'design',
      'development',
      'setup',
      'testing',
      'important',
      'personal',
      'general',
    ]) {
      for (final language in supportedLanguages) {
        final translation = _values[language]?[key];
        if (translation != null &&
            translation.toLowerCase() == normalizedLabel) {
          return key;
        }
      }
    }

    return label; // Custom category stays as entered
  }

  String priorityLabel(String priority) {
    switch (priority) {
      case 'low':
        return get('low');
      case 'high':
        return get('high');
      default:
        return get('medium');
    }
  }
}
