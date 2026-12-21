# Flutter Storage, Networking and Tests

Mobile Programming, module assessment 2. Vladyslav Rukasov, group IK-42.

The app has three screens:

| Screen | How it works |
| --- | --- |
| Search history | `SearchHistoryService` keeps up to ten recent queries in SharedPreferences. Blank input is ignored and a repeat search moves to the top. |
| Notes | `NotesRepository` stores JSON in `notes.json` on mobile and in SharedPreferences on the web. A missing file starts an empty list. Invalid JSON produces an error message. |
| Users | `UsersRepository` reads [JSONPlaceholder](https://jsonplaceholder.typicode.com/users) with a five-second timeout. After a successful request, the last response is available offline. |

Use `flutter create --platforms=web .` if the web platform files are missing, then run:

```sh
flutter pub get
flutter run -d chrome
flutter test
```

To run on Android, use the Android platform files and select a running emulator. The seven tests cover cart operations, the history widget and two mocked HTTP responses. The app uses `shared_preferences`, `path_provider` and `http`.

[Video walkthrough](https://youtu.be/Ni-JiY0zxv0)

Claude (Anthropic) helped with the tests and original README. The submission records a manual walkthrough and a Flutter test run.
