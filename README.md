# МК2: Flutter Advanced

Навчальний застосунок на Flutter для модульного контролю 2 з дисципліни «Програмування для мобільних платформ» (теми 9–12: збереження даних, мережа, тестування).

Головний екран містить три розділи, кожен відповідає окремому практичному завданню.

## Можливості

1. **Історія пошуку** (`lib/search.dart`)
   - `SearchHistoryService` зберігає запити в SharedPreferences.
   - Порожні рядки ігноруються, дублікати не створюються (повторний запит піднімається вгору), зберігається не більше 10 записів.
   - Є методи `add`, `getAll`, `remove`, `clear`; історія залишається після перезапуску.

2. **Нотатки у файлі** (`lib/notes.dart`)
   - Модель `Note` (`id`, `title`, `body`, `updatedAt`) з `toJson` / `fromJson`.
   - `NotesRepository` має методи `load`, `save` (створення й оновлення), `delete`.
   - Дані лежать у `notes.json` у директорії документів; у вебі той самий JSON зберігається в SharedPreferences.
   - Відсутній файл дає порожній список, пошкоджений JSON дає зрозуміле повідомлення без падіння.

3. **Користувачі** (`lib/users.dart`)
   - Дані з `https://jsonplaceholder.typicode.com/users`, модель `User` із вкладеною адресою.
   - Стани: завантаження, помилка з кнопкою «Повторити», порожній список, дані.
   - Таймаут 5 секунд і перевірка статус-коду.
   - Остання успішна відповідь кешується й показується, коли мережі немає.

4. **Тести** (`test/app_test.dart`)
   - 4 unit-тести класу `Cart` (включно з перевіркою помилки).
   - 1 widget-тест екрана історії пошуку.
   - 2 тести `UsersRepository` з `MockClient`: успішна відповідь і статус 500.

## Структура

```
lib/
  main.dart     головний екран і навігація
  search.dart   завдання 1
  notes.dart    завдання 2
  users.dart    завдання 3
  cart.dart     клас Cart для тестів
test/
  app_test.dart завдання 4
```

## Залежності

`shared_preferences`, `path_provider`, `http`.

## Запуск

```bash
flutter create --platforms=web .
flutter pub get
flutter run -d chrome
```

Для Android: `flutter create --platforms=android .`, потім `flutter run` з запущеним емулятором.

## Тестування

```bash
flutter test
```

Очікуваний результат: `All tests passed!` (7 тестів).

## Автор

Рукасов Владислав Ік-42
Репозиторій: https://github.com/vldxrks/Practice_works_2_semester
