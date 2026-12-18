import 'package:flutter/material.dart';
import 'search.dart';
import 'notes.dart';
import 'users.dart';

void main() => runApp(const MaterialApp(home: Home()));

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    Widget item(String title, Widget page) => ListTile(
        title: Text(title),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)));
    return Scaffold(
      appBar: AppBar(title: const Text('МК2: Flutter Advanced')),
      body: ListView(children: [
        item('1. Історія пошуку', const SearchScreen()),
        item('2. Нотатки у файлі', const NotesScreen()),
        item('3. Користувачі', const UsersScreen()),
      ]),
    );
  }
}
