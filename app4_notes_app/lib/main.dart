import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const NotesApp());

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Fieldnotes',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315A89)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF4F6F8),
    ),
    home: const NotesHome(),
  );
}

class NoteEntry {
  NoteEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.isDone = false,
    this.isPinned = false,
  });
  final String id;
  String title;
  String body;
  DateTime updatedAt;
  bool isDone;
  bool isPinned;
  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'isDone': isDone,
    'isPinned': isPinned,
  };
  factory NoteEntry.fromJson(Map<String, dynamic> json) => NoteEntry(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    isDone: json['isDone'] as bool? ?? false,
    isPinned: json['isPinned'] as bool? ?? false,
  );
}

class NotesHome extends StatefulWidget {
  const NotesHome({super.key});
  @override
  State<NotesHome> createState() => _NotesHomeState();
}

class _NotesHomeState extends State<NotesHome> {
  static const _storageKey = 'campus_fieldnotes_v1';
  final _search = TextEditingController();
  List<NoteEntry> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (Uri.base.queryParameters['demo'] == '1') {
      _notes = [
        NoteEntry(
          id: 'demo-1',
          title: 'Holiday reading',
          body: 'Review the CSC 307 Flutter notes.',
          updatedAt: DateTime(2026, 12, 21),
          isPinned: true,
        ),
        NoteEntry(
          id: 'demo-2',
          title: 'Things to do',
          body: 'Plan the week and keep track of errands.',
          updatedAt: DateTime(2026, 12, 23),
        ),
        NoteEntry(
          id: 'demo-3',
          title: 'Buy groceries',
          body: 'Milk, bread, and fruit.',
          updatedAt: DateTime(2026, 12, 24),
          isDone: true,
        ),
      ];
      _search.text = Uri.base.queryParameters['search'] ?? '';
      _loading = false;
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      final decoded = raw == null ? const [] : jsonDecode(raw) as List<dynamic>;
      final entries = decoded
          .map(
            (item) =>
                NoteEntry.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      if (mounted) {
        setState(() {
          _notes = entries;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _notes = [];
          _loading = false;
        });
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_notes.map((note) => note.toJson()).toList()),
    );
  }

  List<NoteEntry> get _visible {
    final q = _search.text.trim().toLowerCase();
    final filtered = _notes
        .where(
          (n) =>
              q.isEmpty ||
              n.title.toLowerCase().contains(q) ||
              n.body.toLowerCase().contains(q),
        )
        .toList();
    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return filtered;
  }

  Future<void> _edit([NoteEntry? original]) async {
    final title = TextEditingController(text: original?.title ?? '');
    final body = TextEditingController(text: original?.body ?? '');
    final form = GlobalKey<FormState>();
    final result = await showDialog<(String, String)?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(original == null ? 'New note' : 'Edit note'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: title,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Add a title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: body,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Note or task details',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, (
                  title.text.trim(),
                  body.text.trim(),
                ));
              }
            },
            child: Text(original == null ? 'Create' : 'Save changes'),
          ),
        ],
      ),
    );
    title.dispose();
    body.dispose();
    if (result == null || !mounted) return;
    setState(() {
      if (original == null) {
        _notes.add(
          NoteEntry(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: result.$1,
            body: result.$2,
            updatedAt: DateTime.now(),
          ),
        );
      } else {
        original.title = result.$1;
        original.body = result.$2;
        original.updatedAt = DateTime.now();
      }
    });
    await _save();
  }

  Future<void> _toggle(NoteEntry note) async {
    setState(() {
      note.isDone = !note.isDone;
      note.updatedAt = DateTime.now();
    });
    await _save();
  }

  Future<void> _pin(NoteEntry note) async {
    setState(() {
      note.isPinned = !note.isPinned;
    });
    await _save();
  }

  Future<void> _delete(NoteEntry note) async {
    final index = _notes.indexOf(note);
    setState(() => _notes.remove(note));
    await _save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('“${note.title}” deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            setState(
              () => _notes.insert(index.clamp(0, _notes.length).toInt(), note),
            );
            await _save();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Fieldnotes'),
      actions: [
        IconButton(
          tooltip: 'New note',
          onPressed: _edit,
          icon: const Icon(Icons.add),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'New note',
      onPressed: _edit,
      child: const Icon(Icons.edit_outlined),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A place for your thoughts',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Notes and tasks stay saved on this device.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search title or content',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _search.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close),
                              ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _visible.isEmpty
                    ? _empty()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 96),
                        itemCount: _visible.length,
                        itemBuilder: (context, index) => _tile(_visible[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _tile(NoteEntry note) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _edit(note),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 8, 8, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: note.isDone,
              onChanged: (_) => _toggle(note),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  decoration: note.isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                          ),
                        ),
                        if (note.isPinned)
                          Icon(
                            Icons.push_pin,
                            size: 17,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      ],
                    ),
                    if (note.body.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          note.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            decoration: note.isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      _timestamp(note.updatedAt),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Note actions',
              onSelected: (value) {
                if (value == 'pin') _pin(note);
                if (value == 'edit') _edit(note);
                if (value == 'delete') _delete(note);
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'pin',
                  child: Text(note.isPinned ? 'Unpin' : 'Pin'),
                ),
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _empty() => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _search.text.isEmpty
                ? Icons.sticky_note_2_outlined
                : Icons.search_off,
            size: 44,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            _search.text.isEmpty
                ? 'Start with a fresh note'
                : 'No matching notes',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 5),
          Text(
            _search.text.isEmpty
                ? 'Your notes will be saved here.'
                : 'Try a different search term.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
  String _timestamp(DateTime date) =>
      'Updated ${date.day}/${date.month}/${date.year} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
