class AppStrings {
  AppStrings._();

  static const appTitle = 'Finance Tracker';
  static const income = 'Income';
  static const expense = 'Expense';
  static const totalIncome = 'Total Income';
  static const totalExpense = 'Total Expenses';
  static const netBalance = 'Net Balance';
  static const addTransaction = 'Add Transaction';
  static const editTransaction = 'Edit Transaction';
  static const analytics = 'Analytics';
  static const noTransactions = 'No transactions yet';
  static const deleteConfirm = 'Delete this transaction?';
  static const yes = 'Yes';
  static const no = 'No';
  static const filters = 'Filters';
  static const clearFilters = 'Clear Filters';
  static const export = 'Export JSON';
  static const importStr = 'Import JSON';
}

class Categories {
  Categories._();

  static const income = <String>[
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Other',
  ];

  static const expense = <String>[
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Health',
    'Education',
    'Other',
  ];

  static List<String> all() => [...income, ...expense];
}
