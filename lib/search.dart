import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const _key = 'search_history', _limit = 10;

  Future<List<String>> getAll() async =>
      (await SharedPreferences.getInstance()).getStringList(_key) ?? [];

  Future<void> _save(List<String> list) async =>
      (await SharedPreferences.getInstance()).setStringList(_key, list);

  Future<void> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final list = await getAll()..remove(q);
    list.insert(0, q);
    await _save(list.take(_limit).toList());
  }

  Future<void> remove(String query) async => _save(await getAll()..remove(query));

  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _service = SearchHistoryService();
  final _input = TextEditingController();
  List<String> _items = [];

  @override
  void initState() {
    super.initState();
    _run(Future.value());
  }

  Future<void> _run(Future<void> action) async {
    await action;
    final items = await _service.getAll();
    if (mounted) setState(() => _items = items);
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Історія пошуку'), actions: [
          IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () => _run(_service.clear())),
        ]),
        body: Column(children: [
          TextField(
            controller: _input,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(hintText: 'Пошук'),
            onSubmitted: (v) {
              _input.clear();
              _run(_service.add(v));
            },
          ),
          Expanded(
            child: ListView(children: [
              for (final q in _items)
                ListTile(
                  title: Text(q),
                  onTap: () => _run(_service.add(q)),
                  trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => _run(_service.remove(q))),
                ),
            ]),
          ),
        ]),
      );
}
