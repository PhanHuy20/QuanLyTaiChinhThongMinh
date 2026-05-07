class AppConstants {
  static const String appName = 'Quản Lý Chi Tiêu';
  static const String appVersion = '1.0.0';

  static const String usersCollection = 'users';
  static const String expensesCollection = 'expenses';
  static const String categoriesCollection = 'categories';
  static const String budgetsCollection = 'budgets';

  static const String isDarkModeKey = 'isDarkMode';
  static const String notificationEnabledKey = 'notificationEnabled';
  static const String reminderTimeKey = 'reminderTime';

  static const String splashRoute = '/splash';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String forgotPasswordRoute = '/forgot-password';
  static const String mainRoute = '/main';
  static const String homeRoute = '/home';
  static const String expensesRoute = '/expenses';
  static const String reportsRoute = '/reports';
  static const String settingsRoute = '/settings';
  static const String addExpenseRoute = '/add-expense';
  static const String editExpenseRoute = '/edit-expense';
  static const String expenseDetailRoute = '/expense-detail';
  static const String categoryManagementRoute = '/category-management';
  static const String budgetSettingRoute = '/budget-setting';
  static const String profileRoute = '/profile';
  static const String notificationSettingsRoute = '/notification-settings';

  static const List<Map<String, dynamic>> defaultCategories = [
    {'name': 'Ăn uống', 'icon': '🍽️', 'color': 0xFFFF6B6B},
    {'name': 'Mua sắm', 'icon': '🛍️', 'color': 0xFF4ECDC4},
    {'name': 'Di chuyển', 'icon': '🚗', 'color': 0xFF45B7D1},
    {'name': 'Giải trí', 'icon': '🎬', 'color': 0xFF96CEB4},
    {'name': 'Y tế', 'icon': '🏥', 'color': 0xFFFFEAA7},
    {'name': 'Học tập', 'icon': '📚', 'color': 0xFFDDA0DD},
    {'name': 'Khác', 'icon': '📦', 'color': 0xFF95A5A6},
  ];
}
