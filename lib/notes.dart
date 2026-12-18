import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Note {
  Note(
      {required this.id,
      required this.title,
      required this.body,
      required this.updatedAt});
  final String id, title, body;
  final DateTime updatedAt;

  factory Note.fromJson(Map<String, dynamic> j) => Note(
      id: j['id'] as String,
      title: j['title'] as String,
      body: j['body'] as String,
      updatedAt: DateTime.parse(j['updatedAt'] as String));

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'updatedAt': updatedAt.toIso8601String(),
      };
}

class NotesException implements Exception {
  NotesException(this.message);
  final String message;
  @override
  String toString() => message;
}

class NotesRepository {
  static const _webKey = 'notes';

  Future<File> _file() async =>
      File('${(await getApplicationDocumentsDirectory()).path}/notes.json');

  Future<String?> _read() async {
    if (kIsWeb) {
      return (await SharedPreferences.getInstance()).getString(_webKey);
    }
    final file = await _file();
    return await file.exists() ? file.readAsString() : null;
  }

  Future<void> _writeRaw(String json) async {
    if (kIsWeb) {
      await (await SharedPreferences.getInstance()).setString(_webKey, json);
      return;
    }
    await (await _file()).writeAsString(json);
  }

  Future<List<Note>> load() async {
    final raw = await _read();
    if (raw == null) return [];
    try {
      final data = jsonDecode(raw) as List;
      return data.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      throw NotesException('Файл нотаток пошкоджений');
    }
  }

  Future<void> _write(List<Note> notes) =>
      _writeRaw(jsonEncode(notes.map((n) => n.toJson()).toList()));

  Future<void> save(Note note) async {
    final notes = await load();
    final i = notes.indexWhere((n) => n.id == note.id);
    i == -1 ? notes.add(note) : notes[i] = note;
    await _write(notes);
  }

  Future<void> delete(String id) async =>
      _write((await load())..removeWhere((n) => n.id == id));
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _repo = NotesRepository();
  List<Note> _notes = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _run(Future.value());
  }

  Future<void> _run(Future<void> action) async {
    try {
      await action;
      _notes = await _repo.load();
      _error = null;
    } catch (e) {
      _error = '$e';
    }
    if (mounted) setState(() {});
  }

  Future<void> _edit([Note? note]) async {
    final title = TextEditingController(text: note?.title);
    final body = TextEditingController(text: note?.body);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Заголовок')),
          TextField(
              controller: body,
              decoration: const InputDecoration(labelText: 'Текст')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Зберегти')),
        ],
      ),
    );
    if (ok != true || title.text.trim().isEmpty) return;
    await _run(_repo.save(Note(
        id: note?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.text.trim(),
        body: body.text,
        updatedAt: DateTime.now())));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Нотатки')),
        floatingActionButton: FloatingActionButton(
            onPressed: _edit, child: const Icon(Icons.add)),
        body: _error != null
            ? Center(child: Text(_error!))
            : ListView(children: [
                for (final n in _notes)
                  ListTile(
                    title: Text(n.title),
                    subtitle: Text(n.body),
                    onTap: () => _edit(n),
                    trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _run(_repo.delete(n.id))),
                  ),
              ]),
      );
}
