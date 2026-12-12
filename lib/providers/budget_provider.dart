import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../models/trip.dart';
import '../services/json_storage_service.dart';
import '../utils/constants.dart';

class BudgetProvider extends ChangeNotifier {
  BudgetProvider({
    required JsonStorageService storage,
    List<Expense>? initialExpenses,
  }) : _storage = storage,
       _expenses = List<Expense>.unmodifiable(initialExpenses ?? <Expense>[]);

  final JsonStorageService _storage;
  List<Expense> _expenses;

  List<Expense> get expenses {
    final List<Expense> sorted = List<Expense>.of(_expenses);
    sorted.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return sorted;
  }

  List<Expense> forTrip(int tripId, {ExpenseCategory? category}) {
    return expenses
        .where(
          (Expense e) =>
              e.tripId == tripId &&
              (category == null || e.category == category),
        )
        .toList();
  }

  double spentFor(int tripId) => _expenses
      .where((Expense e) => e.tripId == tripId)
      .fold(0, (double sum, Expense e) => sum + e.amount);

  double remainingFor(Trip trip) => trip.budget - spentFor(trip.id);

  double progressFor(Trip trip) {
    if (trip.budget <= 0) return spentFor(trip.id) > 0 ? 1 : 0;
    return spentFor(trip.id) / trip.budget;
  }

  Map<ExpenseCategory, double> byCategory(int tripId) {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{};
    for (final Expense e in _expenses.where(
      (Expense e) => e.tripId == tripId,
    )) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  double totalSpent(List<Trip> trips) {
    double total = 0;
    for (final Trip trip in trips) {
      total += spentFor(trip.id);
    }
    return total;
  }

  Expense? byId(int id) {
    for (final Expense e in _expenses) {
      if (e.id == id) return e;
    }
    return null;
  }

  int get _nextId =>
      _expenses.fold(0, (int max, Expense e) => e.id > max ? e.id : max) + 1;

  Future<Expense> addExpense({
    required int tripId,
    required String title,
    required ExpenseCategory category,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    final Expense expense = Expense(
      id: _nextId,
      tripId: tripId,
      title: title,
      category: category,
      amount: amount,
      date: date,
      note: note,
    );
    _expenses = List<Expense>.unmodifiable(<Expense>[..._expenses, expense]);
    notifyListeners();
    await _save();
    return expense;
  }

  Future<void> updateExpense(Expense updated) async {
    _expenses = List<Expense>.unmodifiable(
      _expenses.map((Expense e) => e.id == updated.id ? updated : e),
    );
    notifyListeners();
    await _save();
  }

  Future<void> deleteExpense(int id) async {
    _expenses = List<Expense>.unmodifiable(
      _expenses.where((Expense e) => e.id != id),
    );
    notifyListeners();
    await _save();
  }

  Future<void> deleteForTrip(int tripId) async {
    _expenses = List<Expense>.unmodifiable(
      _expenses.where((Expense e) => e.tripId != tripId),
    );
    notifyListeners();
    await _save();
  }

  Future<void> _save() => _storage.write(
    AppConstants.expensesFile,
    _expenses.map((Expense e) => e.toJson()).toList(),
  );

  static Future<List<Expense>> loadExpenses(JsonStorageService storage) async {
    final Object? json = await storage.read(AppConstants.expensesFile);
    if (json is! List<dynamic>) return <Expense>[];
    return json
        .map((dynamic e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
