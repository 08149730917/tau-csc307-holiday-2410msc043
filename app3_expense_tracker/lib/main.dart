import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

void main() => runApp(const BudgetApp());

class BudgetApp extends StatelessWidget {
  const BudgetApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pocket ledger',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF9B4D2F)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFFAF7F4),
    ),
    home: const LedgerHome(),
  );
}

class LedgerTransaction {
  LedgerTransaction({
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

class LedgerHome extends StatefulWidget {
  const LedgerHome({super.key});
  @override
  State<LedgerHome> createState() => _LedgerHomeState();
}

class _LedgerHomeState extends State<LedgerHome> {
  final List<LedgerTransaction> _items = [];
  String _kind = 'All';
  String _category = 'All';
  static const categories = ['Food', 'Transport', 'Data', 'Other'];

  @override
  void initState() {
    super.initState();
    if (Uri.base.queryParameters['demo'] == '1') {
      _items.addAll([
        LedgerTransaction(
          title: 'Lunch',
          amount: 2500,
          category: 'Food',
          date: DateTime(2026, 12, 22),
          isIncome: false,
        ),
        LedgerTransaction(
          title: 'Bus fare',
          amount: 1200,
          category: 'Transport',
          date: DateTime(2026, 12, 23),
          isIncome: false,
        ),
        LedgerTransaction(
          title: 'Holiday allowance',
          amount: 25000,
          category: 'Other',
          date: DateTime(2026, 12, 24),
          isIncome: true,
        ),
      ]);
    }
    if (Uri.base.queryParameters['screen'] == 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _addTransaction());
    }
  }

  double get _income =>
      _items.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
  double get _expenses =>
      _items.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);
  List<LedgerTransaction> get _visible =>
      _items
          .where(
            (t) =>
                (_kind == 'All' || (_kind == 'Income') == t.isIncome) &&
                (_category == 'All' || t.category == _category),
          )
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  Future<void> _addTransaction() async {
    final entry = await Navigator.of(context).push<LedgerTransaction>(
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (entry != null && mounted) setState(() => _items.add(entry));
  }

  void _delete(LedgerTransaction item) {
    final index = _items.indexOf(item);
    setState(() => _items.remove(item));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.title} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(
            () => _items.insert(index.clamp(0, _items.length).toInt(), item),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Pocket ledger'),
      actions: [
        IconButton(
          tooltip: 'Add transaction',
          onPressed: _addTransaction,
          icon: const Icon(Icons.add),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addTransaction,
      icon: const Icon(Icons.add),
      label: const Text('Add transaction'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
        children: [
          Text(
            'Your spending',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            'A simple view of money in and out.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          _summary(),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Transactions',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${_visible.length} items',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _filters(),
          const SizedBox(height: 8),
          if (_visible.isEmpty)
            _emptyState()
          else
            ..._visible.map((item) => _transactionTile(item)),
        ],
      ),
    ),
  );

  Widget _summary() => Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'REMAINING BALANCE',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: .78),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              _money(_income - _expenses),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Income less recorded expenses',
              style: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: .82),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: _amountCard(
              'Income',
              _income,
              Icons.south_west,
              const Color(0xFF2E7554),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _amountCard(
              'Expenses',
              _expenses,
              Icons.north_east,
              const Color(0xFFAB4C36),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _amountCard(String label, double amount, IconData icon, Color tone) =>
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: tone),
              const SizedBox(height: 12),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                _money(amount),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      );

  Widget _filters() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: ['All', 'Income', 'Expense']
              .map(
                (v) => Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(v),
                    selected: _kind == v,
                    onSelected: (_) => setState(() => _kind = v),
                  ),
                ),
              )
              .toList(),
        ),
      ),
      const SizedBox(height: 7),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: ['All', ...categories]
              .map(
                (v) => Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: FilterChip(
                    label: Text(v),
                    selected: _category == v,
                    onSelected: (_) => setState(() => _category = v),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    ],
  );

  Widget _transactionTile(LedgerTransaction item) => Dismissible(
    key: ObjectKey(item),
    direction: DismissDirection.endToStart,
    background: Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.delete_outline,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    ),
    onDismissed: (_) => _delete(item),
    child: Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: item.isIncome
              ? const Color(0xFFE6F2E9)
              : const Color(0xFFF7E9E3),
          child: Icon(
            item.isIncome ? Icons.south_west : _iconFor(item.category),
            color: item.isIncome
                ? const Color(0xFF2E7554)
                : const Color(0xFFAB4C36),
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${item.category} · ${DateFormat('d MMM yyyy').format(item.date)}',
        ),
        trailing: Text(
          '${item.isIncome ? '+' : '−'}${_money(item.amount)}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: item.isIncome
                ? const Color(0xFF2E7554)
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    ),
  );

  Widget _emptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Icon(
          Icons.receipt_long_outlined,
          size: 40,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 10),
        Text(
          'Nothing here yet',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text('Add a transaction to start your ledger.'),
      ],
    ),
  );
  String _money(double value) => '₦${NumberFormat('#,##0.00').format(value)}';
  IconData _iconFor(String category) => switch (category) {
    'Food' => Icons.restaurant_outlined,
    'Transport' => Icons.directions_bus_outlined,
    'Data' => Icons.wifi_outlined,
    _ => Icons.category_outlined,
  };
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  String _category = 'Food';
  bool _income = false;
  DateTime _date = DateTime.now();
  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      LedgerTransaction(
        title: _title.text.trim(),
        amount: double.parse(_amount.text.trim()),
        category: _category,
        date: _date,
        isIncome: _income,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add transaction')),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Record money ${_income ? 'received' : 'spent'}',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.north_east, size: 18),
                  label: const Text('Expense'),
                  selected: !_income,
                  onSelected: (_) => setState(() => _income = false),
                ),
                ChoiceChip(
                  avatar: const Icon(Icons.south_west, size: 18),
                  label: const Text('Income'),
                  selected: _income,
                  onSelected: (_) => setState(() => _income = true),
                ),
              ],
            ),
            const SizedBox(height: 17),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'What was this for?',
                prefixIcon: Icon(Icons.short_text),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₦ ',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final n = double.tryParse(v?.trim() ?? '');
                return n == null || !n.isFinite || n <= 0
                    ? 'Enter an amount greater than zero'
                    : null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: ledgerCategories
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(DateFormat('EEEE, d MMM yyyy').format(_date)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text('Save transaction'),
            ),
          ],
        ),
      ),
    ),
  );
}

const ledgerCategories = ['Food', 'Transport', 'Data', 'Other'];
