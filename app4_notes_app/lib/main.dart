import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const NotesApp());

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Pocket notes',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xff6a55c7)),
        home: const NotesHome(),
      );
}

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.isDone = false,
    this.isPinned = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool isDone;
  final bool isPinned;

  Note copyWith({String? title, String? body, DateTime? updatedAt, bool? isDone, bool? isPinned}) =>
      Note(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        updatedAt: updatedAt ?? this.updatedAt,
        isDone: isDone ?? this.isDone,
        isPinned: isPinned ?? this.isPinned,
      );

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'updatedAt': updatedAt.toIso8601String(),
        'isDone': isDone,
        'isPinned': isPinned,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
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
  static const _storageKey = 'holiday_notes_v1';
  final _searchController = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true;
  String? _loadError;

  List<Note> get _visibleNotes {
    final query = _searchController.text.trim().toLowerCase();
    return _notes.where((note) {
      return query.isEmpty ||
          note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
  }

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final stored = preferences.getString(_storageKey);
      final decoded = stored == null ? <Note>[] : (jsonDecode(stored) as List<dynamic>)
          .map((item) => Note.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      if (!mounted) return;
      setState(() {
        _notes = decoded;
        _loading = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Saved notes could not be decoded: $error';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Could not load notes: $error';
      });
    }
  }

  Future<void> _saveNotes() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(_notes.map((note) => note.toJson()).toList()),
    );
    if (!saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your notes to this device.')),
      );
    }
  }

  Future<void> _editNote([Note? existing]) async {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final bodyController = TextEditingController(text: existing?.body ?? '');
    final result = await showDialog<Note>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'New note' : 'Edit note'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: bodyController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Note or task'),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (titleController.text.trim().isEmpty) return;
              Navigator.pop(
                context,
                Note(
                  id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                  title: titleController.text.trim(),
                  body: bodyController.text.trim(),
                  updatedAt: DateTime.now(),
                  isDone: existing?.isDone ?? false,
                  isPinned: existing?.isPinned ?? false,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    titleController.dispose();
    bodyController.dispose();
    if (result == null || !mounted) return;
    setState(() {
      final index = _notes.indexWhere((note) => note.id == result.id);
      if (index == -1) {
        _notes.add(result);
      } else {
        _notes[index] = result;
      }
    });
    await _saveNotes();
  }

  Future<void> _updateNote(Note old, Note updated) async {
    setState(() {
      final index = _notes.indexWhere((note) => note.id == old.id);
      if (index != -1) _notes[index] = updated;
    });
    await _saveNotes();
  }

  Future<void> _deleteNote(Note note) async {
    setState(() => _notes.removeWhere((item) => item.id == note.id));
    await _saveNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pocket notes')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _loading || _loadError != null ? null : () => _editNote(),
          icon: const Icon(Icons.add),
          label: const Text('New note'),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search notes and tasks',
              leading: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _loadError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(_loadError!, textAlign: TextAlign.center),
                        ),
                      )
                    : _visibleNotes.isEmpty
                        ? Center(
                            child: Text(_notes.isEmpty
                                ? 'No notes yet. Create one to get started.'
                                : 'No notes match your search.'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 88),
                            itemCount: _visibleNotes.length,
                            itemBuilder: (context, index) {
                              final note = _visibleNotes[index];
                              return Dismissible(
                                key: ValueKey(note.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  color: Colors.red,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete, color: Colors.white),
                                ),
                                onDismissed: (_) => _deleteNote(note),
                                child: Card(
                                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  child: ListTile(
                                    leading: Checkbox(
                                      value: note.isDone,
                                      onChanged: (value) => _updateNote(
                                        note,
                                        note.copyWith(isDone: value, updatedAt: DateTime.now()),
                                      ),
                                    ),
                                    title: Text(
                                      note.title,
                                      style: TextStyle(
                                        decoration:
                                            note.isDone ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${note.body.isEmpty ? 'No details' : note.body}\nUpdated ${note.updatedAt.toLocal()}',
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    isThreeLine: true,
                                    trailing: IconButton(
                                      tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
                                      icon: Icon(note.isPinned
                                          ? Icons.push_pin
                                          : Icons.push_pin_outlined),
                                      onPressed: () => _updateNote(
                                        note,
                                        note.copyWith(
                                          isPinned: !note.isPinned,
                                          updatedAt: DateTime.now(),
                                        ),
                                      ),
                                    ),
                                    onTap: () => _editNote(note),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ]),
      );
}
