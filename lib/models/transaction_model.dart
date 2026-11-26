class TransactionModel {
  const TransactionModel({
    this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.notes,
  });

  final int? id;
  final int userId;
  final String title;
  final double amount;
  final String type;
  final String category;
  final DateTime date;
  final String? notes;

  bool get isIncome => type == 'income';

  factory TransactionModel.fromMap(Map<String, Object?> row) {
    return TransactionModel(
      id: row['id'] as int,
      userId: row['userId'] as int,
      title: row['title'] as String,
      amount: (row['amount'] as num).toDouble(),
      type: row['type'] as String,
      category: row['category'] as String,
      date: DateTime.parse(row['date'] as String),
      notes: row['notes'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'userId': userId,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}

class TransactionCategories {
  static const expenses = [
    'Food',
    'Transportation',
    'Jeepney Fare',
    'Tricycle Fare',
    'Load and Data',
    'School Expenses',
    'Baon',
    'Bills',
    'Groceries',
    'Shopping',
    'Entertainment',
    'Health',
    'Savings',
    'Others',
  ];

  static const income = [
    'Allowance',
    'Salary',
    'Freelance',
    'Business',
    'Gift',
    'Other Income',
  ];
}
