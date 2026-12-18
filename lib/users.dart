import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Address {
  Address(this.street, this.city);
  final String street, city;
  factory Address.fromJson(Map<String, dynamic> j) =>
      Address(j['street'] as String, j['city'] as String);
}

class User {
  User(this.id, this.name, this.email, this.address);
  final int id;
  final String name, email;
  final Address address;
  factory User.fromJson(Map<String, dynamic> j) => User(
      j['id'] as int,
      j['name'] as String,
      j['email'] as String,
      Address.fromJson(j['address'] as Map<String, dynamic>));
}

class UsersRepository {
  UsersRepository(this.client);
  final http.Client client;
  static const _key = 'users_cache';
  bool fromCache = false;

  List<User> _parse(String body) => (jsonDecode(body) as List)
      .map((e) => User.fromJson(e as Map<String, dynamic>))
      .toList();

  Future<List<User>> fetch() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final res = await client
          .get(Uri.https('jsonplaceholder.typicode.com', '/users'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) {
        throw http.ClientException('HTTP ${res.statusCode}');
      }
      final users = _parse(res.body);
      await prefs.setString(_key, res.body);
      fromCache = false;
      return users;
    } catch (_) {
      final cached = prefs.getString(_key);
      if (cached == null) rethrow;
      fromCache = true;
      return _parse(cached);
    }
  }
}

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});
  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _client = http.Client();
  late final _repo = UsersRepository(_client);
  late Future<List<User>> _future = _repo.fetch();

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Користувачі')),
        body: FutureBuilder<List<User>>(
          future: _future,
          builder: (context, s) {
            if (s.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.hasError) {
              return Center(
                child: FilledButton(
                    onPressed: () => setState(() {
                          _future = _repo.fetch();
                        }),
                    child: const Text('Помилка. Повторити')),
              );
            }
            final users = s.data!;
            if (users.isEmpty) return const Center(child: Text('Список порожній'));
            return Column(children: [
              if (_repo.fromCache) const Text('Офлайн: дані з кешу'),
              Expanded(
                child: ListView(children: [
                  for (final u in users)
                    ListTile(
                        title: Text(u.name),
                        subtitle: Text('${u.email}\n${u.address.city}, ${u.address.street}')),
                ]),
              ),
            ]);
          },
        ),
      );
}
