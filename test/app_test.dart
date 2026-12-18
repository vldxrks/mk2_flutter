import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mk2_flutter/cart.dart';
import 'package:mk2_flutter/search.dart';
import 'package:mk2_flutter/users.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Cart', () {
    test('порожній', () => expect(Cart().count, 0));
    test('додає кількість', () {
      final c = Cart()..add('a')..add('a', 2);
      expect(c.count, 3);
    });
    test('видаляє товар', () {
      final c = Cart()..add('a')..add('b')..remove('a');
      expect(c.count, 1);
    });
    test('qty <= 0 дає помилку',
        () => expect(() => Cart().add('a', 0), throwsArgumentError));
  });

  testWidgets('запит з’являється в історії', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'flutter'), findsOneWidget);
  });

  group('UsersRepository', () {
    test('успішна відповідь', () async {
      final repo = UsersRepository(MockClient((_) async => http.Response(
          '[{"id":1,"name":"A","email":"a@b.c","address":{"street":"S","city":"C"}}]',
          200)));
      final users = await repo.fetch();
      expect(users.single.address.city, 'C');
    });
    test('статус 500 без кешу', () {
      final repo = UsersRepository(MockClient((_) async => http.Response('', 500)));
      expect(repo.fetch(), throwsA(isA<http.ClientException>()));
    });
  });
}
