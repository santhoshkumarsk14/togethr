import 'package:flutter/material.dart';
import '../../core/services/expense_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/models/expense_model.dart';
import 'package:intl/intl.dart';

class FinanceDashboardScreen extends StatefulWidget {
  const FinanceDashboardScreen({super.key});

  @override
  State<FinanceDashboardScreen> createState() => _FinanceDashboardScreenState();
}

class _FinanceDashboardScreenState extends State<FinanceDashboardScreen> {
  String? _coupleId;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    final currentUser = AuthService().currentUser;
    if (currentUser != null) {
      _currentUserId = currentUser.id;
      _coupleId = await _getCoupleId(currentUser.id);
      setState(() {});
    }
  }

  Future<String?> _getCoupleId(String userId) async {
    return await AuthService().getCoupleId(userId);
  }

  @override
  Widget build(BuildContext context) {
    if (_coupleId == null) {
      return const Scaffold(
        body: Center(child: Text('User or couple not found.')),
      );
    }

    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Finance Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<Map<String, dynamic>>(
              future: ExpenseService().getMonthlySummary(_coupleId!, now.year, now.month),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final summary = snapshot.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This Month', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('Total: ${NumberFormat.simpleCurrency().format(summary['total'])}', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Expenses: ${summary['count']}', style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Text('By Category:', style: Theme.of(context).textTheme.bodyMedium),
                    ...((summary['byCategory'] as Map<String, double>).entries.map((e) => Text('${e.key}: ${NumberFormat.simpleCurrency().format(e.value)}'))),
                    const Divider(height: 32),
                  ],
                );
              },
            ),
            Text('Recent Expenses', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<List<ExpenseModel>>(
                stream: ExpenseService().getRecentExpenses(_coupleId!, limit: 20),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final expenses = snapshot.data!;
                  if (expenses.isEmpty) {
                    return const Center(child: Text('No expenses yet.'));
                  }
                  return ListView.separated(
                    itemCount: expenses.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, i) {
                      final e = expenses[i];
                      return ListTile(
                        leading: Text(e.categoryEmoji, style: const TextStyle(fontSize: 24)),
                        title: Text(e.title),
                        subtitle: Text('${e.categoryText} • ${DateFormat.yMMMd().format(e.date)}'),
                        trailing: Text(NumberFormat.simpleCurrency().format(e.amount)),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseModal(context),
        child: const Icon(Icons.add),
        tooltip: 'Add Expense',
      ),
    );
  }

  void _showAddExpenseModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddExpenseForm(coupleId: _coupleId!, currentUserId: _currentUserId!),
    );
  }
}

class _AddExpenseForm extends StatefulWidget {
  final String coupleId;
  final String currentUserId;
  const _AddExpenseForm({required this.coupleId, required this.currentUserId});

  @override
  State<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends State<_AddExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  double _amount = 0.0;
  ExpenseCategory _category = ExpenseCategory.other;
  DateTime _date = DateTime.now();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Add Expense', style: Theme.of(context).textTheme.titleLarge),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                onChanged: (v) => _title = v,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Description'),
                onChanged: (v) => _description = v,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                onChanged: (v) => _amount = double.tryParse(v) ?? 0.0,
                validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter a valid amount' : null,
              ),
              DropdownButtonFormField<ExpenseCategory>(
                value: _category,
                items: ExpenseCategory.values.map((cat) => DropdownMenuItem(
                  value: cat,
                  child: Text(cat.toString().split('.').last),
                )).toList(),
                onChanged: (cat) => setState(() => _category = cat ?? ExpenseCategory.other),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 16),
              _isSubmitting
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Add Expense'),
                    ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      // Get partner ID for expense splitting
      final partnerId = await AuthService().getPartnerId(widget.currentUserId);
      final splitDetails = <String, double>{widget.currentUserId: _amount / 2};
      if (partnerId != null) {
        splitDetails[partnerId] = _amount / 2;
      }

      await ExpenseService().addExpense(
        title: _title,
        description: _description,
        amount: _amount,
        category: _category,
        coupleId: widget.coupleId,
        paidBy: widget.currentUserId,
        splitType: ExpenseSplitType.equal,
        splitDetails: splitDetails,
        date: _date,
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add expense: $e')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
} 