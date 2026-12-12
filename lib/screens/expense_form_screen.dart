import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../models/trip.dart';
import '../providers/budget_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../utils/trip_actions.dart';
import '../utils/validators.dart';

class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, required this.tripId, this.expenseId});

  final int tripId;
  final int? expenseId;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  Trip? _trip;
  Expense? _editing;
  ExpenseCategory _category = ExpenseCategory.food;
  DateTime _date = Formatters.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _trip = context.read<TripProvider>().byId(widget.tripId);
    if (widget.expenseId != null) {
      final Expense? found = context.read<BudgetProvider>().byId(
        widget.expenseId!,
      );
      _editing = found?.tripId == widget.tripId ? found : null;
    }
    final Expense? expense = _editing;
    if (expense != null) {
      _titleController.text = expense.title;
      _amountController.text = expense.amount % 1 == 0
          ? expense.amount.round().toString()
          : expense.amount.toString();
      _noteController.text = expense.note;
      _category = expense.category;
      _date = expense.date;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 5),
      lastDate: DateTime(_date.year + 5),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final BudgetProvider budget = context.read<BudgetProvider>();
    final double amount = Validators.parseAmount(_amountController.text)!;

    if (_editing != null) {
      await budget.updateExpense(
        _editing!.copyWith(
          title: _titleController.text.trim(),
          category: _category,
          amount: amount,
          date: _date,
          note: _noteController.text.trim(),
        ),
      );
    } else {
      await budget.addExpense(
        tripId: widget.tripId,
        title: _titleController.text.trim(),
        category: _category,
        amount: amount,
        date: _date,
        note: _noteController.text.trim(),
      );
    }
    if (!mounted) return;
    popOrGo(context, '/trips/${widget.tripId}/expenses');
  }

  Future<void> _delete() async {
    final bool confirmed = await confirmDelete(
      context,
      title: 'Delete expense?',
      message: '"${_editing!.title}" will be removed from this trip.',
    );
    if (!confirmed || !mounted) return;
    await context.read<BudgetProvider>().deleteExpense(_editing!.id);
    if (!mounted) return;
    popOrGo(context, '/trips/${widget.tripId}/expenses');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (_trip == null || (widget.expenseId != null && _editing == null)) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Expense not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? 'New expense' : 'Edit expense'),
        actions: <Widget>[
          if (_editing != null)
            IconButton(
              tooltip: 'Delete expense',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextFormField(
                key: const Key('expenseTitleField'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Expense title',
                  hintText: 'Flight tickets',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
                validator: (String? v) =>
                    Validators.requiredText(v, field: 'Title'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('expenseAmountField'),
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (₸)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: Validators.expenseAmount,
              ),
              const SizedBox(height: 18),
              Text('Category', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ExpenseCategory.values.map((ExpenseCategory c) {
                  return ChoiceChip(
                    avatar: Icon(c.icon, size: 18),
                    label: Text(c.label),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
                  ),
                  child: Text(Formatters.date(_date)),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('saveExpenseButton'),
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
