import 'package:material_ui/material_ui.dart';

void main() => runApp(const StudentIdApp());

class StudentIdApp extends StatefulWidget {
  const StudentIdApp({super.key});

  @override
  State<StudentIdApp> createState() => _StudentIdAppState();
}

class _StudentIdAppState extends State<StudentIdApp> {
  bool _darkMode = Uri.base.queryParameters['mode'] == 'dark';

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF0B776B);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student ID · Joshua',
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: ProfileScreen(
        darkMode: _darkMode,
        onThemeChanged: (value) => setState(() => _darkMode = value),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.darkMode,
    required this.onThemeChanged,
    super.key,
  });

  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;
  static const studentName = 'Oyedokun Joshua Ayooluwaposi';
  static const matricNumber = '24/10MSC043';

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student profile'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Semantics(
              label: 'Dark mode',
              child: Switch(value: darkMode, onChanged: onThemeChanged),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CAMPUS IDENTITY',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      letterSpacing: 2,
                      color: color.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Your student profile',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 620;
                      final identity = _identity(context);
                      final details = _details(context);
                      return compact
                          ? Column(
                              children: [
                                identity,
                                const SizedBox(height: 16),
                                details,
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: identity),
                                const SizedBox(width: 16),
                                Expanded(flex: 4, child: details),
                              ],
                            );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _identity(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 9, color: color.primary),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: color.primaryContainer,
                      child: Text(
                        'JO',
                        style: TextStyle(
                          color: color.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            studentName,
                            maxLines: 3,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Student · Thomas Adewumi University',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: color.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 27),
                _field(context, 'MATRIC NUMBER', matricNumber),
                const SizedBox(height: 17),
                _field(context, 'DEPARTMENT', '[Department to be added]'),
                const SizedBox(height: 17),
                _field(context, 'CURRENT LEVEL', '[Level to be added]'),
                const SizedBox(height: 22),
                Text(
                  'About',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 7),
                Text(
                  '[Add a short bio here.]',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.55,
                    color: color.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context) => Card(
    elevation: 0,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Contact details',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          _contact(
            context,
            Icons.alternate_email,
            'Email',
            '[Email address to be added]',
          ),
          _contact(
            context,
            Icons.call_outlined,
            'Phone',
            '[Phone number to be added]',
          ),
          _contact(
            context,
            Icons.code,
            'GitHub',
            '[GitHub handle to be added]',
          ),
          const SizedBox(height: 8),
          const Divider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.verified_user_outlined),
            title: const Text('Digital student profile'),
            subtitle: const Text('Keep your student details in one place'),
          ),
        ],
      ),
    ),
  );

  Widget _field(BuildContext context, String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1.3,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        value,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ],
  );

  Widget _contact(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) => ListTile(
    dense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 2),
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(label, style: Theme.of(context).textTheme.labelMedium),
    subtitle: Text(value, style: Theme.of(context).textTheme.bodyMedium),
  );
}
