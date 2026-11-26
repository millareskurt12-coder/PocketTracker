import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'package:pocket_tracker/models/transaction_model.dart';
import 'package:pocket_tracker/models/user.dart';
import 'package:pocket_tracker/screens/transaction_form_screen.dart';
import 'package:pocket_tracker/services/transaction_service.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  List<TransactionModel> _transactions = [];
  String _typeFilter = 'all';
  String _categoryFilter = 'All categories';
  String? _error;
  bool _isLoading = true;

  List<TransactionModel> get _filteredTransactions {
    final search = _searchController.text.trim().toLowerCase();
    return _transactions.where((transaction) {
      final matchesSearch =
          search.isEmpty ||
          transaction.title.toLowerCase().contains(search) ||
          transaction.category.toLowerCase().contains(search);
      final matchesType =
          _typeFilter == 'all' || transaction.type == _typeFilter;
      final matchesCategory =
          _categoryFilter == 'All categories' ||
          transaction.category == _categoryFilter;
      return matchesSearch && matchesType && matchesCategory;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _transactions = await TransactionService.instance.getForUser(
        widget.user.id,
      );
    } on DatabaseException catch (error) {
      _error = 'Could not load transactions: $error';
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openForm({TransactionModel? transaction}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) =>
            TransactionFormScreen(user: widget.user, transaction: transaction),
      ),
    );
    if (saved == true) await _loadTransactions();
  }

  Future<void> _delete(TransactionModel transaction) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This transaction will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || transaction.id == null) return;

    try {
      await TransactionService.instance.delete(transaction.id!, widget.user.id);
      await _loadTransactions();
    } on DatabaseException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete this transaction.')),
      );
    } on StateError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  String _dateLabel(DateTime date) {
    final localDate = date.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${localDate.year}-${twoDigits(localDate.month)}-'
        '${twoDigits(localDate.day)} ${twoDigits(localDate.hour)}:'
        '${twoDigits(localDate.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final transactions = _filteredTransactions;
    final income = transactions
        .where((transaction) => transaction.isIncome)
        .fold<double>(0, (total, transaction) => total + transaction.amount);
    final expenses = transactions
        .where((transaction) => !transaction.isIncome)
        .fold<double>(0, (total, transaction) => total + transaction.amount);
    final categories = {
      'All categories',
      ...TransactionCategories.expenses,
      ...TransactionCategories.income,
    }.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Search transactions',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _typeFilter,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All types')),
                      DropdownMenuItem(value: 'income', child: Text('Income')),
                      DropdownMenuItem(
                        value: 'expense',
                        child: Text('Expense'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _typeFilter = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _categoryFilter,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: categories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _categoryFilter = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Income  ₱${income.toStringAsFixed(2)}',
                          style: const TextStyle(color: Color(0xFF2E7D32)),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Expenses  ₱${expenses.toStringAsFixed(2)}',
                          textAlign: TextAlign.end,
                          style: const TextStyle(color: Color(0xFFC62828)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(_error!),
                      ),
                    )
                  : transactions.isEmpty
                  ? const Center(child: Text('No matching transactions yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final transaction = transactions[index];
                        final color = transaction.isIncome
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFC62828);

                        return Card(
                          child: ListTile(
                            onTap: () => _openForm(transaction: transaction),
                            leading: CircleAvatar(
                              backgroundColor: color.withValues(alpha: 0.12),
                              child: Icon(
                                transaction.isIncome
                                    ? Icons.south_west
                                    : Icons.north_east,
                                color: color,
                              ),
                            ),
                            title: Text(transaction.title),
                            subtitle: Text(
                              '${transaction.category} • '
                              '${_dateLabel(transaction.date)}',
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${transaction.isIncome ? '+' : '-'}'
                                  '₱${transaction.amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(
                                  height: 28,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        tooltip: 'Edit transaction',
                                        onPressed: () =>
                                            _openForm(transaction: transaction),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                      ),
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        tooltip: 'Delete transaction',
                                        onPressed: () => _delete(transaction),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
