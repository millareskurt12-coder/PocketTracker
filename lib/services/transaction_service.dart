import 'package:pocket_tracker/database/database_helper.dart';
import 'package:pocket_tracker/models/transaction_model.dart';

class TransactionService {
  TransactionService._();

  static final TransactionService instance = TransactionService._();

  final DatabaseHelper _database = DatabaseHelper.instance;

  Future<List<TransactionModel>> getForUser(int userId) async {
    final rows = await _database.getTransactionsForUser(userId);
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<void> save(TransactionModel transaction) async {
    final id = transaction.id;
    if (id == null) {
      await _database.insertTransaction(transaction.toMap());
      return;
    }

    final changedRows = await _database.updateTransaction(
      id,
      transaction.userId,
      transaction.toMap(),
    );
    if (changedRows != 1) {
      throw StateError('The transaction no longer exists.');
    }
  }

  Future<void> delete(int id, int userId) async {
    final deletedRows = await _database.deleteTransaction(id, userId);
    if (deletedRows != 1) {
      throw StateError('The transaction no longer exists.');
    }
  }
}
