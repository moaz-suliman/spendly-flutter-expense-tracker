import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/transactions/data/model/transaction_draft.dart';
import 'package:spendly/feature/transactions/data/model/transaction_query.dart';

abstract class TransactionsRepositories {
  Future<List<TransactionModel>> getTransactions(
    TransactionQuery query, {
    required int limit,
    required int offset,
  });

  Future<TransactionModel> createTransaction(TransactionDraft draft);

  Future<TransactionModel> updateTransaction(
    String id,
    TransactionDraft draft,
  );

  Future<void> deleteTransaction(String id);
}