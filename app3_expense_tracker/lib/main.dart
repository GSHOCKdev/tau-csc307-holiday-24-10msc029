import 'package:flutter/material.dart';

void main() => runApp(const BudgetApp());

class BudgetApp extends StatelessWidget {
  const BudgetApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Pocket budget',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xff087f65)),
        home: const BudgetHome(),
      );
}

class BudgetTransaction {
  BudgetTransaction({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });

  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;
}

class BudgetHome extends StatefulWidget {
  const BudgetHome({super.key});

  @override
  State<BudgetHome> createState() => _BudgetHomeState();
}

class _BudgetHomeState extends State<BudgetHome> {
  final List<BudgetTransaction> _transactions = [];
  String _category = 'All categories';
  String _type = 'All types';
  final _categories = const ['Food', 'Transport', 'Data', 'Other'];

  double get _income => _transactions
      .where((transaction) => transaction.isIncome)
      .fold(0, (sum, transaction) => sum + transaction.amount);
  double get _expenses => _transactions
      .where((transaction) => !transaction.isIncome)
      .fold(0, (sum, transaction) => sum + transaction.amount);
  List<BudgetTransaction> get _visibleTransactions => _transactions.where((transaction) {
        final categoryMatches =
            _category == 'All categories' || transaction.category == _category;
        final typeMatches = _type == 'All types' ||
            (_type == 'Income' && transaction.isIncome) ||
            (_type == 'Expense' && !transaction.isIncome);
        return categoryMatches && typeMatches;
      }).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  Future<void> _addTransaction() async {
    final transaction = await Navigator.of(context).push<BudgetTransaction>(
      MaterialPageRoute(builder: (_) => AddTransactionScreen(categories: _categories)),
    );
    if (transaction != null && mounted) {
      setState(() => _transactions.add(transaction));
    }
  }

  void _deleteTransaction(BudgetTransaction transaction, int index) {
    setState(() => _transactions.remove(transaction));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${transaction.title} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _transactions.insert(
                index.clamp(0, _transactions.length).toInt(),
                transaction,
              )),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pocket budget')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addTransaction,
          icon: const Icon(Icons.add),
          label: const Text('Add transaction'),
        ),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(children: [
                Row(children: [
                  Expanded(child: _summary('Income', _income, Colors.green)),
                  const SizedBox(width: 10),
                  Expanded(child: _summary('Expenses', _expenses, Colors.red)),
                ]),
                const SizedBox(height: 10),
                _summary('Balance', _income - _expenses, Theme.of(context).colorScheme.primary),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: ['All categories', ..._categories]
                        .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: ['All types', 'Income', 'Expense']
                        .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _type = value);
                    },
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _visibleTransactions.isEmpty
                  ? const Center(
                      child: Text('No transactions yet.\nTap “Add transaction” to get started.',
                          textAlign: TextAlign.center),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: _visibleTransactions.length,
                      itemBuilder: (context, index) {
                        final transaction = _visibleTransactions[index];
                        return Dismissible(
                          key: ObjectKey(transaction),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) =>
                              _deleteTransaction(transaction, _transactions.indexOf(transaction)),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(transaction.isIncome
                                  ? Icons.south_west
                                  : Icons.north_east),
                            ),
                            title: Text(transaction.title),
                            subtitle: Text(
                              '${transaction.category} · ${transaction.date.toLocal().toString().split(' ').first}',
                            ),
                            trailing: Text(
                              '${transaction.isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: transaction.isIncome ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ]),
        ),
      );

  Widget _summary(String title, double amount, Color color) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              const SizedBox(height: 4),
              Text(
                amount.toStringAsFixed(2),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({required this.categories, super.key});

  final List<String> categories;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  late String _category = widget.categories.first;
  bool _isIncome = false;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      BudgetTransaction(
        title: _title.text.trim(),
        amount: double.parse(_amount.text.trim()),
        category: _category,
        date: _date,
        isIncome: _isIncome,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Add transaction')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Amount', border: OutlineInputBorder()),
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');
                  return amount == null || !amount.isFinite || amount <= 0
                      ? 'Enter an amount greater than zero'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: widget.categories
                    .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('This is income'),
                value: _isIncome,
                onChanged: (value) => setState(() => _isIncome = value),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Transaction date'),
                subtitle: Text(_date.toLocal().toString().split(' ').first),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: _pickDate,
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _save, child: const Text('Save transaction')),
            ],
          ),
        ),
      );
}
