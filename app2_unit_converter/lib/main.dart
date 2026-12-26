import 'package:material_ui/material_ui.dart';

void main() => runApp(const CampusToolsApp());

class CampusToolsApp extends StatelessWidget {
  const CampusToolsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus tools',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4654A5)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF6F6FA),
    ),
    home: const ToolsHome(),
  );
}

class Course {
  Course(this.code, this.units, this.grade);
  final String code;
  final int units;
  final String grade;
  double get points =>
      const {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0}[grade]!.toDouble();
}

class ToolsHome extends StatefulWidget {
  const ToolsHome({super.key});
  @override
  State<ToolsHome> createState() => _ToolsHomeState();
}

class _ToolsHomeState extends State<ToolsHome>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: Uri.base.queryParameters['tab'] == 'gpa' ? 1 : 0,
  );
  final _value = TextEditingController();
  String _category = 'Temperature';
  String _from = '°C';
  String _to = '°F';
  String? _result;
  final List<Course> _courses = [];
  final Map<String, List<String>> _units = const {
    'Temperature': ['°C', '°F'],
    'Length': ['m', 'cm', 'ft'],
    'Weight': ['kg', 'g', 'lb'],
  };

  @override
  void initState() {
    super.initState();
    if (Uri.base.queryParameters['demo'] == '1') {
      _courses.addAll([
        Course('CSC 307', 3, 'A'),
        Course('MTH 301', 2, 'B'),
        Course('GST 302', 2, 'A'),
      ]);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    _value.dispose();
    super.dispose();
  }

  void _changeCategory(String category) {
    setState(() {
      _category = category;
      _from = _units[category]!.first;
      _to = _units[category]!.last;
      _result = null;
    });
  }

  double _baseValue(double value) {
    switch (_category) {
      case 'Temperature':
        return _from == '°F' ? (value - 32) * 5 / 9 : value;
      case 'Length':
        return switch (_from) {
          'cm' => value / 100,
          'ft' => value * 0.3048,
          _ => value,
        };
      default:
        return switch (_from) {
          'g' => value / 1000,
          'lb' => value * 0.45359237,
          _ => value,
        };
    }
  }

  double _fromBase(double value) {
    switch (_category) {
      case 'Temperature':
        return _to == '°F' ? value * 9 / 5 + 32 : value;
      case 'Length':
        return switch (_to) {
          'cm' => value * 100,
          'ft' => value / 0.3048,
          _ => value,
        };
      default:
        return switch (_to) {
          'g' => value * 1000,
          'lb' => value / 0.45359237,
          _ => value,
        };
    }
  }

  void _convert() {
    final value = double.tryParse(_value.text.trim());
    if (value == null || !value.isFinite) {
      setState(() => _result = 'Enter a valid number to convert.');
      return;
    }
    setState(
      () => _result = '${_fromBase(_baseValue(value)).toStringAsFixed(2)} $_to',
    );
  }

  double get _gpa {
    final total = _courses.fold<int>(0, (sum, course) => sum + course.units);
    if (total == 0) return 0;
    return _courses.fold<double>(
          0,
          (sum, course) => sum + course.units * course.points,
        ) /
        total;
  }

  Future<void> _addCourse() async {
    final code = TextEditingController();
    final units = TextEditingController();
    String grade = 'A';
    final formKey = GlobalKey<FormState>();
    final course = await showDialog<Course>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Add course'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: code,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Course code',
                    hintText: 'CSC 307',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter a course code'
                      : null,
                ),
                TextFormField(
                  controller: units,
                  decoration: const InputDecoration(labelText: 'Credit units'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return n == null || n < 1 || n > 10
                        ? 'Enter 1–10 credit units'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: grade,
                  decoration: const InputDecoration(labelText: 'Grade'),
                  items: ['A', 'B', 'C', 'D', 'E', 'F']
                      .map(
                        (g) => DropdownMenuItem(
                          value: g,
                          child: Text(
                            '$g  ·  ${5 - ['A', 'B', 'C', 'D', 'E', 'F'].indexOf(g)} points',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => refresh(() => grade = v ?? 'A'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    Course(
                      code.text.trim().toUpperCase(),
                      int.parse(units.text),
                      grade,
                    ),
                  );
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    code.dispose();
    units.dispose();
    if (course != null && mounted) setState(() => _courses.add(course));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Campus tools'),
      bottom: TabBar(
        controller: _tabs,
        isScrollable: true,
        tabs: const [
          Tab(text: 'Convert', icon: Icon(Icons.swap_horiz)),
          Tab(text: 'CGPA', icon: Icon(Icons.school_outlined)),
        ],
      ),
    ),
    body: TabBarView(
      controller: _tabs,
      children: [_converter(), _calculator()],
    ),
  );

  Widget _converter() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      _heading('Convert a value', 'Choose a measurement and units.'),
      const SizedBox(height: 20),
      Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _units.keys
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => _changeCategory(v!),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final from = _unitPicker(
                    _from,
                    (v) => setState(() {
                      _from = v!;
                      _result = null;
                    }),
                    'From',
                  );
                  final to = _unitPicker(
                    _to,
                    (v) => setState(() {
                      _to = v!;
                      _result = null;
                    }),
                    'To',
                  );
                  if (constraints.maxWidth < 420) {
                    return Column(
                      children: [from, const SizedBox(height: 12), to],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: from),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.arrow_forward),
                      ),
                      Expanded(child: to),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _value,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Value',
                  hintText: 'Enter a number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _convert,
                  icon: const Icon(Icons.calculate_outlined),
                  label: const Text('Convert'),
                ),
              ),
              if (_result != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _result!,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      const ListTile(
        leading: Icon(Icons.info_outline),
        title: Text('Categories included'),
        subtitle: Text('Temperature · Length · Weight'),
      ),
    ],
  );

  Widget _unitPicker(
    String value,
    ValueChanged<String?> onChanged,
    String label,
  ) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: _units[_category]!
        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
        .toList(),
    onChanged: onChanged,
  );

  Widget _calculator() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: _heading('Quick CGPA', 'A = 5 points · F = 0 points'),
      ),
      Expanded(
        child: _courses.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.library_add_outlined,
                        size: 42,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your course list is empty',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 5),
                      const Text('Add courses to calculate your GPA.'),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _courses.length,
                itemBuilder: (context, index) {
                  final c = _courses[index];
                  return Card(
                    elevation: 0,
                    child: ListTile(
                      title: Text(
                        c.code,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${c.units} credit units · Grade ${c.grade}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${c.points.toStringAsFixed(0)} pts'),
                          IconButton(
                            tooltip: 'Remove ${c.code}',
                            onPressed: () =>
                                setState(() => _courses.removeAt(index)),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final summary = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calculated GPA',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  _gpa.toStringAsFixed(2),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            );
            final addButton = FilledButton.icon(
              onPressed: _addCourse,
              icon: const Icon(Icons.add),
              label: const Text('Add course'),
            );
            if (constraints.maxWidth < 460) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [summary, const SizedBox(height: 12), addButton],
              );
            }
            return Row(
              children: [
                Expanded(child: summary),
                addButton,
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _heading(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 5),
      Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}
